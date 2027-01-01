package main

import (
	"context"
	"crypto/rand"
	"crypto/sha256"
	"database/sql"
	"encoding/hex"
	"errors"
	"fmt"
	"os"
	"path/filepath"
	"sync"
	"time"

	_ "modernc.org/sqlite"
)

// inlineLimit is the size up to which an encrypted object lives in the
// database: SQLite reads and writes small ones faster than files.
const inlineLimit = 64 << 10

// Store is everything the server keeps: a database and a folder of encrypted
// objects that are written once and never changed.
type Store struct {
	dir string
	db  *sql.DB
	// write serialises the transactions that write: SQLite takes one at a
	// time, and a queue here is cheaper than its busy retries.
	write sync.Mutex
	now   func() time.Time
}

// migrations bring a database from one version to the next; the index is the
// version it starts from. Never edit one that was released: add another.
var migrations = []string{`
CREATE TABLE meta(key TEXT PRIMARY KEY, value TEXT NOT NULL) WITHOUT ROWID;
CREATE TABLE users(
  id TEXT PRIMARY KEY, sign BLOB NOT NULL, box BLOB NOT NULL,
  admin INTEGER NOT NULL DEFAULT 0, successions TEXT NOT NULL DEFAULT '[]',
  past BLOB,
  created INTEGER NOT NULL);
CREATE TABLE devices(
  id TEXT PRIMARY KEY, user TEXT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  token BLOB NOT NULL UNIQUE, box BLOB NOT NULL, label BLOB NOT NULL,
  seed BLOB, created INTEGER NOT NULL, seen INTEGER NOT NULL,
  blocked INTEGER NOT NULL DEFAULT 0);
CREATE INDEX devices_user ON devices(user);
CREATE TABLE spaces(
  id TEXT PRIMARY KEY, nonce BLOB NOT NULL, creator TEXT NOT NULL,
  kind TEXT NOT NULL, epoch INTEGER NOT NULL DEFAULT 1,
  last INTEGER NOT NULL DEFAULT 0, hash TEXT NOT NULL,
  created INTEGER NOT NULL);
CREATE TABLE members(
  space TEXT NOT NULL REFERENCES spaces(id) ON DELETE CASCADE,
  user TEXT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  role TEXT NOT NULL, cert TEXT NOT NULL, removed INTEGER,
  PRIMARY KEY(space, user)) WITHOUT ROWID;
CREATE INDEX members_user ON members(user);
CREATE TABLE epochs(
  space TEXT NOT NULL REFERENCES spaces(id) ON DELETE CASCADE,
  epoch INTEGER NOT NULL, previous BLOB NOT NULL,
  PRIMARY KEY(space, epoch)) WITHOUT ROWID;
CREATE TABLE keys(
  space TEXT NOT NULL REFERENCES spaces(id) ON DELETE CASCADE,
  epoch INTEGER NOT NULL, user TEXT NOT NULL,
  sealed BLOB NOT NULL, by TEXT NOT NULL, sig BLOB NOT NULL,
  PRIMARY KEY(space, epoch, user)) WITHOUT ROWID;
CREATE TABLE commits(
  space TEXT NOT NULL REFERENCES spaces(id) ON DELETE CASCADE,
  seq INTEGER NOT NULL, hash TEXT NOT NULL, digest TEXT NOT NULL,
  user TEXT NOT NULL, device TEXT NOT NULL, at INTEGER NOT NULL,
  thinned INTEGER NOT NULL DEFAULT 0,
  PRIMARY KEY(space, seq)) WITHOUT ROWID;
CREATE TABLE versions(
  space TEXT NOT NULL REFERENCES spaces(id) ON DELETE CASCADE,
  path TEXT NOT NULL, seq INTEGER NOT NULL, base INTEGER NOT NULL,
  del INTEGER NOT NULL, blob BLOB NOT NULL, sig BLOB NOT NULL,
  owner TEXT NOT NULL DEFAULT '', size INTEGER NOT NULL,
  at INTEGER NOT NULL, keep INTEGER NOT NULL DEFAULT 0,
  head INTEGER NOT NULL,
  PRIMARY KEY(space, path, seq)) WITHOUT ROWID;
CREATE INDEX versions_seq ON versions(space, seq);
CREATE INDEX versions_old ON versions(space, at) WHERE head = 0;
CREATE TABLE refs(
  hash TEXT NOT NULL, space TEXT NOT NULL, path TEXT NOT NULL,
  seq INTEGER NOT NULL,
  PRIMARY KEY(hash, space, path, seq)) WITHOUT ROWID;
CREATE INDEX refs_version ON refs(space, path, seq);
CREATE TABLE objects(
  space TEXT NOT NULL, hash TEXT NOT NULL, size INTEGER NOT NULL,
  data BLOB, created INTEGER NOT NULL,
  PRIMARY KEY(space, hash)) WITHOUT ROWID;
CREATE INDEX objects_hash ON objects(hash);
CREATE TABLE links(
  code BLOB PRIMARY KEY, kind TEXT NOT NULL, user TEXT NOT NULL,
  space TEXT NOT NULL DEFAULT '', role TEXT NOT NULL DEFAULT '',
  payload BLOB NOT NULL, expires INTEGER NOT NULL) WITHOUT ROWID;
CREATE TABLE plain(
  space TEXT PRIMARY KEY REFERENCES spaces(id) ON DELETE CASCADE,
  name TEXT NOT NULL UNIQUE, keys TEXT NOT NULL, seq INTEGER NOT NULL);
CREATE TABLE stats(
  day TEXT NOT NULL, name TEXT NOT NULL, value INTEGER NOT NULL,
  PRIMARY KEY(day, name)) WITHOUT ROWID;
`, `
-- The certificates a member had before: who they let in as an owner, and what
-- they wrote as an editor, is good by those, whatever they are now.
ALTER TABLE members ADD COLUMN past TEXT NOT NULL DEFAULT '[]';
`}

