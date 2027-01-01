package main

import (
	"context"
	"database/sql"
	_ "embed"
	"net/http"
	"os"
	"path/filepath"
	"strconv"
	"strings"
	"sync"
	"time"
)

//go:embed join.html
var joinPage []byte

//go:embed admin.html
var adminPage []byte

// settings are what the page can change, with the value each starts at.
var settings = map[string]string{
	"creates":                  "admin", // who may add a library: admin or anyone
	"quota":                    "0",     // MiB a space, 0 for no limit
	"history-all-hours":        "24",
	"history-ten-minutes-days": "30",
	"history-days":             "0", // 0 keeps one a day for ever
	"backup-hours":             "0", // 0 for no schedule
	"admin-anywhere":           "no",
	"look-for-updates":         "no",
	"domain":                   "", // the name of its certificate, from the next start
}

func (s *Server) setting(name string) string { return s.store.meta("set."+name, settings[name]) }

// Admin is the server's own page: state, statistics, settings. It never shows
// a note, a name of a file, or who a person is.
type Admin struct {
	server *Server
	mu     sync.Mutex
	codes  map[string]time.Time
	// sessions are kept in memory: a restart asks for a code again.
	sessions map[string]time.Time
	backup   struct {
		running bool
		err     string
	}
	newer updates
}

const sessionLife = 12 * time.Hour

func newAdmin(s *Server) *Admin {
	return &Admin{server: s, codes: map[string]time.Time{}, sessions: map[string]time.Time{}}
}

// code makes a code that opens the page once, within ten minutes.
func (a *Admin) code() string {
	a.mu.Lock()
	defer a.mu.Unlock()
	now := time.Now()
	for c, until := range a.codes {
		if now.After(until) {
			delete(a.codes, c)
		}
	}
	code := readableCode()
	a.codes[code] = now.Add(10 * time.Minute)
	return code
}

func (s *Server) adminCode(_ *http.Request, c caller) (any, error) {
	if !c.admin {
		return nil, errForbidden
	}
	return map[string]any{"code": s.admin.code()}, nil
}

// near says whether a request may reach the page at all: from the local
// network, unless the owner opened it to everywhere. One that came through a
// proxy is judged by the address the proxy gives.
func (a *Admin) near(r *http.Request) bool {
	return private(address(r)) || a.server.setting("admin-anywhere") == "yes"
}

func (a *Admin) routes(mux *http.ServeMux) {
	mux.HandleFunc("GET /{$}", func(w http.ResponseWriter, r *http.Request) {
		if !a.near(r) {
			http.NotFound(w, r)
			return
		}
		h := w.Header()
		h.Set("Content-Type", "text/html; charset=utf-8")
		h.Set("Content-Security-Policy", "default-src 'none'; style-src 'unsafe-inline'; script-src 'unsafe-inline'; connect-src 'self'; form-action 'none'; frame-ancestors 'none'; base-uri 'none'")
		h.Set("Referrer-Policy", "no-referrer")
		h.Set("Cache-Control", "no-store")
		w.Write(adminPage)
	})
	// Where the camera of a phone lands from a link's picture: the link is for
	// the app, and what comes after its # has not reached this server.
	mux.HandleFunc("GET /join", func(w http.ResponseWriter, r *http.Request) {
		h := w.Header()
		h.Set("Content-Type", "text/html; charset=utf-8")
		h.Set("Content-Security-Policy", "default-src 'none'; style-src 'unsafe-inline'; script-src 'unsafe-inline'; form-action 'none'; frame-ancestors 'none'; base-uri 'none'")
		h.Set("Referrer-Policy", "no-referrer")
		h.Set("Cache-Control", "no-store")
		w.Write(joinPage)
	})
	handle := func(pattern string, session bool, f func(http.ResponseWriter, *http.Request) (any, error)) {
		mux.HandleFunc(pattern, func(w http.ResponseWriter, r *http.Request) {
			a.server.answer(w, r, func() (any, error) {
				if !a.near(r) {
					return nil, errNotFound
				}
				if session && !a.signedIn(r) {
					return nil, errAuth
				}
				return f(w, r)
			})
		})
	}
	handle("POST /admin/login", false, a.login)
	handle("GET /admin/state", true, a.state)
	handle("POST /admin/settings", true, a.save)
	handle("POST /admin/backup", true, func(http.ResponseWriter, *http.Request) (any, error) {
		go a.runBackup(context.Background())
		return nil, nil
	})
	handle("POST /admin/devices/{device}", true, a.block)
}

