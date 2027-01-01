package main

import (
	"bytes"
	"context"
	"crypto/ed25519"
	"encoding/hex"
	"encoding/json"
	"fmt"
	"io"
	"log/slog"
	"net/http"
	"net/http/httptest"
	"os"
	"path/filepath"
	"strings"
	"testing"
	"time"

	"github.com/coder/websocket"
	"golang.org/x/crypto/chacha20poly1305"
)

// rig is a server on a folder of its own.
type rig struct {
	t      *testing.T
	server *Server
	web    *httptest.Server
	clock  time.Time
}

func newRig(t *testing.T) *rig {
	t.Helper()
	store, err := openStore(t.TempDir())
	if err != nil {
		t.Fatal(err)
	}
	r := &rig{t: t, clock: time.Date(2026, 1, 10, 12, 0, 0, 0, time.UTC)}
	store.now = func() time.Time { return r.clock }
	r.server = newServer(store, slog.New(slog.NewTextHandler(io.Discard, nil)))
	r.server.guess.max = 1000
	r.web = httptest.NewServer(r.server.handler())
	t.Cleanup(func() { r.web.Close(); store.close() })
	return r
}

type answer struct {
	Status int
	Body   map[string]any
	Raw    []byte
}

func (r *rig) call(token, method, path string, body any) answer {
	r.t.Helper()
	var in io.Reader
	switch b := body.(type) {
	case nil:
	case []byte:
		in = bytes.NewReader(b)
	default:
		data, err := json.Marshal(b)
		if err != nil {
			r.t.Fatal(err)
		}
		in = bytes.NewReader(data)
	}
	q, _ := http.NewRequest(method, r.web.URL+path, in)
	if token != "" {
		q.Header.Set("Authorization", "Bearer "+token)
	}
	res, err := http.DefaultClient.Do(q)
	if err != nil {
		r.t.Fatal(err)
	}
	defer res.Body.Close()
	a := answer{Status: res.StatusCode}
	a.Raw, _ = io.ReadAll(res.Body)
	json.Unmarshal(a.Raw, &a.Body)
	return a
}

func (r *rig) want(a answer, status int, code string) answer {
	r.t.Helper()
	got, _ := a.Body["error"].(string)
	if a.Status != status || got != code {
		r.t.Fatalf("got %d %q, want %d %q: %s", a.Status, got, status, code, a.Raw)
	}
	return a
}

func (r *rig) ok(a answer) answer { r.t.Helper(); return r.want(a, 200, "") }

// person is a client with an identity and a token.
type person struct {
	r           *rig
	key         ed25519.PrivateKey
	id, token   string
	device, box string
}

func (r *rig) person() *person {
	_, key, _ := ed25519.GenerateKey(nil)
	return &person{r: r, key: key, id: userID(key.Public().(ed25519.PublicKey))}
}

func (p *person) sign() []byte { return p.key.Public().(ed25519.PublicKey) }

func (p *person) user() any { return map[string]any{"sign": p.sign(), "box": randomBytes(32)} }

func device() any { return map[string]any{"box": randomBytes(32), "label": []byte("x")} }

func (p *person) entered(a answer) {
	p.token, _ = a.Body["token"].(string)
	p.device, _ = a.Body["device"].(string)
}

func (r *rig) owner() *person {
	r.t.Helper()
	p := r.person()
	code, _ := r.server.store.setupCode()
	p.entered(r.ok(r.call("", "POST", "/v1/setup", map[string]any{"code": strings.ToLower(code), "user": p.user(), "device": device()})))
	return p
}

func (p *person) call(method, path string, body any) answer {
	p.r.t.Helper()
	return p.r.call(p.token, method, path, body)
}

func signLines(key ed25519.PrivateKey, lines ...string) []byte {
	return ed25519.Sign(key, []byte(strings.Join(lines, "\n")))
}

func (p *person) cert(space, role string, of *person, via *Via, by string, with ed25519.PrivateKey) *Cert {
	c := &Cert{User: of.id, Sign: of.sign(), Box: randomBytes(32), Role: role, N: 1, By: by, Via: via, Name: []byte("n")}
	c.Sig = signLines(with, "niman-member-1", space, c.User, hex.EncodeToString(c.Sign), hex.EncodeToString(c.Box), c.Role, "1", hashHex(c.Name))
	return c
}

func (p *person) sealed(space string, epoch int64, to string) sealedKey {
	k := sealedKey{Epoch: epoch, User: to, Sealed: randomBytes(90)}
	k.Sig = signLines(p.key, "niman-key-1", space, fmt.Sprint(epoch), to, hashHex(k.Sealed))
	return k
}

func (p *person) makeSpace(kind string) string {
	p.r.t.Helper()
	nonce := randomBytes(16)
	id := spaceID(p.sign(), nonce)
	p.r.ok(p.call("POST", "/v1/spaces", map[string]any{"id": id, "nonce": nonce, "kind": kind,
		"cert": p.cert(id, "owner", p, nil, p.id, p.key), "key": p.sealed(id, 1, p.id)}))
	return id
}

