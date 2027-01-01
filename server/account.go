package main

import (
	"context"
	"crypto/subtle"
	"database/sql"
	"encoding/base64"
	"encoding/json"
	"errors"
	"net/http"
	"slices"
	"strings"
	"sync"
	"time"
)

// linkLife is the longest an invitation is good for; a link for another device
// of one's own is read within minutes.
const (
	linkLife       = 3 * 24 * time.Hour
	deviceLinkLife = 30 * time.Minute
)

type newDevice struct {
	Box   []byte `json:"box"`
	Label []byte `json:"label"`
}

type newUser struct {
	Sign []byte `json:"sign"`
	Box  []byte `json:"box"`
}

func (u *newUser) valid() bool { return u != nil && len(u.Sign) == 32 && len(u.Box) == 32 }

// setupCode is the code the first device enters, or "" once it was used.
func (s *Store) setupCode() (string, error) {
	var users int
	if err := s.db.QueryRow("SELECT count(*) FROM users").Scan(&users); err != nil || users > 0 {
		return "", err
	}
	if code := s.meta("setup", ""); code != "" {
		return code, nil
	}
	code := readableCode()
	return code, s.setMeta("setup", code)
}

// readableCode is 60 random bits a person can copy: no letter looks like a
// digit.
func readableCode() string {
	const letters = "ABCDEFGHJKMNPQRSTVWXYZ0123456789"
	out := make([]byte, 0, 14)
	for i, b := range randomBytes(12) {
		if i > 0 && i%4 == 0 {
			out = append(out, '-')
		}
		out = append(out, letters[b&31])
	}
	return string(out)
}

func sameCode(a, b string) bool {
	clean := func(s string) string {
		return strings.ToUpper(strings.NewReplacer("-", "", " ", "").Replace(s))
	}
	return subtle.ConstantTimeCompare([]byte(clean(a)), []byte(clean(b))) == 1
}

func (s *Server) info(*http.Request) (any, error) {
	code, err := s.store.setupCode()
	if err != nil {
		return nil, err
	}
	return map[string]any{
		"name": "niman-server", "version": version, "protocols": []int{protocol},
		"server": s.store.meta("server", ""), "setup": code != "",
	}, nil
}

func (s *Server) setup(r *http.Request) (any, error) {
	in, err := read[struct {
		Code   string
		User   *newUser
		Device newDevice
	}](r)
	if err != nil {
		return nil, err
	}
	if !in.User.valid() {
		return nil, errBad
	}
	code, err := s.store.setupCode()
	if err != nil {
		return nil, err
	}
	if code == "" {
		return nil, fail(409, "already-set-up")
	}
	if !sameCode(code, in.Code) {
		return nil, fail(403, "wrong-code")
	}
	var out any
	err = s.store.tx(r.Context(), func(tx *sql.Tx) error {
		// Two at once: the first to write is the owner.
		if tag, err := tx.Exec("DELETE FROM meta WHERE key = 'setup'"); err != nil {
			return err
		} else if n, _ := tag.RowsAffected(); n == 0 {
			return fail(409, "already-set-up")
		}
		user, err := s.addUser(tx, in.User, true)
		if err != nil {
			return err
		}
		out, err = s.addDevice(tx, user, in.Device)
		return err
	})
	return out, err
}

func (s *Server) addUser(tx *sql.Tx, u *newUser, admin bool) (string, error) {
	id := userID(u.Sign)
	tag, err := tx.Exec("INSERT OR IGNORE INTO users(id, sign, box, admin, created) VALUES(?, ?, ?, ?, ?)",
		id, u.Sign, u.Box, admin, s.store.now().Unix())
	if err != nil {
		return "", err
	}
	if n, _ := tag.RowsAffected(); n == 0 {
		return "", fail(409, "user-exists")
	}
	return id, nil
}

// addDevice gives a device its token, told once and kept only as a hash.
func (s *Server) addDevice(tx *sql.Tx, user string, d newDevice) (any, error) {
	if len(d.Box) != 32 || len(d.Label) > 1024 {
		return nil, errBad
	}
	id, token := randomID(8), base64.RawURLEncoding.EncodeToString(randomBytes(32))
	if d.Label == nil {
		d.Label = []byte{}
	}
	now := s.store.now().Unix()
	_, err := tx.Exec("INSERT INTO devices(id, user, token, box, label, created, seen) VALUES(?, ?, ?, ?, ?, ?, ?)",
		id, user, hashOf([]byte(token)), d.Box, d.Label, now, now)
	return map[string]any{"user": user, "device": id, "token": token}, err
}

