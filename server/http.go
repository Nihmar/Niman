package main

import (
	"context"
	"database/sql"
	"encoding/json"
	"errors"
	"io"
	"log/slog"
	"net"
	"net/http"
	"net/netip"
	"regexp"
	"strings"
	"sync"
	"time"
)

const (
	protocol = 1
	// maxObject is the largest encrypted piece: 4 MiB of content and what the
	// encryption and an unlucky compression add.
	maxObject = 4<<20 + 64<<10
	// maxBody is the largest JSON request; a commit of many files is one.
	maxBody = 48 << 20
)

// Server answers the requests.
type Server struct {
	store *Store
	hub   *Hub
	plain *Plain
	admin *Admin
	guess *limiter
	// strangers and busy keep one address without a login, and one device, from
	// taking the server for themselves.
	strangers, busy *limiter
	log             *slog.Logger
	start           time.Time
	backup          func(context.Context, string) error
	// secure is how it is reached: "domain", "certificate", or "" for http.
	secure string
}

func newServer(store *Store, log *slog.Logger) *Server {
	s := &Server{store: store, log: log, start: time.Now(),
		guess:     newLimiter(20, time.Minute),
		strangers: newLimiter(600, time.Minute),
		// Far over what the first sync of a large library asks for.
		busy: newLimiter(60_000, time.Minute)}
	s.hub = newHub(s)
	s.plain = newPlain(store, log)
	s.admin = newAdmin(s)
	s.backup = store.backup
	return s
}

// caller is who a request comes from.
type caller struct {
	user, device string
	admin        bool
}

// failure is an answer that is not a success; code is for the app to act on.
type failure struct {
	status int
	code   string
	extra  map[string]any
}

func (f *failure) Error() string { return f.code }

func fail(status int, code string) error { return &failure{status: status, code: code} }

var (
	errAuth      = fail(401, "unauthorized")
	errForbidden = fail(403, "forbidden")
	errNotFound  = fail(404, "not-found")
	errBad       = fail(400, "bad-request")
	errSlowDown  = fail(429, "slow-down")
)

func (s *Server) handler() http.Handler {
	mux := http.NewServeMux()
	open := func(pattern string, f func(*http.Request) (any, error)) {
		mux.HandleFunc(pattern, func(w http.ResponseWriter, r *http.Request) {
			s.answer(w, r, func() (any, error) { return f(r) })
		})
	}
	// guarded is for what anyone may call and could be guessed at.
	guarded := func(pattern string, f func(*http.Request) (any, error)) {
		open(pattern, func(r *http.Request) (any, error) {
			if !s.guess.allow(address(r)) {
				return nil, errSlowDown
			}
			return f(r)
		})
	}
	auth := func(pattern string, f func(*http.Request, caller) (any, error)) {
		open(pattern, func(r *http.Request) (any, error) {
			c, err := s.identify(r)
			if err != nil {
				return nil, err
			}
			return f(r, c)
		})
	}
	member := func(pattern string, f func(*http.Request, caller, access) (any, error)) {
		auth(pattern, func(r *http.Request, c caller) (any, error) {
			a, err := s.access(r.PathValue("space"), c)
			if err != nil {
				return nil, err
			}
			return f(r, c, a)
		})
	}

	stranger := func(pattern string, f func(*http.Request) (any, error)) {
		open(pattern, func(r *http.Request) (any, error) {
			if !s.strangers.allow(address(r)) {
				return nil, errSlowDown
			}
			return f(r)
		})
	}

	stranger("GET /v1/info", s.info)
	guarded("POST /v1/setup", s.setup)
	guarded("POST /v1/links/open", s.openLink)
	guarded("POST /v1/links/use", s.useLink)
	guarded("POST /v1/recover", s.recover)
	stranger("GET /v1/challenge", s.challenge)
	auth("POST /v1/links", s.makeLink)
	auth("GET /v1/me", s.me)
	auth("POST /v1/me/identity", s.newIdentity)
	auth("DELETE /v1/devices/{device}", s.removeDevice)
	auth("POST /v1/admin/code", s.adminCode)
	auth("POST /v1/spaces", s.makeSpace)
	member("GET /v1/spaces/{space}", s.space)
	member("DELETE /v1/spaces/{space}", s.deleteSpace)
	member("PUT /v1/spaces/{space}/key", s.putOwnKey)
	member("POST /v1/spaces/{space}/rekey", s.rekey)
	member("PUT /v1/spaces/{space}/members/{user}", s.setRole)
	member("DELETE /v1/spaces/{space}/members/{user}", s.leave)
	member("PUT /v1/spaces/{space}/plain", s.setPlain)
	member("GET /v1/spaces/{space}/changes", s.changes)
	member("GET /v1/spaces/{space}/heads", s.heads)
	member("POST /v1/spaces/{space}/commits", s.commit)
	member("POST /v1/spaces/{space}/objects/missing", s.missing)
	member("PUT /v1/spaces/{space}/objects/{hash}", s.putObject)
	member("GET /v1/spaces/{space}/objects/{hash}", s.getObject)
	member("GET /v1/spaces/{space}/deleted", s.deleted)
	member("GET /v1/spaces/{space}/files/{path}/versions", s.versions)
	member("POST /v1/spaces/{space}/files/{path}/keep", s.keep)
	member("DELETE /v1/spaces/{space}/files/{path}", s.erase)
	mux.HandleFunc("GET /v1/live", s.hub.serve)
	s.admin.routes(mux)
	return mux
}