// openStore opens the data in dir, making it when it is not there.
func openStore(dir string) (*Store, error) {
	if err := os.MkdirAll(filepath.Join(dir, "objects"), 0o700); err != nil {
		return nil, err
	}
	file := filepath.Join(dir, "niman.db")
	db, err := sql.Open("sqlite", "file:"+filepath.ToSlash(file)+
		"?_pragma=journal_mode(WAL)&_pragma=synchronous(NORMAL)"+
		"&_pragma=foreign_keys(1)&_pragma=busy_timeout(10000)"+
		"&_pragma=cache_size(-16000)&_txlock=immediate")
	if err != nil {
		return nil, err
	}
	db.SetMaxOpenConns(8)
	s := &Store{dir: dir, db: db, now: time.Now}
	if err := s.migrate(file); err != nil {
		db.Close()
		return nil, err
	}
	return s, nil
}

func (s *Store) migrate(file string) error {
	var version int
	if err := s.db.QueryRow("PRAGMA user_version").Scan(&version); err != nil {
		return fmt.Errorf("the database cannot be read: %w", err)
	}
	if version > len(migrations) {
		return fmt.Errorf("the data is from a newer server (version %d, this one knows %d)", version, len(migrations))
	}
	if version == len(migrations) {
		return nil
	}
	if version > 0 {
		// A copy to go back to, made by SQLite so it is whole.
		before := fmt.Sprintf("%s.before-v%d", file, len(migrations))
		os.Remove(before)
		if _, err := s.db.Exec("VACUUM INTO ?", before); err != nil {
			return fmt.Errorf("the copy before the upgrade failed: %w", err)
		}
	}
	return s.tx(context.Background(), func(tx *sql.Tx) error {
		for i := version; i < len(migrations); i++ {
			if _, err := tx.Exec(migrations[i]); err != nil {
				return fmt.Errorf("migration %d: %w", i+1, err)
			}
		}
		if version == 0 {
			if _, err := tx.Exec("INSERT INTO meta VALUES('server', ?)", randomID(16)); err != nil {
				return err
			}
		}
		_, err := tx.Exec(fmt.Sprintf("PRAGMA user_version = %d", len(migrations)))
		return err
	})
}

// tx runs f in a transaction that may write.
func (s *Store) tx(ctx context.Context, f func(*sql.Tx) error) error {
	s.write.Lock()
	defer s.write.Unlock()
	tx, err := s.db.BeginTx(ctx, nil)
	if err != nil {
		return err
	}
	defer tx.Rollback()
	if err := f(tx); err != nil {
		return err
	}
	return tx.Commit()
}

// reading is a transaction that only reads, and sees the data as it is now
// whatever is written meanwhile.
func (s *Store) reading(ctx context.Context) (*sql.Tx, error) {
	return s.db.BeginTx(ctx, &sql.TxOptions{ReadOnly: true})
}

func (s *Store) meta(key, fallback string) string {
	var value string
	if s.db.QueryRow("SELECT value FROM meta WHERE key = ?", key).Scan(&value) != nil {
		return fallback
	}
	return value
}

