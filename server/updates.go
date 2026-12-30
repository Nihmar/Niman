package main

import (
	"context"
	"encoding/json"
	"fmt"
	"net/http"
	"strconv"
	"strings"
	"sync"
	"time"
)

// latestRelease is where the last release of Niman, app and server, is read.
var latestRelease = "https://api.github.com/repos/Nihmar/Niman/releases/latest"

// updates is the release found to be newer than this one, if any.
type updates struct {
	mu   sync.Mutex
	name string
}

func (u *updates) found() string {
	u.mu.Lock()
	defer u.mu.Unlock()
	return u.name
}

// lookForUpdates asks for the last release, when the owner wants it to. It
// only says so on the page: nothing is downloaded.
func (a *Admin) lookForUpdates(ctx context.Context) {
	if a.server.setting("look-for-updates") != "yes" {
		return
	}
	name, err := lastRelease(ctx)
	if err != nil {
		a.server.log.Warn("no word of a newer version", "error", err)
		return
	}
	if !newerThan(name, version) {
		name = ""
	}
	a.newer.mu.Lock()
	defer a.newer.mu.Unlock()
	a.newer.name = name
}

func lastRelease(ctx context.Context) (string, error) {
	ctx, done := context.WithTimeout(ctx, 30*time.Second)
	defer done()
	r, err := http.NewRequestWithContext(ctx, "GET", latestRelease, nil)
	if err != nil {
		return "", err
	}
	res, err := http.DefaultClient.Do(r)
	if err != nil {
		return "", err
	}
	defer res.Body.Close()
	if res.StatusCode != 200 {
		return "", fmt.Errorf("answered %d", res.StatusCode)
	}
	var release struct {
		Tag string `json:"tag_name"`
	}
	err = json.NewDecoder(http.MaxBytesReader(nil, res.Body, 1<<20)).Decode(&release)
	return strings.TrimPrefix(release.Tag, "v"), err
}

// newerThan compares two versions x.y.z; one that is not of that shape, as a
// build of one's own, is never newer nor older.
func newerThan(a, b string) bool {
	x, okX := numbers(a)
	y, okY := numbers(b)
	if !okX || !okY {
		return false
	}
	for i := range x {
		if x[i] != y[i] {
			return x[i] > y[i]
		}
	}
	return false
}

func numbers(version string) (n [3]int, ok bool) {
	parts := strings.Split(version, ".")
	if len(parts) != 3 {
		return n, false
	}
	for i, part := range parts {
		v, err := strconv.Atoi(part)
		if err != nil {
			return n, false
		}
		n[i] = v
	}
	return n, true
}