// raw is an answer that is bytes, not JSON.
type raw []byte

func (s *Server) answer(w http.ResponseWriter, r *http.Request, f func() (any, error)) {
	limit := int64(maxBody)
	if strings.Contains(r.URL.Path, "/objects/") {
		limit = maxObject
	}
	r.Body = http.MaxBytesReader(w, r.Body, limit)
	value, err := f()
	w.Header().Set("Cache-Control", "no-store")
	w.Header().Set("X-Content-Type-Options", "nosniff")
	if err != nil {
		s.refuse(w, r, err)
		return
	}
	if data, ok := value.(raw); ok {
		w.Header().Set("Content-Type", "application/octet-stream")
		w.Write(data)
		return
	}
	if value == nil {
		value = map[string]any{}
	}
	w.Header().Set("Content-Type", "application/json")
	json.NewEncoder(w).Encode(value)
}

func (s *Server) refuse(w http.ResponseWriter, r *http.Request, err error) {
	var f *failure
	var large *http.MaxBytesError
	switch {
	case errors.As(err, &f):
	case errors.As(err, &large):
		f = &failure{status: 413, code: "too-large"}
	case errors.Is(err, sql.ErrNoRows):
		f = errNotFound.(*failure)
	case errors.Is(err, context.Canceled):
		return
	default:
		// The address holds hidden names only, so it may be logged.
		s.log.Error("request failed", "method", r.Method, "path", r.URL.Path, "error", err)
		s.store.tx(context.Background(), func(tx *sql.Tx) error { return s.store.count(tx, "errors", 1) })
		f = &failure{status: 500, code: "internal"}
	}
	if f.status == 429 {
		w.Header().Set("Retry-After", "30")
	}
	body := map[string]any{"error": f.code}
	for k, v := range f.extra {
		body[k] = v
	}
	w.Header().Set("Content-Type", "application/json")
	w.WriteHeader(f.status)
	json.NewEncoder(w).Encode(body)
}

func read[T any](r *http.Request) (T, error) {
	var value T
	if err := json.NewDecoder(r.Body).Decode(&value); err != nil {
		var large *http.MaxBytesError
		if errors.As(err, &large) {
			return value, err
		}
		return value, errBad
	}
	io.Copy(io.Discard, r.Body)
	return value, nil
}

