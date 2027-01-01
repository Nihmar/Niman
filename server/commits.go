package main

import (
	"database/sql"
	"encoding/json"
	"errors"
	"io"
	"net/http"
	"slices"
	"strconv"
	"strings"
)

// pageEntries is how many files one page of a list holds.
const pageEntries = 2000

func number(r *http.Request, name string) int64 {
	n, _ := strconv.ParseInt(r.URL.Query().Get(name), 10, 64)
	return n
}

// commit records new versions of files, all of them or none.
func (s *Server) commit(r *http.Request, c caller, a access) (any, error) {
	in, err := read[struct {
		Entries []Entry
		// Inline are the small objects the entries name, sent along.
		Inline map[string][]byte
	}](r)
	if err != nil {
		return nil, err
	}
	if len(in.Entries) == 0 {
		return nil, errBad
	}
	sign := []byte{}
	if err := s.store.db.QueryRow("SELECT sign FROM users WHERE id = ?", c.user).Scan(&sign); err != nil {
		return nil, err
	}
	// By path, which is the order they are read back in to check the digest.
	slices.SortFunc(in.Entries, func(a, b Entry) int { return strings.Compare(a.Path, b.Path) })
	seen := map[string]bool{}
	for i := range in.Entries {
		e := &in.Entries[i]
		if !isHex(e.Path, 16) || seen[e.Path] || len(e.Blob) > 1<<20 || (e.Owner != "" && e.Owner != c.user) {
			return nil, errBad
		}
		seen[e.Path] = true
		// A reader still keeps their own place in a book.
		if !a.writes() && e.Owner == "" {
			return nil, fail(403, "read-only")
		}
		if !verify(sign, e.Sig, e.lines(a.space)...) {
			return nil, fail(403, "bad-signature")
		}
		for _, hash := range e.Objects {
			if !isHex(hash, 32) {
				return nil, errBad
			}
		}
	}
	var bytes int64
	for hash, data := range in.Inline {
		if len(data) > inlineLimit || hashHex(data) != hash {
			return nil, errBad
		}
		bytes += int64(len(data))
	}
	var seq, at int64
	var hash string
	err = s.store.tx(r.Context(), func(tx *sql.Tx) error {
		var epoch int64
		var previous string
		if err := tx.QueryRow("SELECT epoch, last, hash FROM spaces WHERE id = ?", a.space).Scan(&epoch, &seq, &previous); err != nil {
			return err
		}
		// Asked again here, where nothing can change it: someone removed while
		// this waited writes nothing, nor does one who may now only read.
		var now access
		if err := tx.QueryRow("SELECT role FROM members WHERE space = ? AND user = ? AND removed IS NULL", a.space, c.user).Scan(&now.role); err != nil {
			return errForbidden
		}
		if !now.writes() && slices.ContainsFunc(in.Entries, func(e Entry) bool { return e.Owner == "" }) {
			return fail(403, "read-only")
		}
		if err := s.quota(tx, a.space, bytes); err != nil {
			return err
		}
		for hash, data := range in.Inline {
			if err := s.store.recordObject(tx, a.space, hash, int64(len(data)), data); err != nil {
				return err
			}
		}
		seq++
		at = s.store.now().UnixMilli()
		var moved []map[string]any
		missing := []string{}
		for i := range in.Entries {
			e := &in.Entries[i]
			if made, ok := blobEpoch(e.Blob); !ok || (e.Owner == "" && made != epoch) {
				return fail(409, "epoch")
			}
			head, gone, err := s.replace(tx, a.space, e, seq, at)
			if err != nil {
				return err
			}
			missing = append(missing, gone...)
			if head >= 0 {
				moved = append(moved, map[string]any{"path": e.Path, "seq": head})
			}
		}
		if len(moved) > 0 {
			return &failure{status: 409, code: "stale", extra: map[string]any{"moved": moved}}
		}
		if len(missing) > 0 {
			return &failure{status: 422, code: "missing", extra: map[string]any{"objects": missing}}
		}
		digest := commitDigest(a.space, in.Entries)
		hash = chain(previous, seq, digest, c.user, c.device, at)
		if _, err := tx.Exec("INSERT INTO commits(space, seq, hash, digest, user, device, at) VALUES(?, ?, ?, ?, ?, ?, ?)",
			a.space, seq, hash, digest, c.user, c.device, at); err != nil {
			return err
		}
		if _, err := tx.Exec("UPDATE spaces SET last = ?, hash = ? WHERE id = ?", seq, hash, a.space); err != nil {
			return err
		}
		return s.store.count(tx, "changes", int64(len(in.Entries)))
	})
	if err != nil {
		return nil, err
	}
	s.hub.committed(a.space, seq, c.device)
	s.plain.wake()
	return map[string]any{"seq": seq, "hash": hash, "at": at}, nil
}

