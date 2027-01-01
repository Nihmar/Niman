package main

import (
	"context"
	"database/sql"
	"errors"
	"os"
	"path/filepath"
	"strconv"
	"time"
)

// dropVersions forgets the versions of a space that match, which must not be
// current ones, and marks their commits as no longer whole.
func dropVersions(tx *sql.Tx, space, where string, args ...any) error {
	args = append([]any{space}, args...)
	for _, q := range []string{
		"UPDATE commits SET thinned = 1 WHERE space = ?1 AND seq IN (SELECT seq FROM versions WHERE space = ?1 AND ",
		"DELETE FROM refs WHERE space = ?1 AND (path, seq) IN (SELECT path, seq FROM versions WHERE space = ?1 AND ",
	} {
		if _, err := tx.Exec(q+where+")", args...); err != nil {
			return err
		}
	}
	_, err := tx.Exec("DELETE FROM versions WHERE space = ?1 AND "+where, args...)
	return err
}

// thin keeps every version for some hours, then the last of every ten minutes
// for some days, then the last of every day for as many days as asked, 0 being
// for ever. The current version, and one marked to keep, always stay.
func (s *Server) thin(ctx context.Context) error {
	days := func(name string) int64 {
		n, _ := strconv.ParseInt(s.setting(name), 10, 64)
		return n
	}
	now := s.store.now()
	// In plain milliseconds: a Duration holds no more than 292 years.
	fine := now.UnixMilli() - days("history-all-hours")*3_600_000
	medium := now.AddDate(0, 0, -int(days("history-ten-minutes-days"))).UnixMilli()
	spaces, err := rows(s.store.db, scanString, "SELECT id FROM spaces")
	if err != nil {
		return err
	}
	// One of a file's versions goes when a later one falls in the same stretch
	// of time. A deletion is none: what it deleted is what it is found by.
	const stretch = `head = 0 AND keep = 0 AND at < ?2 AND at >= ?3 AND EXISTS(
		SELECT 1 FROM versions l WHERE l.space = versions.space AND l.path = versions.path
		  AND l.seq > versions.seq AND l.del = 0 AND l.at / ?4 = versions.at / ?4)`
	for _, space := range spaces {
		err := s.store.tx(ctx, func(tx *sql.Tx) error {
			if err := dropVersions(tx, space, stretch, fine, medium, int64(600_000)); err != nil {
				return err
			}
			if err := dropVersions(tx, space, stretch, min(fine, medium), int64(0), int64(86_400_000)); err != nil {
				return err
			}
			if n := days("history-days"); n > 0 {
				return dropVersions(tx, space, "head = 0 AND keep = 0 AND at < ?2", now.AddDate(0, 0, -int(n)).UnixMilli())
			}
			return nil
		})
		if err != nil {
			return err
		}
	}
	return s.sweep(ctx)
}

// sweep deletes the objects no version names. One sent in the last day may
// belong to a commit still on its way.
func (s *Server) sweep(ctx context.Context) error {
	type object struct{ space, hash string }
	old := s.store.now().Add(-24 * time.Hour).Unix()
	var gone []object
	err := s.store.tx(ctx, func(tx *sql.Tx) error {
		var err error
		gone, err = rows(tx, func(r *sql.Rows) (object, error) {
			var o object
			return o, r.Scan(&o.space, &o.hash)
		}, `DELETE FROM objects WHERE created < ? AND NOT EXISTS(
			SELECT 1 FROM refs WHERE refs.hash = objects.hash AND refs.space = objects.space)
			RETURNING space, hash`, old)
		return err
	})
	if err != nil {
		return err
	}
	for _, o := range gone {
		s.store.removeObjectFile(o.space, o.hash)
	}
	if len(gone) > 0 {
		s.log.Info("swept", "objects", len(gone))
	}
	return nil
}

// backup copies the data to dir while the server runs: the database first, so
// that every object it names was there before the objects are copied. Objects
// already in dir are not copied again.
func (s *Store) backup(ctx context.Context, dir string) error {
	if err := os.MkdirAll(dir, 0o700); err != nil {
		return err
	}
	// Over itself, it would put the copy in place of the database in use.
	to, err := os.Stat(dir)
	if err != nil {
		return err
	}
	if own, err := os.Stat(s.dir); err != nil || os.SameFile(own, to) {
		return errors.New("the backup needs a folder of its own")
	}
	file := filepath.Join(dir, "niman.db")
	temp := file + ".new"
	os.Remove(temp)
	if _, err := s.db.ExecContext(ctx, "VACUUM INTO ?", temp); err != nil {
		return err
	}
	from := filepath.Join(s.dir, "objects")
	wanted, err := s.objectFiles(ctx, temp)
	if err != nil {
		return err
	}
	for _, name := range wanted {
		if err := ctx.Err(); err != nil {
			return err
		}
		to := filepath.Join(dir, "objects", name)
		if _, err := os.Stat(to); err == nil {
			continue
		}
		data, err := os.ReadFile(filepath.Join(from, name))
		if errors.Is(err, os.ErrNotExist) && !s.hasObject(name) {
			// Thinned, or its library deleted, since the database was copied.
			continue
		}
		if err != nil {
			return err
		}
		if err := writeWhole(to, data); err != nil {
			return err
		}
	}
	return os.Rename(temp, file)
}

func (s *Store) objectFiles(ctx context.Context, database string) ([]string, error) {
	db, err := sql.Open("sqlite", "file:"+filepath.ToSlash(database)+"?mode=ro")
	if err != nil {
		return nil, err
	}
	defer db.Close()
	return rows(db, func(r *sql.Rows) (string, error) {
		var space, hash string
		err := r.Scan(&space, &hash)
		return filepath.Join(space, hash[:2], hash), err
	}, "SELECT space, hash FROM objects WHERE data IS NULL AND size > 0 AND EXISTS(SELECT 1 FROM refs WHERE refs.hash = objects.hash AND refs.space = objects.space)")
}