// invite makes a link and has q use it.
func (p *person) invite(space, role string, q *person) answer {
	p.r.t.Helper()
	pub, key, _ := ed25519.GenerateKey(nil)
	via := &Via{Pub: pub, Role: role, Expires: 99}
	via.Sig = signLines(p.key, "niman-invite-1", space, hex.EncodeToString(pub), role, "99")
	code := randomBytes(32)
	p.r.ok(p.call("POST", "/v1/links", map[string]any{"code": hashOf(code), "kind": "invite", "space": space, "role": role, "payload": []byte("secret")}))
	opened := p.r.ok(p.r.call("", "POST", "/v1/links/open", map[string]any{"code": code}))
	if opened.Body["role"] != role {
		p.r.t.Fatalf("the link says %v", opened.Body)
	}
	body := map[string]any{"code": code, "cert": q.cert(space, role, q, via, p.id, key)}
	if q.token == "" {
		body["user"], body["device"] = q.user(), device()
	}
	a := p.r.call(q.token, "POST", "/v1/links/use", body)
	if q.token == "" {
		q.entered(a)
	}
	return a
}

func sealBlob(key []byte, epoch byte, purpose, context string, data []byte) []byte {
	aead, _ := chacha20poly1305.NewX(subkey(key, purpose))
	head := []byte{formatVersion, 0, 0, 0, epoch}
	nonce := randomBytes(24)
	out := append(append([]byte{}, head...), nonce...)
	return aead.Seal(out, nonce, append([]byte{0}, data...), append([]byte(purpose+"|"+context+"|"), head...))
}

var testKey = bytes.Repeat([]byte{7}, 32)

// file makes an entry for a file with one object, and the object.
func (p *person) file(space, name, text string, base int64) (Entry, map[string][]byte) {
	object := sealBlob(testKey, 1, "object", space, []byte(text))
	hash := hashHex(object)
	path := hashHex([]byte(name))[:32]
	content, _ := json.Marshal(Content{Path: name, Size: int64(len(text)), Modified: 1_700_000_000, Objects: []string{hash}})
	e := Entry{Path: path, Base: base, Blob: sealBlob(testKey, 1, "entry", space+"/"+path, content), Objects: []string{hash}}
	p.signed(space, &e)
	return e, map[string][]byte{hash: object}
}

func (p *person) gone(space, name string, base int64) Entry {
	path := hashHex([]byte(name))[:32]
	content, _ := json.Marshal(Content{Path: name})
	e := Entry{Path: path, Base: base, Del: true, Blob: sealBlob(testKey, 1, "entry", space+"/"+path, content)}
	p.signed(space, &e)
	return e
}

func (p *person) signed(space string, e *Entry) {
	e.Sig = signLines(p.key, e.lines(space)...)
}

func (p *person) commit(space string, inline map[string][]byte, entries ...Entry) answer {
	p.r.t.Helper()
	return p.call("POST", "/v1/spaces/"+space+"/commits", map[string]any{"entries": entries, "inline": inline})
}

func (p *person) write(space, name, text string, base int64) answer {
	p.r.t.Helper()
	e, inline := p.file(space, name, text, base)
	return p.commit(space, inline, e)
}

func seqOf(a answer) int64 { n, _ := a.Body["seq"].(float64); return int64(n) }

func list(a answer, name string) []any { l, _ := a.Body[name].([]any); return l }

func TestSetupOnce(t *testing.T) {
	r := newRig(t)
	p := r.person()
	r.want(r.call("", "POST", "/v1/setup", map[string]any{"code": "AAAA-BBBB-CCCC", "user": p.user(), "device": device()}), 403, "wrong-code")
	r.owner()
	r.want(r.call("", "POST", "/v1/setup", map[string]any{"code": "AAAA-BBBB-CCCC", "user": p.user(), "device": device()}), 409, "already-set-up")
	r.want(r.call("", "GET", "/v1/me", nil), 401, "unauthorized")
	r.want(r.call("nonsense", "GET", "/v1/me", nil), 401, "unauthorized")
}

func TestCommitsAreInOrderAndRefuseAnOldBase(t *testing.T) {
	r := newRig(t)
	p := r.owner()
	s := p.makeSpace("library")
	first := r.ok(p.write(s, "a.md", "one", 0))
	r.want(p.write(s, "a.md", "blind", 0), 409, "stale")
	stale := r.want(p.write(s, "a.md", "old", 7), 409, "stale")
	if m := list(stale, "moved")[0].(map[string]any); m["seq"] != float64(seqOf(first)) {
		t.Fatalf("moved: %v", m)
	}
	second := r.ok(p.write(s, "a.md", "two", seqOf(first)))

	// All or none: the good one of the two is not there after.
	good, inline := p.file(s, "b.md", "b", 0)
	bad, more := p.file(s, "a.md", "x", 1)
	for k, v := range more {
		inline[k] = v
	}
	r.want(p.commit(s, inline, good, bad), 409, "stale")
	heads := r.ok(p.call("GET", "/v1/spaces/"+s+"/heads", nil))
	if len(list(heads, "entries")) != 1 {
		t.Fatalf("heads: %s", heads.Raw)
	}

	// The chain can be worked out again from what the feed says.
	feed := r.ok(p.call("GET", "/v1/spaces/"+s+"/changes?after=0", nil))
	hash := s
	for _, one := range list(feed, "commits") {
		data, _ := json.Marshal(one)
		var c struct {
			Seq                        int64
			Hash, Digest, User, Device string
			At                         int64
			Entries                    []Entry
		}
		json.Unmarshal(data, &c)
		if commitDigest(s, c.Entries) != c.Digest {
			t.Fatal("the digest does not match")
		}
		hash = chain(hash, c.Seq, c.Digest, c.User, c.Device, c.At)
		if hash != c.Hash {
			t.Fatal("the chain does not match")
		}
	}
	if hash != second.Body["hash"] || hash != feed.Body["hash"] {
		t.Fatal("the last hash is another")
	}
	path := fmt.Sprintf("/v1/spaces/%s/changes?after=%d&hash=", s, seqOf(second))
	r.ok(p.call("GET", path+hash, nil))
	r.want(p.call("GET", path+strings.Repeat("0", 64), nil), 410, "reset")
	r.want(p.call("GET", "/v1/spaces/"+s+"/changes?after=99", nil), 410, "reset")

	// Deleted, and made again without naming the deletion.
	r.ok(p.commit(s, nil, p.gone(s, "a.md", seqOf(second))))
	if d := list(r.ok(p.call("GET", "/v1/spaces/"+s+"/deleted", nil)), "files"); len(d) != 1 {
		t.Fatalf("deleted: %v", d)
	}
	r.ok(p.write(s, "a.md", "again", 0))
	if v := list(r.ok(p.call("GET", "/v1/spaces/"+s+"/files/"+hashHex([]byte("a.md"))[:32]+"/versions", nil)), "versions"); len(v) != 4 {
		t.Fatalf("versions: %d", len(v))
	}
}