// identify finds the device a request's token belongs to.
func (s *Server) identify(r *http.Request) (caller, error) {
	token, ok := strings.CutPrefix(r.Header.Get("Authorization"), "Bearer ")
	if !ok || token == "" {
		return caller{}, errAuth
	}
	var c caller
	var blocked bool
	var seen int64
	err := s.store.db.QueryRow(`SELECT d.id, d.user, d.blocked, d.seen, u.admin
		FROM devices d JOIN users u ON u.id = d.user WHERE d.token = ?`,
		hashOf([]byte(token))).Scan(&c.device, &c.user, &blocked, &seen, &c.admin)
	if errors.Is(err, sql.ErrNoRows) || blocked {
		if !s.strangers.allow(address(r)) {
			return caller{}, errSlowDown
		}
		return caller{}, errAuth
	}
	if err != nil {
		return caller{}, err
	}
	if !s.busy.allow(c.device) {
		return caller{}, errSlowDown
	}
	if now := s.store.now().Unix(); now-seen > 60 {
		s.store.tx(r.Context(), func(tx *sql.Tx) error {
			_, err := tx.Exec("UPDATE devices SET seen = ? WHERE id = ?", now, c.device)
			return err
		})
	}
	return c, nil
}

// access is what the caller may do in one space.
type access struct {
	space string
	role  string
	epoch int64
}

func (a access) writes() bool { return a.role == "owner" || a.role == "editor" }
func (a access) owns() bool   { return a.role == "owner" }

// access answers 404 for a space the caller is no part of: that it exists is
// not theirs to know.
func (s *Server) access(space string, c caller) (access, error) {
	a := access{space: space}
	err := s.store.db.QueryRow(`SELECT m.role, s.epoch FROM members m JOIN spaces s ON s.id = m.space
		WHERE m.space = ? AND m.user = ? AND m.removed IS NULL`, space, c.user).Scan(&a.role, &a.epoch)
	return a, err
}

var hexName = regexp.MustCompile(`^[0-9a-f]+$`)
var domainName = regexp.MustCompile(`^([a-z0-9]([a-z0-9-]{0,61}[a-z0-9])?\.)+[a-z]([a-z0-9-]{0,61}[a-z0-9])$`)

// isDomain says whether s can be the name of a certificate: a public one, with
// a dot in it, and no address.
func isDomain(s string) bool {
	return len(s) <= 253 && domainName.MatchString(s) && net.ParseIP(s) == nil
}

func isHex(s string, bytes int) bool { return len(s) == bytes*2 && hexName.MatchString(s) }

// address is where a request comes from, to count guesses by. A proxy on a
// private address is believed about the client it speaks for.
func address(r *http.Request) string {
	host, _, err := net.SplitHostPort(r.RemoteAddr)
	if err != nil {
		host = r.RemoteAddr
	}
	if forwarded := r.Header.Get("X-Forwarded-For"); forwarded != "" && private(host) {
		parts := strings.Split(forwarded, ",")
		return strings.TrimSpace(parts[len(parts)-1])
	}
	return host
}

func private(host string) bool {
	ip, err := netip.ParseAddr(host)
	if err != nil {
		return false
	}
	ip = ip.Unmap()
	return ip.IsLoopback() || ip.IsPrivate() || ip.IsLinkLocalUnicast()
}

// limiter allows so many tries an address in a stretch of time.
type limiter struct {
	mu    sync.Mutex
	max   int
	every time.Duration
	tries map[string]int
	since time.Time
}

func newLimiter(max int, every time.Duration) *limiter {
	return &limiter{max: max, every: every, tries: map[string]int{}, since: time.Now()}
}

func (l *limiter) allow(who string) bool {
	l.mu.Lock()
	defer l.mu.Unlock()
	if time.Since(l.since) > l.every {
		l.tries, l.since = map[string]int{}, time.Now()
	}
	l.tries[who]++
	return l.tries[who] <= l.max
}
