package main

import (
	"context"
	"database/sql"
	"encoding/json"
	"errors"
	"log/slog"
	"os"
	"path"
	"path/filepath"
	"runtime"
	"strings"
	"sync"
	"syscall"
	"time"
)

// Plain writes the folder of plain files of each library whose owner gave the
// server its key. The folder is to read: what is changed in it reaches no
// device, and may be written over.
type Plain struct {
	store *Store
	log   *slog.Logger
	mu    sync.Mutex
	bell  chan struct{}
}

func newPlain(store *Store, log *slog.Logger) *Plain {
	return &Plain{store: store, log: log, bell: make(chan struct{}, 1)}
}

var errNoKey = errors.New("no key for this generation yet")

func (p *Plain) root() string { return filepath.Join(p.store.dir, "plain") }

func (p *Plain) name(space string) string {
	var name string
	p.store.db.QueryRow("SELECT name FROM plain WHERE space = ?", space).Scan(&name)
	return name
}

// begin starts a folder, or gives the one there is the keys it lacks.
func (p *Plain) begin(space, name string, keys map[int64][]byte) (string, error) {
	for _, k := range keys {
		if len(k) != 32 {
			return "", errBad
		}
	}
	data, _ := json.Marshal(keys)
	if had := p.name(space); had != "" {
		name = had
	} else {
		name = folderName(name)
	}
	err := p.store.tx(context.Background(), func(tx *sql.Tx) error {
		for i := 0; ; i++ {
			var other string
			err := tx.QueryRow("SELECT space FROM plain WHERE name = ? COLLATE NOCASE AND space <> ?", name, space).Scan(&other)
			if errors.Is(err, sql.ErrNoRows) {
				break
			}
			if err != nil {
				return err
			}
			name = strings.TrimSuffix(name, "-"+space[:6]) + "-" + space[:6]
			if i > 1 {
				return fail(409, "name-taken")
			}
		}
		_, err := tx.Exec(`INSERT INTO plain VALUES(?, ?, ?, 0)
			ON CONFLICT(space) DO UPDATE SET keys = excluded.keys`, space, name, string(data))
		return err
	})
	p.wake()
	return name, err
}

func folderName(name string) string {
	name = strings.Map(func(r rune) rune {
		if r < 32 || strings.ContainsRune(`/\:*?"<>|`, r) {
			return '-'
		}
		return r
	}, name)
	name = strings.Trim(name, " .")
	if name == "" {
		return "library"
	}
	return name
}

// stop forgets the keys and deletes the folder.
func (p *Plain) stop(space string) error {
	p.mu.Lock()
	defer p.mu.Unlock()
	name := p.name(space)
	if name == "" {
		return nil
	}
	if err := p.store.tx(context.Background(), func(tx *sql.Tx) error {
		_, err := tx.Exec("DELETE FROM plain WHERE space = ?", space)
		return err
	}); err != nil {
		return err
	}
	return os.RemoveAll(filepath.Join(p.root(), name))
}

func (p *Plain) wake() {
	select {
	case p.bell <- struct{}{}:
	default:
	}
}

func (p *Plain) run(ctx context.Context) {
	for {
		p.catchUp(ctx)
		select {
		case <-ctx.Done():
			return
		case <-p.bell:
		case <-time.After(5 * time.Minute):
		}
	}
}

func (p *Plain) catchUp(ctx context.Context) {
	spaces, err := rows(p.store.db, scanString, "SELECT space FROM plain")
	if err != nil {
		p.log.Error("plain folders", "error", err)
		return
	}
	for _, space := range spaces {
		for ctx.Err() == nil {
			more, err := p.step(space)
			if err != nil && !errors.Is(err, errNoKey) {
				p.log.Error("plain folder stopped", "space", space, "error", err)
			}
			if err != nil || !more {
				break
			}
		}
	}
}