func (s *Server) makeLink(r *http.Request, c caller) (any, error) {
	in, err := read[struct {
		// Code is the hash of the code in the link.
		Code    []byte
		Kind    string
		Space   string
		Role    string
		Payload []byte
	}](r)
	if err != nil {
		return nil, err
	}
	if len(in.Code) != 32 || len(in.Payload) > 64<<10 {
		return nil, errBad
	}
	life := deviceLinkLife
	switch in.Kind {
	case "device":
		in.Space, in.Role = "", ""
	case "invite":
		life = linkLife
		a, err := s.access(in.Space, c)
		if err != nil {
			return nil, err
		}
		if !a.owns() {
			return nil, errForbidden
		}
		if !validRole(in.Role) {
			return nil, errBad
		}
	default:
		return nil, errBad
	}
	expires := s.store.now().Add(life).Unix()
	return map[string]any{"expires": expires}, s.store.tx(r.Context(), func(tx *sql.Tx) error {
		if _, err := tx.Exec("DELETE FROM links WHERE expires < ?", s.store.now().Unix()); err != nil {
			return err
		}
		_, err := tx.Exec("INSERT INTO links VALUES(?, ?, ?, ?, ?, ?, ?)",
			in.Code, in.Kind, c.user, in.Space, in.Role, in.Payload, expires)
		return err
	})
}

type link struct {
	kind, user, space, role string
	payload                 []byte
}

func (s *Server) link(code []byte) (link, error) {
	var l link
	err := s.store.db.QueryRow("SELECT kind, user, space, role, payload FROM links WHERE code = ? AND expires > ?",
		hashOf(code), s.store.now().Unix()).Scan(&l.kind, &l.user, &l.space, &l.role, &l.payload)
	if errors.Is(err, sql.ErrNoRows) {
		return l, fail(404, "link-gone")
	}
	return l, err
}

// openLink shows what a link holds and leaves it good.
func (s *Server) openLink(r *http.Request) (any, error) {
	in, err := read[struct{ Code []byte }](r)
	if err != nil {
		return nil, err
	}
	l, err := s.link(in.Code)
	if err != nil {
		return nil, err
	}
	return map[string]any{"kind": l.kind, "space": l.space, "role": l.role, "payload": l.payload}, nil
}

// useLink spends a link: a device of the same person, or a person let into a
// space, who may be new here or known by their token.
func (s *Server) useLink(r *http.Request) (any, error) {
	in, err := read[struct {
		Code   []byte
		User   *newUser
		Device *newDevice
		Cert   json.RawMessage
		// Key is the space's key out of the link, sealed by who joins to
		// themself so that their other devices find it.
		Key *sealedKey
	}](r)
	if err != nil {
		return nil, err
	}
	l, err := s.link(in.Code)
	if err != nil {
		return nil, err
	}
	var known caller
	if r.Header.Get("Authorization") != "" {
		if known, err = s.identify(r); err != nil {
			return nil, err
		}
	}
	if known.user == "" && in.Device == nil {
		return nil, errBad
	}
	out := any(map[string]any{"user": known.user, "device": known.device})
	err = s.store.tx(r.Context(), func(tx *sql.Tx) error {
		tag, err := tx.Exec("DELETE FROM links WHERE code = ?", hashOf(in.Code))
		if err != nil {
			return err
		}
		if n, _ := tag.RowsAffected(); n == 0 {
			return fail(404, "link-gone")
		}
		if l.kind == "device" {
			if in.Device == nil {
				return errBad
			}
			out, err = s.addDevice(tx, l.user, *in.Device)
			return err
		}
		user := known.user
		if user == "" {
			if !in.User.valid() {
				return errBad
			}
			if user, err = s.addUser(tx, in.User, false); err != nil {
				return err
			}
			if out, err = s.addDevice(tx, user, *in.Device); err != nil {
				return err
			}
		}
		if err := s.join(tx, l, user, in.Cert); err != nil {
			return err
		}
		return ownKey(tx, l.space, user, in.Key)
	})
	if err == nil && l.space != "" {
		s.hub.members(l.space)
	}
	return out, err
}