// replace records one entry over the version it names. It answers the version
// there is when that is another, or -1, and the objects the server does not
// have.
func (s *Server) replace(tx *sql.Tx, space string, e *Entry, seq, at int64) (int64, []string, error) {
	var head int64
	var del bool
	var owner string
	err := tx.QueryRow("SELECT seq, del, owner FROM versions WHERE space = ? AND path = ? AND head = 1", space, e.Path).Scan(&head, &del, &owner)
	if err != nil && !errors.Is(err, sql.ErrNoRows) {
		return 0, nil, err
	}
	if head != 0 && owner != e.Owner {
		return 0, nil, errForbidden
	}
	if e.Base != head && !(del && e.Base == 0) {
		return head, nil, nil
	}
	var size int64
	var missing []string
	for _, hash := range e.Objects {
		var n int64
		err := tx.QueryRow("SELECT size FROM objects WHERE space = ? AND hash = ?", space, hash).Scan(&n)
		if errors.Is(err, sql.ErrNoRows) {
			missing = append(missing, hash)
			continue
		}
		if err != nil {
			return 0, nil, err
		}
		size += n
		if _, err := tx.Exec("INSERT OR IGNORE INTO refs VALUES(?, ?, ?, ?)", hash, space, e.Path, seq); err != nil {
			return 0, nil, err
		}
	}
	if head != 0 {
		if _, err := tx.Exec("UPDATE versions SET head = 0 WHERE space = ? AND path = ? AND seq = ?", space, e.Path, head); err != nil {
			return 0, nil, err
		}
	}
	_, err = tx.Exec("INSERT INTO versions VALUES(?, ?, ?, ?, ?, ?, ?, ?, ?, ?, 0, 1)",
		space, e.Path, seq, e.Base, e.Del, e.Blob, e.Sig, e.Owner, size, at)
	return -1, missing, err
}

func (s *Server) quota(tx *sql.Tx, space string, more int64) error {
	limit, _ := strconv.ParseInt(s.setting("quota"), 10, 64)
	// What brings nothing, a deletion, is how a full library gets room again.
	if limit <= 0 || more == 0 {
		return nil
	}
	var used int64
	if err := tx.QueryRow("SELECT coalesce(sum(size), 0) FROM objects WHERE space = ?", space).Scan(&used); err != nil {
		return err
	}
	if used+more > limit<<20 {
		return fail(507, "full")
	}
	return nil
}