func (a *Admin) signedIn(r *http.Request) bool {
	cookie, err := r.Cookie("niman")
	// SameSite keeps other sites out; the header, which a form cannot send,
	// does it again for an old browser.
	if err != nil || (r.Method != http.MethodGet && r.Header.Get("X-Niman") == "") {
		return false
	}
	a.mu.Lock()
	defer a.mu.Unlock()
	return time.Now().Before(a.sessions[cookie.Value])
}

func (a *Admin) login(w http.ResponseWriter, r *http.Request) (any, error) {
	if !a.server.guess.allow(address(r)) {
		return nil, errSlowDown
	}
	in, err := read[struct{ Code string }](r)
	if err != nil {
		return nil, err
	}
	a.mu.Lock()
	defer a.mu.Unlock()
	// One made on the machine itself, by "niman-server code".
	if until, code, ok := strings.Cut(a.server.store.meta("page-code", ""), " "); ok {
		seconds, _ := strconv.ParseInt(until, 10, 64)
		a.codes[code] = time.Unix(seconds, 0)
		if err := a.server.store.setMeta("page-code", ""); err != nil {
			return nil, err
		}
	}
	for code, until := range a.codes {
		if sameCode(code, in.Code) && time.Now().Before(until) {
			delete(a.codes, code)
			session := randomID(32)
			for s, until := range a.sessions {
				if time.Now().After(until) {
					delete(a.sessions, s)
				}
			}
			a.sessions[session] = time.Now().Add(sessionLife)
			http.SetCookie(w, &http.Cookie{Name: "niman", Value: session, Path: "/admin", HttpOnly: true,
				SameSite: http.SameSiteStrictMode, MaxAge: int(sessionLife / time.Second),
				Secure: r.TLS != nil || r.Header.Get("X-Forwarded-Proto") == "https"})
			return nil, nil
		}
	}
	return nil, fail(403, "wrong-code")
}

func (a *Admin) state(http.ResponseWriter, *http.Request) (any, error) {
	db := a.server.store.db
	spaces, err := rows(db, func(r *sql.Rows) (map[string]any, error) {
		var id, kind string
		var files, size, grown, last, members int64
		var plain sql.NullString
		err := r.Scan(&id, &kind, &files, &size, &grown, &last, &members, &plain)
		return map[string]any{"id": id[:6], "kind": kind, "files": files, "size": size, "grown": grown, "last": last, "members": members, "plain": plain.String}, err
	}, `SELECT s.id, s.kind,
		(SELECT count(*) FROM versions WHERE space = s.id AND head = 1 AND del = 0),
		(SELECT coalesce(sum(size), 0) FROM objects WHERE space = s.id),
		(SELECT coalesce(sum(size), 0) FROM objects WHERE space = s.id AND created >= ?),
		coalesce((SELECT at FROM commits WHERE space = s.id AND seq = s.last), 0),
		(SELECT count(*) FROM members WHERE space = s.id AND removed IS NULL),
		(SELECT name FROM plain WHERE space = s.id)
		FROM spaces s ORDER BY s.created`, a.server.store.now().AddDate(0, 0, -30).Unix())
	if err != nil {
		return nil, err
	}
	online := a.server.hub.connected()
	people := map[string]int{}
	devices, err := rows(db, func(r *sql.Rows) (map[string]any, error) {
		var id, user string
		var created, seen int64
		var blocked bool
		err := r.Scan(&id, &user, &created, &seen, &blocked)
		if people[user] == 0 {
			people[user] = len(people) + 1
		}
		return map[string]any{"id": id, "person": people[user], "created": created, "seen": seen, "blocked": blocked, "online": online[id]}, err
	}, "SELECT d.id, d.user, d.created, d.seen, d.blocked FROM devices d JOIN users u ON u.id = d.user ORDER BY u.created, d.created")
	if err != nil {
		return nil, err
	}
	stats, err := rows(db, func(r *sql.Rows) (map[string]any, error) {
		var day, name string
		var value int64
		err := r.Scan(&day, &name, &value)
		return map[string]any{"day": day, "name": name, "value": value}, err
	}, "SELECT day, name, value FROM stats WHERE day >= ? ORDER BY day", a.server.store.now().UTC().AddDate(0, 0, -29).Format("2006-01-02"))
	if err != nil {
		return nil, err
	}
	values := map[string]string{}
	for name := range settings {
		values[name] = a.server.setting(name)
	}
	a.mu.Lock()
	backup := map[string]any{"running": a.backup.running, "error": a.backup.err, "last": lastBackup(a.server.store)}
	a.mu.Unlock()
	return map[string]any{"version": version, "started": a.server.start.Unix(), "size": folderSize(a.server.store.dir),
		"newer": a.newer.found(), "secure": a.server.secure,
		"spaces": spaces, "devices": devices, "stats": stats, "settings": values, "backup": backup}, nil
}

