package main

import (
	"bytes"
	"compress/zlib"
	"crypto/ed25519"
	"crypto/hkdf"
	"crypto/sha256"
	"encoding/binary"
	"encoding/hex"
	"encoding/json"
	"errors"
	"fmt"
	"io"
	"strings"

	"golang.org/x/crypto/chacha20poly1305"
)

// The encrypted format, whose other half is lib/src/sync/server/server_format.dart
// in the app; testdata/format.json holds examples both sides read. What is here
// is what the server can do: check signatures, which need no secret, and open
// a library whose owner gave it the key for a plain folder.

const formatVersion = 1

var errSealed = errors.New("cannot be opened")

// blobEpoch reads which key generation a blob was made with, from its header:
// version, generation, nonce, then what is encrypted.
func blobEpoch(blob []byte) (int64, bool) {
	if len(blob) < 1+4+24+16 || blob[0] != formatVersion {
		return 0, false
	}
	return int64(binary.BigEndian.Uint32(blob[1:5])), true
}

func subkey(key []byte, purpose string) []byte {
	out, err := hkdf.Key(sha256.New, key, nil, "niman "+purpose, 32)
	if err != nil {
		panic(err)
	}
	return out
}

// openBlob decrypts a blob made with the key for purpose in context.
func openBlob(key, blob []byte, purpose, context string) ([]byte, error) {
	if _, ok := blobEpoch(blob); !ok {
		return nil, errSealed
	}
	aead, err := chacha20poly1305.NewX(subkey(key, purpose))
	if err != nil {
		return nil, err
	}
	packed, err := aead.Open(nil, blob[5:29], blob[29:], append([]byte(purpose+"|"+context+"|"), blob[:5]...))
	if err != nil {
		return nil, errSealed
	}
	return unpack(packed)
}

func unpack(packed []byte) ([]byte, error) {
	if len(packed) == 0 {
		return nil, errSealed
	}
	if packed[0] == 0 {
		return packed[1:], nil
	}
	r, err := zlib.NewReader(bytes.NewReader(packed[1:]))
	if err != nil {
		return nil, err
	}
	// A piece is 4 MiB at most: more is a bomb.
	data, err := io.ReadAll(io.LimitReader(r, maxObject+1))
	if err == nil && len(data) > maxObject {
		err = errSealed
	}
	return data, err
}

func verify(key, sig []byte, lines ...string) bool {
	return len(key) == ed25519.PublicKeySize && len(sig) == ed25519.SignatureSize &&
		ed25519.Verify(key, []byte(strings.Join(lines, "\n")), sig)
}

func userID(sign []byte) string { return hashHex([]byte("niman-user-1"), sign)[:32] }

func spaceID(sign, nonce []byte) string { return hashHex([]byte("niman-space-1"), sign, nonce)[:32] }

// Cert says who a member is and what they may do, signed by an owner, or by
// the key of an invitation an owner signed.
type Cert struct {
	User string `json:"user"`
	Sign []byte `json:"sign"`
	Box  []byte `json:"box"`
	Role string `json:"role"`
	N    int64  `json:"n"`
	By   string `json:"by"`
	Via  *Via   `json:"via,omitempty"`
	// Name is encrypted with the space's key: the server never reads it.
	Name []byte `json:"name"`
	Sig  []byte `json:"sig"`
}

// Via is an invitation: a key that may bring one member in.
type Via struct {
	Pub     []byte `json:"pub"`
	Role    string `json:"role"`
	Expires int64  `json:"expires"`
	Sig     []byte `json:"sig"`
}

func (c *Cert) signed(space string, key []byte) bool {
	return verify(key, c.Sig, "niman-member-1", space, c.User, hex.EncodeToString(c.Sign),
		hex.EncodeToString(c.Box), c.Role, fmt.Sprint(c.N), hashHex(c.Name))
}

func (v *Via) signed(space string, key []byte) bool {
	return verify(key, v.Sig, "niman-invite-1", space, hex.EncodeToString(v.Pub), v.Role, fmt.Sprint(v.Expires))
}

// check says whether the certificate holds for a member with the given role;
// owner is the signing key of the owner it names.
func (c *Cert) check(space string, owner []byte) bool {
	if len(c.Box) != 32 || !validRole(c.Role) {
		return false
	}
	if c.Via == nil {
		return c.signed(space, owner)
	}
	return c.Via.Role == c.Role && c.Via.signed(space, owner) && c.signed(space, c.Via.Pub)
}

func validRole(role string) bool { return role == "owner" || role == "editor" || role == "reader" }

func keySigned(space string, epoch int64, user string, sealed, sig, by []byte) bool {
	return verify(by, sig, "niman-key-1", space, fmt.Sprint(epoch), user, hashHex(sealed))
}

// Succession is a member's new identity, signed by the one before.
type Succession struct {
	Old []byte `json:"old"`
	New []byte `json:"new"`
	Box []byte `json:"box"`
	Sig []byte `json:"sig"`
}

func (s *Succession) valid(user string) bool {
	return len(s.New) == 32 && len(s.Box) == 32 && verify(s.Old, s.Sig, "niman-succession-1", user,
		hex.EncodeToString(s.New), hex.EncodeToString(s.Box))
}

// Entry is one file in a commit, as the server sees it.
type Entry struct {
	Path string `json:"path"`
	// Base is the commit this replaces the version of; 0 for a new file.
	Base    int64    `json:"base"`
	Del     bool     `json:"del,omitempty"`
	Blob    []byte   `json:"blob"`
	Sig     []byte   `json:"sig"`
	Objects []string `json:"objects,omitempty"`
	// Owner marks a file as one member's own: nobody else receives it.
	Owner string `json:"owner,omitempty"`
	Seq   int64  `json:"seq,omitempty"`
}

func (e *Entry) lines(space string) []string {
	del := "0"
	if e.Del {
		del = "1"
	}
	return []string{"niman-entry-1", space, e.Path, fmt.Sprint(e.Base), del, e.Owner, hashHex(e.Blob)}
}

func (e *Entry) digest(space string) string {
	return hashHex([]byte(strings.Join(e.lines(space), "\n")), e.Sig)
}

func commitDigest(space string, entries []Entry) string {
	h := sha256.New()
	for i := range entries {
		h.Write([]byte(entries[i].digest(space)))
	}
	return hex.EncodeToString(h.Sum(nil))
}

// chain is the hash of a commit: of all those before it, through theirs.
func chain(previous string, seq int64, digest, user, device string, at int64) string {
	return hashHex([]byte(strings.Join([]string{"niman-commit-1", previous,
		fmt.Sprint(seq), digest, user, device, fmt.Sprint(at)}, "\n")))
}

// Content is what the encrypted part of an entry says: read only for a plain
// folder.
type Content struct {
	Path     string   `json:"p"`
	Kind     string   `json:"t"`
	Size     int64    `json:"s"`
	Modified int64    `json:"m"`
	Hash     string   `json:"h"`
	Objects  []string `json:"o"`
}

func openEntry(key []byte, space, path string, blob []byte) (Content, error) {
	var c Content
	data, err := openBlob(key, blob, "entry", space+"/"+path)
	if err != nil {
		return c, err
	}
	return c, json.Unmarshal(data, &c)
}