func TestObjects(t *testing.T) {
	r := newRig(t)
	p := r.owner()
	s := p.makeSpace("library")
	e, inline := p.file(s, "big.pdf", strings.Repeat("x", 100_000), 0)
	r.want(p.commit(s, nil, e), 422, "missing")
	hash := e.Objects[0]
	at := "/v1/spaces/" + s + "/objects/"
	if m := list(r.ok(p.call("POST", at+"missing", map[string]any{"objects": []string{hash}})), "objects"); len(m) != 1 {
		t.Fatalf("missing: %v", m)
	}
	r.want(p.call("PUT", at+strings.Repeat("0", 64), inline[hash]), 400, "wrong-hash")
	r.ok(p.call("PUT", at+hash, inline[hash]))
	if m := list(r.ok(p.call("POST", at+"missing", map[string]any{"objects": []string{hash}})), "objects"); len(m) != 0 {
		t.Fatalf("missing: %v", m)
	}
	r.ok(p.commit(s, nil, e))
	if got := r.ok(p.call("GET", at+hash, nil)); !bytes.Equal(got.Raw, inline[hash]) {
		t.Fatal("another object came back")
	}
	r.want(p.call("PUT", at+hash, make([]byte, maxObject+1)), 413, "too-large")
	// Of another library, it is not there.
	other := p.makeSpace("library")
	r.want(p.call("GET", "/v1/spaces/"+other+"/objects/"+hash, nil), 404, "not-found")
}

