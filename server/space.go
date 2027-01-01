package main

import (
	"database/sql"
	"encoding/json"
	"errors"
	"net/http"
	"os"
	"path/filepath"
)

// sealedKey is a space's key, for one member to open.
type sealedKey struct {
	Space  string `json:"space,omitempty"`
	Epoch  int64  `json:"epoch"`
	User   string `json:"user"`
	Sealed []byte `json:"sealed"`
	By     string `json:"by"`
	Sig    []byte `json:"sig"`
}

func putKey(tx *sql.Tx, k sealedKey, user, by string) error {
	if len(k.Sealed) == 0 || len(k.Sealed) > 1024 {
		return errBad
	}
	_, err := tx.Exec("INSERT OR REPLACE INTO keys VALUES(?, ?, ?, ?, ?, ?)", k.Space, k.Epoch, user, k.Sealed, by, k.Sig)
	return err
}

func (s *Server) makeSpace(r *http.Request, c caller) (any, error) {
	in, err := read[struct {
		ID    string
		Nonce []byte
		Kind  string
		Cert  json.RawMessage
		Key   sealedKey
	}](r)
	if err != nil {
		return nil, err
	}
	var cert Cert
	if json.Unmarshal(in.Cert, &cert) != nil || len(in.Nonce) != 16 ||
		(in.Kind != "library" && in.Kind != "folder" && in.Kind != "note") {
		return nil, errBad
	}
	// A folder or a note shared out of a library is no new library.
	if in.Kind == "library" && !c.admin && s.setting("creates") != "anyone" {
		return nil, fail(403, "creating-refused")
	}
	return nil, s.store.tx(r.Context(), func(tx *sql.Tx) error {
		sign, _, err := signKeys(tx, c.user, c.user)
		if err != nil {
			return err
		}
		if in.ID != spaceID(sign, in.Nonce) || cert.User != c.user || cert.By != c.user || cert.Role != "owner" ||
			cert.Via != nil || string(cert.Sign) != string(sign) || !cert.check(in.ID, sign) ||
			!keySigned(in.ID, 1, c.user, in.Key.Sealed, in.Key.Sig, sign) {
			return fail(403, "bad-certificate")
		}
		if _, err := tx.Exec("INSERT INTO spaces(id, nonce, creator, kind, hash, created) VALUES(?, ?, ?, ?, ?, ?)",
			in.ID, in.Nonce, c.user, in.Kind, in.ID, s.store.now().Unix()); err != nil {
			return err
		}
		if _, err := tx.Exec("INSERT INTO members VALUES(?, ?, 'owner', ?, NULL, '[]')", in.ID, c.user, string(in.Cert)); err != nil {
			return err
		}
		in.Key.Space, in.Key.Epoch = in.ID, 1
		return putKey(tx, in.Key, c.user, c.user)
	})
}

// space is all a member needs to check who is in and to open the keys.
func (s *Server) space(r *http.Request, c caller, a access) (any, error) {
	var nonce []byte
	var creator, kind, hash string
	var last int64
	// Before the transaction: a second connection asked for within one could
	// wait for ever.
	plain := s.plain.name(a.space)
	db, err := s.store.reading(r.Context())
	if err != nil {
		return nil, err
	}
	defer db.Rollback()
	// Asked again here, for who may have changed it since.
	if err := db.QueryRow("SELECT epoch FROM spaces WHERE id = ?", a.space).Scan(&a.epoch); err != nil {
		return nil, err
	}
	if err := db.QueryRow("SELECT nonce, creator, kind, last, hash FROM spaces WHERE id = ?", a.space).Scan(&nonce, &creator, &kind, &last, &hash); err != nil {
		return nil, err
	}
	members, err := rows(db, func(r *sql.Rows) (map[string]any, error) {
		var user, role, cert, past, successions string
		var removed sql.NullInt64
		err := r.Scan(&user, &role, &cert, &removed, &past, &successions)
		m := map[string]any{"user": user, "role": role, "cert": json.RawMessage(cert), "past": json.RawMessage(past), "successions": json.RawMessage(successions)}
		if removed.Valid {
			m["removed"] = removed.Int64
		}
		return m, err
	}, `SELECT m.user, m.role, m.cert, m.removed, m.past, u.successions FROM members m JOIN users u ON u.id = m.user
		WHERE m.space = ?`, a.space)
	if err != nil {
		return nil, err
	}
	epochs, err := rows(db, func(r *sql.Rows) (map[string]any, error) {
		var epoch int64
		var previous []byte
		err := r.Scan(&epoch, &previous)
		return map[string]any{"epoch": epoch, "previous": previous}, err
	}, "SELECT epoch, previous FROM epochs WHERE space = ? ORDER BY epoch", a.space)
	if err != nil {
		return nil, err
	}
	var key *sealedKey
	k := sealedKey{User: c.user}
	switch err := db.QueryRow("SELECT epoch, sealed, by, sig FROM keys WHERE space = ? AND user = ? ORDER BY epoch DESC LIMIT 1", a.space, c.user).
		Scan(&k.Epoch, &k.Sealed, &k.By, &k.Sig); {
	case err == nil:
		key = &k
	case !errors.Is(err, sql.ErrNoRows):
		return nil, err
	}
	return map[string]any{"id": a.space, "nonce": nonce, "creator": creator, "kind": kind, "role": a.role,
		"epoch": a.epoch, "last": last, "hash": hash, "members": members, "epochs": epochs, "key": key,
		"plain": plain}, nil
}