func (a *Admin) save(_ http.ResponseWriter, r *http.Request) (any, error) {
	in, err := read[map[string]string](r)
	if err != nil {
		return nil, err
	}
	for name, value := range in {
		if _, ok := settings[name]; !ok {
			return nil, errBad
		}
		switch name {
		case "creates":
			if value != "admin" && value != "anyone" {
				return nil, errBad
			}
		case "domain":
			if value != "" && !isDomain(value) {
				return nil, errBad
			}
		case "admin-anywhere", "look-for-updates":
			if value != "yes" && value != "no" {
				return nil, errBad
			}
		default:
			if n, err := strconv.Atoi(value); err != nil || n < 0 || n > 1<<30 {
				return nil, errBad
			}
		}
	}
	for name, value := range in {
		if err := a.server.store.setMeta("set."+name, value); err != nil {
			return nil, err
		}
	}
	if in["look-for-updates"] == "yes" {
		go a.lookForUpdates(context.WithoutCancel(r.Context()))
	}
	return nil, nil
}

func (a *Admin) block(_ http.ResponseWriter, r *http.Request) (any, error) {
	in, err := read[struct{ Blocked bool }](r)
	if err != nil {
		return nil, err
	}
	id := r.PathValue("device")
	err = a.server.store.tx(r.Context(), func(tx *sql.Tx) error {
		_, err := tx.Exec("UPDATE devices SET blocked = ? WHERE id = ?", in.Blocked, id)
		return err
	})
	if err == nil && in.Blocked {
		a.server.hub.drop(func(p *peer) bool { return p.device == id })
	}
	return nil, err
}

func backupDir(s *Store) string {
	if dir := os.Getenv("NIMAN_BACKUP"); dir != "" {
		return dir
	}
	return filepath.Join(s.dir, "backup")
}

func lastBackup(s *Store) int64 {
	n, _ := strconv.ParseInt(s.meta("backup", "0"), 10, 64)
	return n
}

func (a *Admin) runBackup(ctx context.Context) {
	a.mu.Lock()
	if a.backup.running {
		a.mu.Unlock()
		return
	}
	a.backup.running = true
	a.mu.Unlock()
	store := a.server.store
	err := a.server.backup(ctx, backupDir(store))
	if err == nil {
		err = store.setMeta("backup", strconv.FormatInt(store.now().Unix(), 10))
	}
	a.mu.Lock()
	defer a.mu.Unlock()
	a.backup.running, a.backup.err = false, ""
	if err != nil {
		a.backup.err = err.Error()
		a.server.log.Error("backup failed", "error", err)
	}
}

func folderSize(dir string) int64 {
	var total int64
	filepath.WalkDir(dir, func(_ string, d os.DirEntry, err error) error {
		if err == nil && !d.IsDir() {
			if info, err := d.Info(); err == nil {
				total += info.Size()
			}
		}
		return nil
	})
	return total
}

// chores are what the server does by the clock.
func (s *Server) chores(ctx context.Context) {
	minute := time.NewTicker(time.Minute)
	defer minute.Stop()
	var thinned, looked, copied time.Time
	for {
		if time.Since(looked) > 24*time.Hour {
			looked = time.Now()
			go s.admin.lookForUpdates(ctx)
		}
		if time.Since(thinned) > 6*time.Hour {
			thinned = time.Now()
			if err := s.thin(ctx); err != nil {
				s.log.Error("thinning failed", "error", err)
			}
		}
		if every, _ := strconv.Atoi(s.setting("backup-hours")); every > 0 &&
			s.store.now().Unix()-lastBackup(s.store) >= int64(every)*3600 &&
			// One that failed is tried again, but not every minute.
			time.Since(copied) >= time.Hour {
			copied = time.Now()
			s.admin.runBackup(ctx)
		}
		s.hub.tidy()
		select {
		case <-ctx.Done():
			return
		case <-minute.C:
		}
	}
}