func TestPeople(t *testing.T) {
	r := newRig(t)
	p, reader, editor, stranger := r.owner(), r.person(), r.person(), r.person()
	s, private := p.makeSpace("library"), p.makeSpace("library")
	r.ok(p.write(s, "a.md", "one", 0))
	r.ok(p.invite(s, "reader", reader))
	r.ok(p.invite(s, "editor", editor))

	r.want(reader.write(s, "b.md", "no", 0), 403, "read-only")
	r.ok(editor.write(s, "b.md", "yes", 0))
	r.want(reader.call("GET", "/v1/spaces/"+private, nil), 404, "not-found")
	r.want(editor.call("POST", "/v1/links", map[string]any{"code": hashOf(nil), "kind": "invite", "space": s, "role": "owner"}), 403, "forbidden")
	nonce := randomBytes(16)
	id := spaceID(editor.sign(), nonce)
	r.want(editor.call("POST", "/v1/spaces", map[string]any{"id": id, "nonce": nonce, "kind": "library",
		"cert": editor.cert(id, "owner", editor, nil, editor.id, editor.key), "key": editor.sealed(id, 1, editor.id)}), 403, "creating-refused")

	// Signed by someone else, it is refused even from one who may write.
	e, inline := reader.file(s, "c.md", "forged", 0)
	r.want(editor.commit(s, inline, e), 403, "bad-signature")

	// A file of one's own: the reader may keep it, and only they see it.
	own, inline := reader.file(s, "reading.json", "{}", 0)
	own.Owner = reader.id
	reader.signed(s, &own)
	r.ok(reader.commit(s, inline, own))
	if n := len(list(reader.call("GET", "/v1/spaces/"+s+"/heads", nil), "entries")); n != 3 {
		t.Fatalf("the reader sees %d", n)
	}
	if n := len(list(p.call("GET", "/v1/spaces/"+s+"/heads", nil), "entries")); n != 2 {
		t.Fatalf("the owner sees %d", n)
	}
	own.Owner = editor.id
	reader.signed(s, &own)
	r.want(reader.commit(s, inline, own), 400, "bad-request")

	// A certificate that says more than the invitation.
	pub, key, _ := ed25519.GenerateKey(nil)
	via := &Via{Pub: pub, Role: "reader", Expires: 99}
	via.Sig = signLines(p.key, "niman-invite-1", s, hex.EncodeToString(pub), "reader", "99")
	code := randomBytes(32)
	r.ok(p.call("POST", "/v1/links", map[string]any{"code": hashOf(code), "kind": "invite", "space": s, "role": "reader", "payload": []byte("x")}))
	use := func(role string) answer {
		return r.call("", "POST", "/v1/links/use", map[string]any{"code": code, "user": stranger.user(), "device": device(),
			"cert": stranger.cert(s, role, stranger, via, p.id, key)})
	}
	r.want(use("owner"), 400, "bad-request")
	r.ok(use("reader"))
	r.want(use("reader"), 404, "link-gone")

	// The owner must stay, and names a new role.
	r.want(p.call("PUT", "/v1/spaces/"+s+"/members/"+p.id, map[string]any{"cert": p.cert(s, "reader", p, nil, p.id, p.key)}), 409, "last-owner")
	r.ok(p.call("PUT", "/v1/spaces/"+s+"/members/"+reader.id, map[string]any{"cert": p.cert(s, "editor", reader, nil, p.id, p.key)}))
	r.ok(reader.write(s, "d.md", "now yes", 0))
	r.want(p.call("DELETE", "/v1/spaces/"+s+"/members/"+p.id, nil), 409, "last-owner")

	// Brought in with a key, with no link: a folder of a library they are in.
	folder := p.makeSpace("folder")
	given := p.sealed(folder, 1, reader.id)
	r.want(p.call("PUT", "/v1/spaces/"+folder+"/members/"+reader.id, map[string]any{"cert": p.cert(folder, "reader", reader, nil, p.id, p.key)}), 404, "not-found")
	r.ok(p.call("PUT", "/v1/spaces/"+folder+"/members/"+reader.id, map[string]any{"cert": p.cert(folder, "reader", reader, nil, p.id, p.key), "key": given}))
	r.ok(reader.call("GET", "/v1/spaces/"+folder, nil))

	// Removed: the new key goes to those who stay, all of them.
	rekey := func(keys ...sealedKey) answer {
		return p.call("POST", "/v1/spaces/"+s+"/rekey", map[string]any{"epoch": 2, "previous": []byte("wrapped"), "keys": keys, "remove": []string{editor.id}})
	}
	r.want(rekey(p.sealed(s, 2, p.id)), 409, "members-changed")
	r.ok(rekey(p.sealed(s, 2, p.id), p.sealed(s, 2, reader.id), p.sealed(s, 2, stranger.id)))
	r.want(editor.write(s, "e.md", "out", 0), 404, "not-found")
	r.want(p.write(s, "e.md", "with the old key", 0), 409, "epoch")
	r.ok(reader.call("DELETE", "/v1/spaces/"+s+"/members/"+reader.id, nil))
	r.want(reader.call("GET", "/v1/spaces/"+s, nil), 404, "not-found")
	r.want(p.call("PUT", "/v1/spaces/"+s+"/members/"+editor.id, map[string]any{"cert": p.cert(s, "editor", editor, nil, p.id, p.key)}), 404, "not-found")
	r.want(editor.call("GET", "/v1/spaces/"+s, nil), 404, "not-found")
	r.ok(p.call("DELETE", "/v1/spaces/"+s, nil))
	r.want(p.call("GET", "/v1/spaces/"+s, nil), 404, "not-found")
}

func TestALinkOfOneWhoIsNoOwner(t *testing.T) {
	r := newRig(t)
	p, other, guest := r.owner(), r.person(), r.person()
	s := p.makeSpace("library")
	r.ok(p.invite(s, "owner", other))
	pub, key, _ := ed25519.GenerateKey(nil)
	via := &Via{Pub: pub, Role: "reader", Expires: 99}
	via.Sig = signLines(other.key, "niman-invite-1", s, hex.EncodeToString(pub), "reader", "99")
	code := randomBytes(32)
	r.ok(other.call("POST", "/v1/links", map[string]any{"code": hashOf(code), "kind": "invite", "space": s, "role": "reader", "payload": []byte("x")}))
	use := func(own sealedKey) answer {
		return r.call("", "POST", "/v1/links/use", map[string]any{"code": code, "user": guest.user(), "device": device(),
			"cert": guest.cert(s, "reader", guest, via, other.id, key), "key": own})
	}
	role := func(role string) {
		r.ok(p.call("PUT", "/v1/spaces/"+s+"/members/"+other.id, map[string]any{"cert": p.cert(s, role, other, nil, p.id, p.key)}))
	}
	role("editor")
	// That they were one is still said: others are in by their word.
	for _, m := range list(r.ok(p.call("GET", "/v1/spaces/"+s, nil)), "members") {
		m := m.(map[string]any)
		past := m["past"].([]any)
		if m["user"] == other.id && (len(past) != 1 || past[0].(map[string]any)["role"] != "owner") {
			t.Fatalf("the past of an owner: %v", past)
		}
	}
	r.want(use(guest.sealed(s, 1, guest.id)), 404, "link-gone")
	role("owner")
	// With a key that is not theirs nobody is let in, and the link stays good.
	r.want(use(p.sealed(s, 1, guest.id)), 400, "bad-request")
	guest.entered(r.ok(use(guest.sealed(s, 1, guest.id))))
	if r.ok(guest.call("GET", "/v1/spaces/"+s, nil)).Body["key"] == nil {
		t.Fatal("the key is not there")
	}
}

func TestAFullLibraryStillDeletes(t *testing.T) {
	r := newRig(t)
	p := r.owner()
	s := p.makeSpace("library")
	e, inline := p.file(s, "a.md", strings.Repeat("x", 60_000), 0)
	r.ok(p.commit(s, inline, e))
	big, more := p.file(s, "b.md", strings.Repeat("y", 1<<20), 0)
	r.ok(p.call("PUT", "/v1/spaces/"+s+"/objects/"+big.Objects[0], more[big.Objects[0]]))
	r.ok(p.commit(s, nil, big))
	r.server.store.setMeta("set.quota", "1")
	r.want(p.write(s, "c.md", "no room", 0), 507, "full")
	r.ok(p.commit(s, nil, p.gone(s, "b.md", 2)))
}