func (s *Server) deleteSpace(r *http.Request, _ caller, a access) (any, error) {
	if !a.owns() {
		return nil, errForbidden
	}
	if err := s.plain.stop(a.space); err != nil {
		return nil, err
	}
	in := s.hub.who(a.space)
	err := s.store.tx(r.Context(), func(tx *sql.Tx) error {
		for _, q := range []string{
			"DELETE FROM refs WHERE space = ?", "DELETE FROM objects WHERE space = ?",
			"DELETE FROM links WHERE space = ?", "DELETE FROM spaces WHERE id = ?"} {
			if _, err := tx.Exec(q, a.space); err != nil {
				return err
			}
		}
		return nil
	})
	if err != nil {
		return nil, err
	}
	for user := range in {
		in[user] = false
	}
	s.hub.changed(a.space, in)
	return nil, os.RemoveAll(filepath.Join(s.store.dir, "objects", a.space))
}

// ownKey keeps the key a member received by invitation, sealed by them to
// themself, so that their other devices find it.
func ownKey(tx *sql.Tx, space, user string, k *sealedKey) error {
	if k == nil {
		return nil
	}
	sign, _, err := signKeys(tx, user, user)
	if err != nil {
		return err
	}
	var epoch int64
	if err := tx.QueryRow("SELECT epoch FROM spaces WHERE id = ?", space).Scan(&epoch); err != nil {
		return err
	}
	if k.Epoch != epoch || !keySigned(space, k.Epoch, user, k.Sealed, k.Sig, sign) {
		return errBad
	}
	k.Space = space
	return putKey(tx, *k, user, user)
}

// rekey gives a space a new key, sealed to those who stay. It is also how a
// person is removed: the two are one step, so nobody is out and still able to
// read what comes next.
func (s *Server) rekey(r *http.Request, c caller, a access) (any, error) {
	in, err := read[struct {
		Epoch    int64
		Previous []byte
		Keys     []sealedKey
		Remove   []string
	}](r)
	if err != nil {
		return nil, err
	}
	if !a.owns() {
		return nil, errForbidden
	}
	err = s.store.tx(r.Context(), func(tx *sql.Tx) error {
		var epoch, last int64
		if err := tx.QueryRow("SELECT epoch, last FROM spaces WHERE id = ?", a.space).Scan(&epoch, &last); err != nil {
			return err
		}
		if in.Epoch != epoch+1 || len(in.Previous) == 0 || len(in.Previous) > 1024 {
			return fail(409, "epoch")
		}
		sign, _, err := signKeys(tx, c.user, c.user)
		if err != nil {
			return err
		}
		for _, user := range in.Remove {
			if user == c.user {
				return errBad
			}
			if _, err := tx.Exec("UPDATE members SET removed = ? WHERE space = ? AND user = ? AND removed IS NULL", last, a.space, user); err != nil {
				return err
			}
		}
		keys := map[string]sealedKey{}
		for _, k := range in.Keys {
			if !keySigned(a.space, in.Epoch, k.User, k.Sealed, k.Sig, sign) {
				return errBad
			}
			k.Space, k.Epoch = a.space, in.Epoch
			keys[k.User] = k
		}
		stay, err := rows(tx, scanString, "SELECT user FROM members WHERE space = ? AND removed IS NULL", a.space)
		if err != nil {
			return err
		}
		for _, user := range stay {
			k, ok := keys[user]
			if !ok {
				return fail(409, "members-changed")
			}
			if err := putKey(tx, k, user, c.user); err != nil {
				return err
			}
		}
		if _, err := tx.Exec("INSERT INTO epochs VALUES(?, ?, ?)", a.space, in.Epoch, in.Previous); err != nil {
			return err
		}
		if _, err := tx.Exec("UPDATE spaces SET epoch = ? WHERE id = ?", in.Epoch, a.space); err != nil {
			return err
		}
		// The invitations out there carry the old key.
		_, err = tx.Exec("DELETE FROM links WHERE space = ?", a.space)
		return err
	})
	if err != nil {
		return nil, err
	}
	s.hub.members(a.space)
	return nil, nil
}