func (s *Store) setMeta(key, value string) error {
	return s.tx(context.Background(), func(tx *sql.Tx) error {
		_, err := tx.Exec("INSERT OR REPLACE INTO meta VALUES(?, ?)", key, value)
		return err
	})
}

// count adds n to today's counter called name.
func (s *Store) count(tx *sql.Tx, name string, n int64) error {
	_, err := tx.Exec(`INSERT INTO stats VALUES(?, ?, ?)
		ON CONFLICT(day, name) DO UPDATE SET value = value + excluded.value`,
		s.now().UTC().Format("2006-01-02"), name, n)
	return err
}

func (s *Store) objectFile(space, hash string) string {
	return filepath.Join(s.dir, "objects", space, hash[:2], hash)
}

// putObject keeps an encrypted object under the hash of its bytes; the caller
// has checked the hash. Twice is once.
func (s *Store) putObject(space, hash string, data []byte) error {
	var inline []byte
	if len(data) <= inlineLimit {
		inline = data
	} else if err := s.writeObjectFile(space, hash, data); err != nil {
		return err
	}
	return s.tx(context.Background(), func(tx *sql.Tx) error {
		// The sweep may have taken a file that was there already; it waits
		// for this one now.
		if inline == nil {
			if err := s.writeObjectFile(space, hash, data); err != nil {
				return err
			}
		}
		return s.recordObject(tx, space, hash, int64(len(data)), inline)
	})
}

func (s *Store) recordObject(tx *sql.Tx, space, hash string, size int64, inline []byte) error {
	// Sent again, it is new again: the sweep must not take an object that a
	// commit on its way is about to name.
	_, err := tx.Exec(`INSERT INTO objects VALUES(?, ?, ?, ?, ?)
		ON CONFLICT(space, hash) DO UPDATE SET created = excluded.created`,
		space, hash, size, inline, s.now().Unix())
	return err
}

func (s *Store) writeObjectFile(space, hash string, data []byte) error {
	file := s.objectFile(space, hash)
	if info, err := os.Stat(file); err == nil && info.Size() == int64(len(data)) {
		return nil
	}
	return writeWhole(file, data)
}

// hasObject says whether the object whose file is name, in the objects'
// folder, is one a space has.
func (s *Store) hasObject(name string) bool {
	space, hash := filepath.Dir(filepath.Dir(name)), filepath.Base(name)
	var one int
	return s.db.QueryRow("SELECT 1 FROM objects WHERE space = ? AND hash = ?", space, hash).Scan(&one) == nil
}

// removeObjectFile deletes the file of an object that was swept, unless it was
// sent again since. Small ones have none.
func (s *Store) removeObjectFile(space, hash string) {
	s.write.Lock()
	defer s.write.Unlock()
	if file := s.objectFile(space, hash); !s.hasObject(filepath.Join(space, hash[:2], hash)) {
		os.Remove(file)
	}
}

// writeWhole writes a file that is either there complete or not there.
func writeWhole(file string, data []byte) error {
	dir := filepath.Dir(file)
	if err := os.MkdirAll(dir, 0o700); err != nil {
		return err
	}
	temp, err := os.CreateTemp(dir, ".new-*")
	if err != nil {
		return err
	}
	defer os.Remove(temp.Name())
	if _, err := temp.Write(data); err != nil {
		temp.Close()
		return err
	}
	if err := temp.Sync(); err != nil {
		temp.Close()
		return err
	}
	if err := temp.Close(); err != nil {
		return err
	}
	return os.Rename(temp.Name(), file)
}

// object reads an object, or sql.ErrNoRows when the space has none so named.
func (s *Store) object(space, hash string) ([]byte, error) {
	var data []byte
	var size int64
	err := s.db.QueryRow("SELECT data, size FROM objects WHERE space = ? AND hash = ?", space, hash).Scan(&data, &size)
	if err != nil {
		return nil, err
	}
	if data != nil || size == 0 {
		return data, nil
	}
	data, err = os.ReadFile(s.objectFile(space, hash))
	if errors.Is(err, os.ErrNotExist) {
		return nil, sql.ErrNoRows
	}
	return data, err
}

func (s *Store) close() error { return s.db.Close() }

func randomBytes(n int) []byte {
	b := make([]byte, n)
	rand.Read(b)
	return b
}

func randomID(n int) string { return hex.EncodeToString(randomBytes(n)) }

func hashHex(parts ...[]byte) string {
	h := sha256.New()
	for _, p := range parts {
		h.Write(p)
	}
	return hex.EncodeToString(h.Sum(nil))
}

func hashOf(data []byte) []byte {
	h := sha256.Sum256(data)
	return h[:]
}