// step writes out the next commit of a space and says whether there may be
// another.
func (p *Plain) step(space string) (bool, error) {
	p.mu.Lock()
	defer p.mu.Unlock()
	var name, text string
	var seq, next int64
	db := p.store.db
	if err := db.QueryRow("SELECT name, keys, seq FROM plain WHERE space = ?", space).Scan(&name, &text, &seq); err != nil {
		if errors.Is(err, sql.ErrNoRows) {
			return false, nil
		}
		return false, err
	}
	err := db.QueryRow("SELECT seq FROM commits WHERE space = ? AND seq > ? ORDER BY seq LIMIT 1", space, seq).Scan(&next)
	if errors.Is(err, sql.ErrNoRows) {
		return false, nil
	}
	if err != nil {
		return false, err
	}
	keys := map[int64][]byte{}
	if err := json.Unmarshal([]byte(text), &keys); err != nil {
		return false, err
	}
	entries, err := rows(db, scanEntry, "SELECT path, seq, base, del, blob, sig, owner FROM versions WHERE space = ? AND seq = ? AND owner = '' ORDER BY del DESC, path", space, next)
	if err != nil {
		return false, err
	}
	dir := filepath.Join(p.root(), name)
	if err := os.MkdirAll(dir, 0o755); err != nil {
		return false, err
	}
	// Nothing in a note's name can lead out of a Root, not even a link.
	root, err := os.OpenRoot(dir)
	if err != nil {
		return false, err
	}
	defer root.Close()
	for _, e := range entries {
		if err := p.apply(root, keys, space, e); err != nil {
			if errors.Is(err, errNoKey) || diskFull(err) {
				return false, err
			}
			// One file with a name this disk refuses does not stop the others.
			p.log.Warn("plain folder: a file was not written", "space", space, "file", e.Path, "error", err)
		}
	}
	return true, p.store.tx(context.Background(), func(tx *sql.Tx) error {
		_, err := tx.Exec("UPDATE plain SET seq = ? WHERE space = ?", next, space)
		return err
	})
}

// diskFull says whether err passes once there is room, here or on Windows
// (ERROR_DISK_FULL): the file is written then.
func diskFull(err error) bool {
	return errors.Is(err, syscall.ENOSPC) || runtime.GOOS == "windows" && errors.Is(err, syscall.Errno(112))
}

func (p *Plain) apply(root *os.Root, keys map[int64][]byte, space string, e Entry) error {
	open := func(blob []byte) ([]byte, error) {
		epoch, _ := blobEpoch(blob)
		key, ok := keys[epoch]
		if !ok {
			return nil, errNoKey
		}
		return key, nil
	}
	key, err := open(e.Blob)
	if err != nil {
		return err
	}
	c, err := openEntry(key, space, e.Path, e.Blob)
	if err != nil {
		return err
	}
	if c.Kind == "mount" {
		return nil
	}
	name := filepath.FromSlash(c.Path)
	if c.Path == "" || !filepath.IsLocal(name) {
		return errors.New("not a name inside the folder")
	}
	if e.Del {
		if err := root.Remove(name); err != nil && !errors.Is(err, os.ErrNotExist) {
			return err
		}
		// The folders it leaves empty go too; the first that is not stops it.
		for dir := path.Dir(c.Path); dir != "."; dir = path.Dir(dir) {
			if root.Remove(filepath.FromSlash(dir)) != nil {
				break
			}
		}
		return nil
	}
	if err := root.MkdirAll(filepath.Dir(name), 0o755); err != nil {
		return err
	}
	temp := filepath.Join(filepath.Dir(name), ".niman-"+randomID(4))
	file, err := root.OpenFile(temp, os.O_CREATE|os.O_EXCL|os.O_WRONLY, 0o644)
	if err != nil {
		return err
	}
	defer root.Remove(temp)
	for _, hash := range c.Objects {
		blob, err := p.store.object(space, hash)
		if errors.Is(err, sql.ErrNoRows) {
			// Thinned already: a later commit has what is there now.
			file.Close()
			return nil
		}
		if err == nil {
			if key, err = open(blob); err == nil {
				var data []byte
				if data, err = openBlob(key, blob, "object", space); err == nil {
					_, err = file.Write(data)
				}
			}
		}
		if err != nil {
			file.Close()
			return err
		}
	}
	if err := file.Close(); err != nil {
		return err
	}
	when := time.Unix(c.Modified, 0)
	root.Chtimes(temp, when, when)
	return root.Rename(temp, name)
}