// setRole gives a member another role; with a key, it also brings in someone
// the server knows: a person of the library is in the folders shared out of it.
func (s *Server) setRole(r *http.Request, c caller, a access) (any, error) {
	in, err := read[struct {
		Cert json.RawMessage
		Key  *sealedKey
	}](r)
	if err != nil {
		return nil, err
	}
	if !a.owns() {
		return nil, errForbidden
	}
	user := r.PathValue("user")
	var cert Cert
	if json.Unmarshal(in.Cert, &cert) != nil || cert.User != user || cert.By != c.user || cert.Via != nil {
		return nil, errBad
	}
	err = s.store.tx(r.Context(), func(tx *sql.Tx) error {
		owner, theirs, err := signKeys(tx, c.user, user)
		if err != nil {
			return err
		}
		if string(theirs) != string(cert.Sign) || !cert.check(a.space, owner) {
			return fail(403, "bad-certificate")
		}
		if in.Key != nil {
			var epoch int64
			if err := tx.QueryRow("SELECT epoch FROM spaces WHERE id = ?", a.space).Scan(&epoch); err != nil {
				return err
			}
			if in.Key.Epoch != epoch {
				return fail(409, "epoch")
			}
			if !keySigned(a.space, epoch, user, in.Key.Sealed, in.Key.Sig, owner) {
				return errBad
			}
			in.Key.Space = a.space
			if err := putKey(tx, *in.Key, user, c.user); err != nil {
				return err
			}
		} else {
			var is int
			if err := tx.QueryRow("SELECT 1 FROM members WHERE space = ? AND user = ? AND removed IS NULL", a.space, user).Scan(&is); err != nil {
				return err
			}
		}
		if err := putMember(tx, a.space, user, cert.Role, in.Cert); err != nil {
			return err
		}
		return keepsOwner(tx, a.space)
	})
	if err == nil {
		s.hub.members(a.space)
	}
	return nil, err
}

// putMember lets user in, or gives them another role; the certificate they
// had is kept.
func putMember(tx *sql.Tx, space, user, role string, cert json.RawMessage) error {
	_, err := tx.Exec(`INSERT INTO members VALUES(?, ?, ?, ?, NULL, '[]')
		ON CONFLICT(space, user) DO UPDATE SET role = excluded.role, cert = excluded.cert, removed = NULL,
		  past = json_insert(past, '$[#]', json(cert))`, space, user, role, string(cert))
	return err
}

func keepsOwner(tx *sql.Tx, space string) error {
	var owners int
	if err := tx.QueryRow("SELECT count(*) FROM members WHERE space = ? AND role = 'owner' AND removed IS NULL", space).Scan(&owners); err != nil {
		return err
	}
	if owners == 0 {
		return fail(409, "last-owner")
	}
	return nil
}

// leave takes the caller out of a space; an owner removes others by rekey.
func (s *Server) leave(r *http.Request, c caller, a access) (any, error) {
	if r.PathValue("user") != c.user {
		return nil, errForbidden
	}
	err := s.store.tx(r.Context(), func(tx *sql.Tx) error {
		if _, err := tx.Exec("UPDATE members SET removed = (SELECT last FROM spaces WHERE id = space) WHERE space = ? AND user = ?", a.space, c.user); err != nil {
			return err
		}
		return keepsOwner(tx, a.space)
	})
	if err == nil {
		s.hub.members(a.space)
	}
	return nil, err
}

func (s *Server) setPlain(r *http.Request, _ caller, a access) (any, error) {
	in, err := read[struct {
		Name string
		Keys map[int64][]byte
	}](r)
	if err != nil {
		return nil, err
	}
	if !a.owns() {
		return nil, errForbidden
	}
	if len(in.Keys) == 0 {
		return nil, s.plain.stop(a.space)
	}
	name, err := s.plain.begin(a.space, in.Name, in.Keys)
	return map[string]any{"name": name}, err
}