func (s *Server) join(tx *sql.Tx, l link, user string, raw json.RawMessage) error {
	var cert Cert
	if json.Unmarshal(raw, &cert) != nil || cert.Via == nil || cert.User != user || cert.Role != l.role || cert.By != l.user {
		return errBad
	}
	// Who made the link may have left since, or be an owner no more.
	var inviter string
	err := tx.QueryRow("SELECT role FROM members WHERE space = ? AND user = ? AND removed IS NULL", l.space, l.user).Scan(&inviter)
	if errors.Is(err, sql.ErrNoRows) || (err == nil && inviter != "owner") {
		return fail(404, "link-gone")
	}
	if err != nil {
		return err
	}
	owner, mine, err := signKeys(tx, l.user, user)
	if err != nil {
		return err
	}
	if string(mine) != string(cert.Sign) || !cert.check(l.space, owner) {
		return fail(403, "bad-certificate")
	}
	// Someone already in does not lose a role by opening a lesser link.
	var role string
	err = tx.QueryRow("SELECT role FROM members WHERE space = ? AND user = ? AND removed IS NULL", l.space, user).Scan(&role)
	if err == nil {
		return fail(409, "already-member")
	}
	if !errors.Is(err, sql.ErrNoRows) {
		return err
	}
	return putMember(tx, l.space, user, cert.Role, raw)
}

func signKeys(tx *sql.Tx, a, b string) (first, second []byte, err error) {
	if err = tx.QueryRow("SELECT sign FROM users WHERE id = ?", a).Scan(&first); err == nil {
		err = tx.QueryRow("SELECT sign FROM users WHERE id = ?", b).Scan(&second)
	}
	return
}

// challenges are the numbers a recovery signs, each good once for a minute.
type challenges struct {
	mu   sync.Mutex
	open map[string]time.Time
}

var pending = challenges{open: map[string]time.Time{}}

func (c *challenges) make(now time.Time) string {
	c.mu.Lock()
	defer c.mu.Unlock()
	for k, until := range c.open {
		if now.After(until) {
			delete(c.open, k)
		}
	}
	if len(c.open) > 10000 {
		return ""
	}
	nonce := randomID(16)
	c.open[nonce] = now.Add(time.Minute)
	return nonce
}

func (c *challenges) spend(nonce string, now time.Time) bool {
	c.mu.Lock()
	defer c.mu.Unlock()
	until, ok := c.open[nonce]
	delete(c.open, nonce)
	return ok && now.Before(until)
}

func (s *Server) challenge(*http.Request) (any, error) {
	nonce := pending.make(s.store.now())
	if nonce == "" {
		return nil, fail(429, "slow-down")
	}
	return map[string]any{"nonce": nonce}, nil
}

// recover lets in a device that has nothing but a person's identity, from the
// recovery code they printed.
func (s *Server) recover(r *http.Request) (any, error) {
	in, err := read[struct {
		Sign   []byte
		Nonce  string
		Sig    []byte
		Device newDevice
	}](r)
	if err != nil {
		return nil, err
	}
	if !pending.spend(in.Nonce, s.store.now()) {
		return nil, fail(403, "expired")
	}
	if !verify(in.Sign, in.Sig, "niman-recover-1", s.store.meta("server", ""), in.Nonce, hashHex(in.Device.Box)) {
		return nil, errAuth
	}
	var user string
	err = s.store.db.QueryRow("SELECT id FROM users WHERE sign = ?", in.Sign).Scan(&user)
	if errors.Is(err, sql.ErrNoRows) {
		return nil, fail(404, "unknown-identity")
	}
	if err != nil {
		return nil, err
	}
	var out any
	err = s.store.tx(r.Context(), func(tx *sql.Tx) error {
		out, err = s.addDevice(tx, user, in.Device)
		return err
	})
	return out, err
}