func TestDevicesRecoveryAndANewIdentity(t *testing.T) {
	r := newRig(t)
	p := r.owner()
	s := p.makeSpace("library")
	code := randomBytes(32)
	r.ok(p.call("POST", "/v1/links", map[string]any{"code": hashOf(code), "kind": "device", "payload": []byte("identity")}))
	second := *p
	second.entered(r.ok(r.call("", "POST", "/v1/links/use", map[string]any{"code": code, "device": device()})))
	r.ok(second.write(s, "a.md", "from the second", 0))

	recover := func(key ed25519.PrivateKey, box []byte, nonce string) answer {
		return r.call("", "POST", "/v1/recover", map[string]any{"sign": key.Public(), "nonce": nonce,
			"sig":    signLines(key, "niman-recover-1", r.server.store.meta("server", ""), nonce, hashHex(box)),
			"device": map[string]any{"box": box}})
	}
	challenge := func() string { return r.call("", "GET", "/v1/challenge", nil).Body["nonce"].(string) }
	box, nonce := randomBytes(32), challenge()
	third := *p
	third.entered(r.ok(recover(p.key, box, nonce)))
	r.want(recover(p.key, box, nonce), 403, "expired")
	_, wrong, _ := ed25519.GenerateKey(nil)
	r.want(recover(wrong, box, challenge()), 404, "unknown-identity")

	// The second is lost: out at once, and the identity it held is no good.
	_, fresh, _ := ed25519.GenerateKey(nil)
	newSign, newBox := []byte(fresh.Public().(ed25519.PublicKey)), randomBytes(32)
	change := map[string]any{"old": p.sign(), "new": newSign, "box": newBox, "past": []byte("old seeds"),
		"sig": signLines(p.key, "niman-succession-1", p.id, hex.EncodeToString(newSign), hex.EncodeToString(newBox)), "remove": second.device}
	r.want(p.call("POST", "/v1/me/identity", change), 409, "devices-changed")
	r.ok(second.call("GET", "/v1/me", nil))
	change["seeds"] = map[string][]byte{third.device: []byte("the new one"), p.device: []byte("the new one")}
	r.ok(p.call("POST", "/v1/me/identity", change))
	r.want(second.call("GET", "/v1/me", nil), 401, "unauthorized")
	if me := r.ok(p.call("GET", "/v1/me", nil)); me.Body["seed"] == nil {
		t.Fatal("an answer that is lost would lose the identity")
	}
	if me := r.ok(third.call("GET", "/v1/me", nil)); me.Body["seed"] == nil {
		t.Fatal("the other device was not told")
	}
	r.want(recover(p.key, box, challenge()), 404, "unknown-identity")
	r.want(p.write(s, "b.md", "signed with the old key", 0), 403, "bad-signature")
	p.key = fresh
	r.ok(p.write(s, "b.md", "signed with the new", 0))
}

func TestThinningKeepsWhatItSays(t *testing.T) {
	r := newRig(t)
	p := r.owner()
	s := p.makeSpace("library")
	start := r.clock
	base := int64(0)
	// A version a minute for an hour, then one an hour for three days.
	for i := range 132 {
		if i < 60 {
			r.clock = start.Add(time.Duration(i) * time.Minute)
		} else {
			r.clock = start.Add(time.Duration(i-59) * time.Hour)
		}
		base = seqOf(r.ok(p.write(s, "a.md", fmt.Sprint(i), base)))
	}
	file := "/v1/spaces/" + s + "/files/" + hashHex([]byte("a.md"))[:32]
	versions := func() int { return len(list(r.ok(p.call("GET", file+"/versions", nil)), "versions")) }
	r.ok(p.call("POST", file+"/keep", map[string]any{"seq": 3, "keep": true}))
	thin := func() {
		if err := r.server.thin(context.Background()); err != nil {
			t.Fatal(err)
		}
	}
	thin()
	// Six stretches of ten minutes in the first hour, the kept one, 72 hours.
	if n := versions(); n != 79 {
		t.Fatalf("%d versions after days", n)
	}
	r.clock = start.AddDate(0, 0, 60)
	thin()
	// The last of each of the four days, and the kept one.
	if n := versions(); n != 5 {
		t.Fatalf("%d versions after months", n)
	}
	var objects int
	r.server.store.db.QueryRow("SELECT count(*) FROM objects").Scan(&objects)
	if objects != 5 {
		t.Fatalf("%d objects left", objects)
	}
	// A device that was away since the start still gets to the present.
	feed := r.ok(p.call("GET", "/v1/spaces/"+s+"/changes?after=1", nil))
	last := list(feed, "commits")[len(list(feed, "commits"))-1].(map[string]any)
	if last["seq"] != float64(base) || len(last["entries"].([]any)) != 1 {
		t.Fatalf("the feed ends at %v", last["seq"])
	}
	r.want(p.call("DELETE", file, nil), 409, "not-deleted")
	r.ok(p.commit(s, nil, p.gone(s, "a.md", base)))
	// Deleted right after it was written: what it said can still be had back.
	quick := seqOf(r.ok(p.write(s, "quick.md", "the last words", 0)))
	r.clock = r.clock.Add(time.Minute)
	r.ok(p.commit(s, nil, p.gone(s, "quick.md", quick)))
	r.clock = r.clock.AddDate(0, 0, 40)
	r.server.store.setMeta("set.history-all-hours", fmt.Sprint(1<<30))
	before := versions()
	thin()
	if versions() != before {
		t.Fatal("thinned what was to be kept")
	}
	r.server.store.setMeta("set.history-all-hours", "24")
	thin()
	if d := list(r.ok(p.call("GET", "/v1/spaces/"+s+"/deleted", nil)), "files"); len(d) != 2 {
		t.Fatalf("deleted: %v", d)
	}
	r.ok(p.call("DELETE", file, nil))
	if n := versions(); n != 1 {
		t.Fatalf("%d versions after erasing", n)
	}
}