// changes lists the commits after one the device has seen. A device that
// remembers a commit this server never made, or made otherwise, is told so:
// the server went back in time.
func (s *Server) changes(r *http.Request, c caller, a access) (any, error) {
	after := number(r, "after")
	// All of it as it was at one moment: a commit thinned between its line and
	// its files would not match its digest.
	tx, err := s.store.reading(r.Context())
	if err != nil {
		return nil, err
	}
	defer tx.Rollback()
	var last int64
	var head string
	if err := tx.QueryRow("SELECT last, hash FROM spaces WHERE id = ?", a.space).Scan(&last, &head); err != nil {
		return nil, err
	}
	known := a.space
	if after > 0 {
		err := tx.QueryRow("SELECT hash FROM commits WHERE space = ? AND seq = ?", a.space, after).Scan(&known)
		if err != nil && !errors.Is(err, sql.ErrNoRows) {
			return nil, err
		}
	}
	if after > last || (r.URL.Query().Get("hash") != "" && r.URL.Query().Get("hash") != known) {
		return nil, fail(410, "reset")
	}
	type commit struct {
		Seq     int64   `json:"seq"`
		Hash    string  `json:"hash"`
		Digest  string  `json:"digest"`
		User    string  `json:"user"`
		Device  string  `json:"device"`
		At      int64   `json:"at"`
		Partial bool    `json:"partial,omitempty"`
		Entries []Entry `json:"entries"`
	}
	commits, err := rows(tx, func(r *sql.Rows) (*commit, error) {
		c := &commit{Entries: []Entry{}}
		return c, r.Scan(&c.Seq, &c.Hash, &c.Digest, &c.User, &c.Device, &c.At, &c.Partial)
	}, "SELECT seq, hash, digest, user, device, at, thinned FROM commits WHERE space = ? AND seq > ? ORDER BY seq LIMIT 500", a.space, after)
	if err != nil {
		return nil, err
	}
	total := 0
	for i, m := range commits {
		all, err := rows(tx, scanEntry, "SELECT path, seq, base, del, blob, sig, owner FROM versions WHERE space = ? AND seq = ? ORDER BY path", a.space, m.Seq)
		if err != nil {
			return nil, err
		}
		for _, e := range all {
			if e.Owner != "" && e.Owner != c.user {
				m.Partial = true
				continue
			}
			m.Entries = append(m.Entries, e)
		}
		// Always one whole commit, however large, then as many as fit.
		if total += len(m.Entries); total >= pageEntries {
			commits = commits[:i+1]
			break
		}
	}
	return map[string]any{"commits": commits, "last": last, "hash": head}, nil
}

func scanEntry(r *sql.Rows) (Entry, error) {
	var e Entry
	return e, r.Scan(&e.Path, &e.Seq, &e.Base, &e.Del, &e.Blob, &e.Sig, &e.Owner)
}

// heads lists the current version of every file there is, in pages by path.
func (s *Server) heads(r *http.Request, c caller, a access) (any, error) {
	var last int64
	var hash string
	if err := s.store.db.QueryRow("SELECT last, hash FROM spaces WHERE id = ?", a.space).Scan(&last, &hash); err != nil {
		return nil, err
	}
	out, err := rows(s.store.db, scanHead, `SELECT v.path, v.seq, v.base, v.blob, v.sig, v.owner, c.user, v.at
		FROM versions v JOIN commits c ON c.space = v.space AND c.seq = v.seq
		WHERE v.space = ? AND v.path > ? AND v.head = 1 AND v.del = 0 AND v.owner IN ('', ?)
		ORDER BY v.path LIMIT ?`, a.space, r.URL.Query().Get("after"), c.user, pageEntries)
	return map[string]any{"entries": out, "last": last, "hash": hash, "more": len(out) == pageEntries}, err
}

type head struct {
	Entry
	User string `json:"user"`
	At   int64  `json:"at"`
	Keep bool   `json:"keep,omitempty"`
	Size int64  `json:"size,omitempty"`
}

func scanHead(r *sql.Rows) (head, error) {
	var h head
	return h, r.Scan(&h.Path, &h.Seq, &h.Base, &h.Blob, &h.Sig, &h.Owner, &h.User, &h.At)
}

func (s *Server) versions(r *http.Request, c caller, a access) (any, error) {
	out, err := rows(s.store.db, func(r *sql.Rows) (head, error) {
		var h head
		return h, r.Scan(&h.Path, &h.Seq, &h.Base, &h.Del, &h.Blob, &h.Sig, &h.Owner, &h.User, &h.At, &h.Keep, &h.Size)
	}, `SELECT v.path, v.seq, v.base, v.del, v.blob, v.sig, v.owner, c.user, v.at, v.keep, v.size
		FROM versions v JOIN commits c ON c.space = v.space AND c.seq = v.seq
		WHERE v.space = ? AND v.path = ? AND v.owner IN ('', ?) ORDER BY v.seq DESC LIMIT 1000`, a.space, r.PathValue("path"), c.user)
	return map[string]any{"versions": out}, err
}