func (s *Server) me(r *http.Request, c caller) (any, error) {
	devices, err := rows(s.store.db, func(r *sql.Rows) (map[string]any, error) {
		var id string
		var label, box []byte
		var created, seen int64
		err := r.Scan(&id, &label, &box, &created, &seen)
		return map[string]any{"id": id, "label": label, "box": box, "created": created, "seen": seen, "current": id == c.device}, err
	}, "SELECT id, label, box, created, seen FROM devices WHERE user = ? AND blocked = 0 ORDER BY created", c.user)
	if err != nil {
		return nil, err
	}
	spaces, err := rows(s.store.db, func(r *sql.Rows) (map[string]any, error) {
		var id, kind, role string
		var last int64
		err := r.Scan(&id, &kind, &role, &last)
		return map[string]any{"id": id, "kind": kind, "role": role, "last": last}, err
	}, `SELECT s.id, s.kind, m.role, s.last FROM members m JOIN spaces s ON s.id = m.space
		WHERE m.user = ? AND m.removed IS NULL ORDER BY s.created`, c.user)
	if err != nil {
		return nil, err
	}
	var seed, past []byte
	if err := s.store.db.QueryRow("SELECT d.seed, u.past FROM devices d JOIN users u ON u.id = d.user WHERE d.id = ?", c.device).Scan(&seed, &past); err != nil {
		return nil, err
	}
	return map[string]any{"user": c.user, "admin": c.admin, "devices": devices, "spaces": spaces,
		"seed": seed, "past": past, "creates": c.admin || s.setting("creates") == "anyone"}, nil
}

// newIdentity replaces a person's keys, after a device was lost: the new ones
// are sealed to the devices that remain, and to the spaces' keys.
func (s *Server) newIdentity(r *http.Request, c caller) (any, error) {
	in, err := read[struct {
		Succession
		Past []byte
		// Seeds are the new keys, sealed to each device. The one asking may
		// seal them to itself too, and finds them if this answer is lost.
		Seeds map[string][]byte
		Keys  []sealedKey
		// Remove is the lost device, which goes in the same step.
		Remove string
	}](r)
	if err != nil {
		return nil, err
	}
	if in.Remove == c.device {
		return nil, errBad
	}
	err = s.store.tx(r.Context(), func(tx *sql.Tx) error {
		var sign []byte
		var text string
		if err := tx.QueryRow("SELECT sign, successions FROM users WHERE id = ?", c.user).Scan(&sign, &text); err != nil {
			return err
		}
		if string(sign) != string(in.Old) || !in.valid(c.user) {
			return errForbidden
		}
		var all []Succession
		if err := json.Unmarshal([]byte(text), &all); err != nil {
			return err
		}
		data, _ := json.Marshal(append(all, in.Succession))
		if _, err := tx.Exec("UPDATE users SET sign = ?, box = ?, past = ?, successions = ? WHERE id = ?",
			in.New, in.Box, in.Past, string(data), c.user); err != nil {
			return err
		}
		if _, err := tx.Exec("DELETE FROM devices WHERE id = ? AND user = ?", in.Remove, c.user); err != nil {
			return err
		}
		// Every device must be able to follow, or it is lost by surprise.
		ids, err := rows(tx, scanString, "SELECT id FROM devices WHERE user = ? AND blocked = 0", c.user)
		if err != nil {
			return err
		}
		for _, id := range ids {
			if len(in.Seeds[id]) == 0 {
				if id == c.device {
					continue
				}
				return fail(409, "devices-changed")
			}
			if _, err := tx.Exec("UPDATE devices SET seed = ? WHERE id = ?", in.Seeds[id], id); err != nil {
				return err
			}
		}
		for _, k := range in.Keys {
			if !keySigned(k.Space, k.Epoch, c.user, k.Sealed, k.Sig, in.New) {
				return errBad
			}
			if err := putKey(tx, k, c.user, c.user); err != nil {
				return err
			}
		}
		_, err = tx.Exec("DELETE FROM links WHERE user = ?", c.user)
		return err
	})
	if err == nil && in.Remove != "" {
		s.hub.drop(func(p *peer) bool { return p.device == in.Remove })
	}
	return nil, err
}

type querier interface {
	QueryContext(context.Context, string, ...any) (*sql.Rows, error)
}

// rows reads a whole answer; never nil, so that it is [] in JSON.
func rows[T any](q querier, scan func(*sql.Rows) (T, error), query string, args ...any) ([]T, error) {
	r, err := q.QueryContext(context.Background(), query, args...)
	if err != nil {
		return nil, err
	}
	defer r.Close()
	out := []T{}
	for r.Next() {
		v, err := scan(r)
		if err != nil {
			return nil, err
		}
		out = append(out, v)
	}
	return slices.Clip(out), r.Err()
}

func scanString(r *sql.Rows) (string, error) {
	var v string
	return v, r.Scan(&v)
}