func TestBackupIsAServerOfItsOwn(t *testing.T) {
	r := newRig(t)
	p := r.owner()
	s := p.makeSpace("library")
	e, inline := p.file(s, "big.pdf", strings.Repeat("x", 100_000), 0)
	r.ok(p.call("PUT", "/v1/spaces/"+s+"/objects/"+e.Objects[0], inline[e.Objects[0]]))
	r.ok(p.commit(s, nil, e))
	if r.server.store.backup(context.Background(), r.server.store.dir) == nil {
		t.Fatal("copied over itself")
	}
	dir := t.TempDir()
	for range 2 {
		if err := r.server.store.backup(context.Background(), dir); err != nil {
			t.Fatal(err)
		}
	}
	r.ok(p.write(s, "later.md", "after the copy", 0))
	store, err := openStore(dir)
	if err != nil {
		t.Fatal(err)
	}
	defer store.close()
	restored := httptest.NewServer(newServer(store, r.server.log).handler())
	defer restored.Close()
	r.web.URL, restored.URL = restored.URL, r.web.URL
	if got := r.ok(p.call("GET", "/v1/spaces/"+s+"/objects/"+e.Objects[0], nil)); !bytes.Equal(got.Raw, inline[e.Objects[0]]) {
		t.Fatal("the object is another")
	}
	// The device has seen more than the copy knows.
	r.want(p.call("GET", "/v1/spaces/"+s+"/changes?after=2", nil), 410, "reset")
	r.web.URL, restored.URL = restored.URL, r.web.URL
}

func TestPlainFolder(t *testing.T) {
	r := newRig(t)
	p := r.owner()
	s := p.makeSpace("library")
	a := r.ok(p.write(s, "Notes/a.md", "plain text", 0))
	r.ok(p.write(s, "../outside.md", "no", 0))
	r.ok(p.write(s, "b.md", "b", 0))
	keys := map[string]any{"name": "My: notes", "keys": map[string][]byte{"1": testKey}}
	r.ok(p.call("PUT", "/v1/spaces/"+s+"/plain", keys))
	r.server.plain.catchUp(context.Background())
	dir := filepath.Join(r.server.store.dir, "plain", "My- notes")
	if data, err := os.ReadFile(filepath.Join(dir, "Notes", "a.md")); string(data) != "plain text" {
		t.Fatal(string(data), err)
	}
	if _, err := os.Stat(filepath.Join(dir, "..", "outside.md")); err == nil {
		t.Fatal("written outside the folder")
	}
	// Renamed: the old name and the folder it leaves empty go.
	e, inline := p.file(s, "c.md", "plain text", 0)
	r.ok(p.commit(s, inline, e, p.gone(s, "Notes/a.md", seqOf(a))))
	r.server.plain.catchUp(context.Background())
	found, _ := filepath.Glob(filepath.Join(dir, "*"))
	if len(found) != 2 {
		t.Fatalf("in the folder: %v", found)
	}
	r.ok(p.call("PUT", "/v1/spaces/"+s+"/plain", map[string]any{}))
	if _, err := os.Stat(dir); err == nil {
		t.Fatal("the folder is still there")
	}
}

type socket struct {
	t *testing.T
	c *websocket.Conn
}

func (p *person) live() *socket {
	p.r.t.Helper()
	c, _, err := websocket.Dial(context.Background(), p.r.web.URL+"/v1/live", &websocket.DialOptions{
		HTTPHeader: http.Header{"Authorization": {"Bearer " + p.token}}})
	if err != nil {
		p.r.t.Fatal(err)
	}
	c.SetReadLimit(maxMessage)
	p.r.t.Cleanup(func() { c.CloseNow() })
	return &socket{p.r.t, c}
}

func (s *socket) say(m message) {
	data, _ := json.Marshal(m)
	if err := s.c.Write(context.Background(), websocket.MessageText, data); err != nil {
		s.t.Fatal(err)
	}
}

// hear waits for a message of a kind, past the others.
func (s *socket) hear(kind string) message {
	s.t.Helper()
	ctx, done := context.WithTimeout(context.Background(), 20*time.Second)
	defer done()
	for {
		_, data, err := s.c.Read(ctx)
		if err != nil {
			s.t.Fatalf("no %q came: %v", kind, err)
		}
		var m message
		json.Unmarshal(data, &m)
		if m.T == kind {
			return m
		}
	}
}