// deleted lists the files that are gone, each with the last version it had.
func (s *Server) deleted(r *http.Request, c caller, a access) (any, error) {
	out, err := rows(s.store.db, func(r *sql.Rows) (head, error) {
		var h head
		var gone int64
		err := r.Scan(&h.Path, &h.Seq, &h.Base, &h.Blob, &h.Sig, &h.Owner, &h.User, &gone, &h.Size)
		h.At = gone
		return h, err
	}, `SELECT v.path, v.seq, v.base, v.blob, v.sig, v.owner, c.user, d.at, v.size
		FROM versions d JOIN versions v ON v.space = d.space AND v.path = d.path
		  AND v.seq = (SELECT max(seq) FROM versions WHERE space = d.space AND path = d.path AND del = 0)
		JOIN commits c ON c.space = v.space AND c.seq = v.seq
		WHERE d.space = ? AND d.head = 1 AND d.del = 1 AND d.owner IN ('', ?)
		ORDER BY d.at DESC LIMIT 1000`, a.space, c.user)
	return map[string]any{"files": out}, err
}

// keep marks a version so that it is never thinned, or lets it go.
func (s *Server) keep(r *http.Request, _ caller, a access) (any, error) {
	in, err := read[struct {
		Seq  int64
		Keep bool
	}](r)
	if err != nil {
		return nil, err
	}
	if !a.writes() {
		return nil, fail(403, "read-only")
	}
	return nil, s.store.tx(r.Context(), func(tx *sql.Tx) error {
		tag, err := tx.Exec("UPDATE versions SET keep = ? WHERE space = ? AND path = ? AND seq = ?", in.Keep, a.space, r.PathValue("path"), in.Seq)
		if err != nil {
			return err
		}
		if n, _ := tag.RowsAffected(); n == 0 {
			return errNotFound
		}
		return nil
	})
}

// erase forgets a deleted file and its past. The one mark that stays is that
// something was deleted, which the devices that were away must still hear.
func (s *Server) erase(r *http.Request, _ caller, a access) (any, error) {
	if !a.owns() {
		return nil, errForbidden
	}
	path := r.PathValue("path")
	return nil, s.store.tx(r.Context(), func(tx *sql.Tx) error {
		var del bool
		if err := tx.QueryRow("SELECT del FROM versions WHERE space = ? AND path = ? AND head = 1", a.space, path).Scan(&del); err != nil {
			return err
		}
		if !del {
			return fail(409, "not-deleted")
		}
		if err := dropVersions(tx, a.space, "path = ? AND head = 0", path); err != nil {
			return err
		}
		return nil
	})
}

func (s *Server) missing(r *http.Request, _ caller, a access) (any, error) {
	in, err := read[struct{ Objects []string }](r)
	if err != nil {
		return nil, err
	}
	data, _ := json.Marshal(in.Objects)
	out, err := rows(s.store.db, scanString, `SELECT value FROM json_each(?)
		WHERE NOT EXISTS(SELECT 1 FROM objects WHERE space = ? AND hash = value)`, string(data), a.space)
	return map[string]any{"objects": out}, err
}

func (s *Server) putObject(r *http.Request, _ caller, a access) (any, error) {
	hash := r.PathValue("hash")
	// A reader too may have a large file of their own; what no commit names is
	// swept away.
	if !isHex(hash, 32) {
		return nil, errBad
	}
	data, err := io.ReadAll(r.Body)
	if err != nil {
		return nil, err
	}
	if hashHex(data) != hash {
		return nil, fail(400, "wrong-hash")
	}
	if err := s.store.tx(r.Context(), func(tx *sql.Tx) error { return s.quota(tx, a.space, int64(len(data))) }); err != nil {
		return nil, err
	}
	return nil, s.store.putObject(a.space, hash, data)
}

func (s *Server) getObject(r *http.Request, _ caller, a access) (any, error) {
	hash := r.PathValue("hash")
	if !isHex(hash, 32) {
		return nil, errBad
	}
	data, err := s.store.object(a.space, hash)
	return raw(data), err
}