func TestLive(t *testing.T) {
	r := newRig(t)
	p, reader := r.owner(), r.person()
	s := p.makeSpace("library")
	r.ok(p.invite(s, "reader", reader))
	doc := strings.Repeat("ab", 16)
	say := func(t string) message { return message{T: t, Space: s, Doc: doc} }

	a, b, c := p.live(), p.live(), reader.live()
	if h := a.hear("hello"); h.Heads[s] != 0 || len(h.Heads) != 1 {
		t.Fatalf("hello: %v", h)
	}
	r.ok(p.write(s, "a.md", "one", 0))
	if m := c.hear("commit"); m.Seq != 1 || m.By != p.device {
		t.Fatalf("commit: %v", m)
	}

	c.say(say("open"))
	c.hear("alone")
	a.say(say("open"))
	if m := a.hear("opened"); m.Snap != nil || len(m.Peers) != 0 {
		t.Fatalf("opened: %v", m)
	}
	c.hear("reset")
	b.say(say("open"))
	b.hear("opened")
	a.hear("joined")
	first := say("snap")
	first.Data = []byte("text")
	a.say(first)
	if m := b.hear("opened"); string(m.Snap.Data) != "text" || m.Rev != 0 {
		t.Fatalf("opened: %v", m)
	}

	// Both write from the same text: each hears both, in one order.
	op := say("op")
	op.ID, op.Data = 5, []byte("from a")
	a.say(op)
	op.ID, op.Data = 6, []byte("from b")
	b.say(op)
	for _, one := range []*socket{a, b} {
		if x, y := one.hear("op"), one.hear("op"); x.Rev != 1 || y.Rev != 2 || x.Base != 0 || y.Base != 0 {
			t.Fatalf("ops: %v %v", x, y)
		}
	}
	// A reader reads and does not write.
	c.say(say("open"))
	if m := c.hear("opened"); len(m.Ops) != 2 || m.Room == "" {
		t.Fatalf("opened: %v", m)
	}
	op.Base = 2
	c.say(op)
	c.hear("refused")

	// The network drops: back in, only what was missed comes.
	room := func() string {
		r.server.hub.mu.Lock()
		defer r.server.hub.mu.Unlock()
		return r.server.hub.rooms[s+"/"+doc].id
	}()
	b.c.CloseNow()
	a.hear("left")
	a.say(op) // The one of b again: not taken twice.
	op.ID = 7
	a.say(op)
	a.hear("op")
	again := p.live()
	back := say("open")
	back.Room, back.Rev = room, 2
	again.say(back)
	if m := again.hear("opened"); m.Snap != nil || len(m.Ops) != 1 || m.Rev != 3 {
		t.Fatalf("back: %v", m)
	}
	// One based on something this room never had ends it.
	op.Base = 50
	a.say(op)
	again.hear("reset")
}

func TestPage(t *testing.T) {
	r := newRig(t)
	p := r.owner()
	r.ok(p.write(p.makeSpace("library"), "a.md", "one", 0))
	r.want(r.call("", "GET", "/admin/state", nil), 401, "unauthorized")
	r.want(r.call("", "POST", "/admin/login", map[string]any{"code": "AAAA-BBBB-CCCC"}), 403, "wrong-code")
	code := r.ok(p.call("POST", "/v1/admin/code", nil)).Body["code"]
	body, _ := json.Marshal(map[string]any{"code": code})
	res, err := http.Post(r.web.URL+"/admin/login", "application/json", bytes.NewReader(body))
	if err != nil || res.StatusCode != 200 {
		t.Fatal(res.StatusCode, err)
	}
	send := func(method, path string, header bool, body any) int {
		data, _ := json.Marshal(body)
		q, _ := http.NewRequest(method, r.web.URL+path, bytes.NewReader(data))
		q.AddCookie(res.Cookies()[0])
		if header {
			q.Header.Set("X-Niman", "1")
		}
		a, err := http.DefaultClient.Do(q)
		if err != nil {
			t.Fatal(err)
		}
		a.Body.Close()
		return a.StatusCode
	}
	if s := send("GET", "/admin/state", false, nil); s != 200 {
		t.Fatal(s)
	}
	if s := send("POST", "/admin/settings", true, map[string]string{"domain": "not a name"}); s != 400 {
		t.Fatal(s)
	}
	said, _ := r.server.admin.state(nil, nil)
	if space := said.(map[string]any)["spaces"].([]map[string]any)[0]; space["grown"] != space["size"] || space["size"] == int64(0) {
		t.Fatal(space)
	}
	if s := send("POST", "/admin/settings", false, map[string]string{"quota": "1"}); s != 401 {
		t.Fatal("another site could change the settings:", s)
	}
	if s := send("POST", "/admin/settings", true, map[string]string{"quota": "-1"}); s != 400 {
		t.Fatal(s)
	}
	if s := send("POST", "/admin/settings", true, map[string]string{"creates": "anyone", "quota": "1"}); s != 200 {
		t.Fatal(s)
	}
	if r.server.setting("creates") != "anyone" {
		t.Fatal("not saved")
	}
	if s := send("POST", "/admin/devices/"+p.device, true, map[string]bool{"blocked": true}); s != 200 {
		t.Fatal(s)
	}
	r.want(p.call("GET", "/v1/me", nil), 401, "unauthorized")
	// From outside, through a proxy, the page is not there.
	q, _ := http.NewRequest("GET", r.web.URL+"/", nil)
	q.Header.Set("X-Forwarded-For", "203.0.113.9")
	a, _ := http.DefaultClient.Do(q)
	if a.Body.Close(); a.StatusCode != 404 {
		t.Fatal("the page answers from outside:", a.StatusCode)
	}
}

// The examples both sides read. They are written by the app's test
// (test/unit/sync_server_format_test.dart); a change that breaks this one
// breaks every library already encrypted.
func TestJoinPage(t *testing.T) {
	r := newRig(t)
	res, err := http.Get(r.web.URL + "/join")
	if err != nil {
		t.Fatal(err)
	}
	defer res.Body.Close()
	if res.StatusCode != 200 || res.Header.Get("Referrer-Policy") != "no-referrer" {
		t.Fatal(res.Status, res.Header)
	}
}

func TestFormat(t *testing.T) {
	data, err := os.ReadFile("testdata/format.json")
	var f struct {
		Key, Object, Blob     []byte
		Text, Space, PathID   string
		Content               Content
		Entry                 Entry
		Digest, Chain, Device string
		At                    int64
		Cert, Invited         Cert
		Owner                 []byte
		Nonce                 []byte
		User                  string
		SealedKey             sealedKey
		Succession            Succession
	}
	if err := json.Unmarshal(data, &f); err != nil {
		t.Fatal(err)
	}
	if text, err := openBlob(f.Key, f.Object, "object", f.Space); string(text) != f.Text {
		t.Error("object:", err)
	}
	if _, err := openBlob(f.Key, f.Object, "entry", f.Space); err == nil {
		t.Error("an object opens as an entry")
	}
	c, err := openEntry(f.Key, f.Space, f.Entry.Path, f.Entry.Blob)
	if err != nil || c.Path != f.Content.Path || c.Objects[0] != f.Content.Objects[0] || c.Modified != f.Content.Modified {
		t.Error("entry:", err, c)
	}
	if userID(f.Owner) != f.User || spaceID(f.Owner, f.Nonce) != f.Space {
		t.Error("names")
	}
	if !verify(f.Owner, f.Entry.Sig, f.Entry.lines(f.Space)...) {
		t.Error("the entry's signature")
	}
	if commitDigest(f.Space, []Entry{f.Entry}) != f.Digest || chain(f.Space, 1, f.Digest, f.User, f.Device, f.At) != f.Chain {
		t.Error("the chain")
	}
	if !f.Cert.check(f.Space, f.Owner) || !f.Invited.check(f.Space, f.Owner) {
		t.Error("the certificates")
	}
	if !keySigned(f.Space, f.SealedKey.Epoch, f.SealedKey.User, f.SealedKey.Sealed, f.SealedKey.Sig, f.Owner) {
		t.Error("the key's signature")
	}
	if !f.Succession.valid(f.User) {
		t.Error("the succession")
	}
}

func TestNewerVersion(t *testing.T) {
	said := "v0.7.10"
	web := httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		fmt.Fprintf(w, `{"tag_name": %q}`, said)
	}))
	defer web.Close()
	url, own := latestRelease, version
	latestRelease, version = web.URL, "0.7.9"
	defer func() { latestRelease, version = url, own }()
	r := newRig(t)
	look := func(want string) {
		t.Helper()
		r.server.admin.lookForUpdates(context.Background())
		if got := r.server.admin.newer.found(); got != want {
			t.Fatalf("found %q, not %q", got, want)
		}
	}
	look("") // not asked for: nobody is called
	if err := r.server.store.setMeta("set.look-for-updates", "yes"); err != nil {
		t.Fatal(err)
	}
	look("0.7.10")
	said = "v0.7.9"
	look("")
	said = "ocr-engine-3"
	look("")
}

func TestDomainNames(t *testing.T) {
	for name, good := range map[string]bool{"notes.example.org": true, "a-b.example.co": true, "localhost": false,
		"192.168.1.10": false, "https://example.org": false, "example.org/x": false, "-a.example.org": false, "": false} {
		if isDomain(name) != good {
			t.Errorf("%q: %v", name, !good)
		}
	}
}

// The check of a container, on http and where only https is spoken.
func TestHealth(t *testing.T) {
	r := newRig(t)
	secure := httptest.NewTLSServer(r.server.handler())
	defer secure.Close()
	for _, web := range []*httptest.Server{r.web, secure} {
		if err := health(web.Listener.Addr().String()); err != nil {
			t.Error(err)
		}
	}
	gone := r.web.Listener.Addr().String()
	r.web.Close()
	if health(gone) == nil {
		t.Error("a server that is not there is well")
	}
}

func TestTooMany(t *testing.T) {
	r := newRig(t)
	p := r.owner()
	for range maxPeers + 3 {
		p.live().hear("hello")
	}
	for wait := 0; ; wait++ {
		r.server.hub.mu.Lock()
		n := len(r.server.hub.peers)
		r.server.hub.mu.Unlock()
		if n == maxPeers {
			break
		}
		if wait == 1000 {
			t.Fatalf("%d connections of one device", n)
		}
		time.Sleep(10 * time.Millisecond)
	}
	r.server.busy.max = 1
	r.server.busy.tries = map[string]int{}
	r.ok(p.call("GET", "/v1/me", nil))
	r.want(p.call("GET", "/v1/me", nil), 429, "slow-down")
	r.server.strangers.max = 1
	r.server.strangers.tries = map[string]int{}
	r.want(r.call("nobody", "GET", "/v1/me", nil), 401, "unauthorized")
	r.want(r.call("nobody", "GET", "/v1/me", nil), 429, "slow-down")
	r.want(r.call("", "GET", "/v1/info", nil), 429, "slow-down")
}
