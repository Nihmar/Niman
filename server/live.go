package main

import (
	"context"
	"database/sql"
	"encoding/json"
	"net/http"
	"sync"
	"time"

	"github.com/coder/websocket"
)

// The live channel: one WebSocket a device. It says that something is new, and
// carries the letters typed in a note open on two devices. The server puts
// those in order and reads none of them; docs/records/shared-sync-server.md,
// "Live editing without a CRDT".

const (
	// maxMessage lets through the text of a note as large as live editing takes.
	maxMessage = 8 << 20
	// maxRoom is how much a room may keep before its devices must start over.
	maxRoom = 16 << 20
	// roomLife is how long an empty room waits for a device whose network
	// dropped.
	roomLife  = 2 * time.Minute
	maxRooms  = 64
	peerQueue = 512
	// maxPeers is how many connections a device keeps: the app makes one, and
	// one whose network dropped may still be here for a while.
	maxPeers = 8
	// overlap is how far behind the last text a batch may still be based: a
	// text carries the batches of that stretch with it.
	overlap = 50
)

// message is what goes over the channel, both ways; T says which.
type message struct {
	T     string `json:"t"`
	Space string `json:"s,omitempty"`
	Doc   string `json:"d,omitempty"`
	Room  string `json:"room,omitempty"`
	Seq   int64  `json:"seq,omitempty"`
	Rev   int64  `json:"rev,omitempty"`
	Base  int64  `json:"base,omitempty"`
	// ID is the sender's own number for a batch, given back with it.
	ID   int64  `json:"id,omitempty"`
	By   string `json:"by,omitempty"`
	User string `json:"user,omitempty"`
	// Saves says that a device saves the note for everyone, if asked to.
	Saves bool   `json:"w,omitempty"`
	Data  []byte `json:"data,omitempty"`
	// Of an answer to open: the text at Rev, and the batches after it.
	Snap  *snapshot        `json:"snap,omitempty"`
	Ops   []message        `json:"ops,omitempty"`
	Peers []message        `json:"peers,omitempty"`
	Heads map[string]int64 `json:"heads,omitempty"`
}

type snapshot struct {
	Rev  int64  `json:"rev"`
	Data []byte `json:"data"`
}

type peer struct {
	id, user, device string
	out              chan message
	cancel           context.CancelFunc
	rooms            map[string]*room
	since            time.Time
}

type room struct {
	id   string
	key  string
	rev  int64
	snap *snapshot
	ops  []message
	size int
	// peers are the devices in it, and whether each could save the note.
	peers map[*peer]bool
	empty time.Time
}

// Hub knows who is connected and what they have open.
type Hub struct {
	server *Server
	mu     sync.Mutex
	peers  map[*peer]bool
	rooms  map[string]*room
	// alone are the readers who found nobody writing in a note, by room.
	alone map[string]map[*peer]bool
}

func newHub(s *Server) *Hub {
	return &Hub{server: s, peers: map[*peer]bool{}, rooms: map[string]*room{}, alone: map[string]map[*peer]bool{}}
}

func (h *Hub) serve(w http.ResponseWriter, r *http.Request) {
	c, err := h.server.identify(r)
	if err != nil {
		h.server.refuse(w, r, err)
		return
	}
	conn, err := websocket.Accept(w, r, nil)
	if err != nil {
		return
	}
	defer conn.CloseNow()
	conn.SetReadLimit(maxMessage)
	ctx, cancel := context.WithCancel(r.Context())
	defer cancel()
	p := &peer{id: randomID(6), user: c.user, device: c.device, out: make(chan message, peerQueue), cancel: cancel, rooms: map[string]*room{}, since: time.Now()}
	h.mu.Lock()
	h.makeRoom(c.device)
	h.peers[p] = true
	h.mu.Unlock()
	defer h.gone(p)

	heads := map[string]int64{}
	list, _ := rows(h.server.store.db, scanString, "SELECT space FROM members WHERE user = ? AND removed IS NULL", c.user)
	for _, space := range list {
		var last int64
		if h.server.store.db.QueryRow("SELECT last FROM spaces WHERE id = ?", space).Scan(&last) == nil {
			heads[space] = last
		}
	}
	h.send(p, message{T: "hello", By: p.id, Heads: heads})
	go h.write(ctx, cancel, conn, p)
	for {
		_, data, err := conn.Read(ctx)
		if err != nil {
			return
		}
		var m message
		if json.Unmarshal(data, &m) != nil {
			return
		}
		h.receive(p, c, m)
	}
}

func (h *Hub) write(ctx context.Context, cancel context.CancelFunc, conn *websocket.Conn, p *peer) {
	defer cancel()
	// Often enough that a proxy does not take the line for dead.
	ping := time.NewTicker(25 * time.Second)
	defer ping.Stop()
	for {
		select {
		case <-ctx.Done():
			return
		case <-ping.C:
			wait, done := context.WithTimeout(ctx, 15*time.Second)
			err := conn.Ping(wait)
			done()
			if err != nil {
				return
			}
		case m := <-p.out:
			data, _ := json.Marshal(m)
			wait, done := context.WithTimeout(ctx, 30*time.Second)
			err := conn.Write(wait, websocket.MessageText, data)
			done()
			if err != nil {
				return
			}
		}
	}
}

// send queues a message. A device that does not keep up is let go: it connects
// again and asks for what it missed.
func (h *Hub) send(p *peer, m message) {
	select {
	case p.out <- m:
	default:
		p.cancel()
	}
}

func (h *Hub) receive(p *peer, c caller, m message) {
	if m.T == "open" {
		a, err := h.server.access(m.Space, c)
		if err != nil || !isHex(m.Doc, 16) {
			h.send(p, message{T: "refused", Space: m.Space, Doc: m.Doc})
			return
		}
		h.open(p, m, a)
		return
	}
	key := m.Space + "/" + m.Doc
	if m.T == "op" || m.T == "snap" {
		if a, err := h.server.access(m.Space, c); err != nil || !a.writes() {
			h.send(p, message{T: "refused", Space: m.Space, Doc: m.Doc})
			return
		}
	}
	h.mu.Lock()
	defer h.mu.Unlock()
	r := p.rooms[key]
	if r == nil {
		if m.T == "close" {
			delete(h.alone[key], p)
		}
		return
	}
	switch m.T {
	case "op":
		// Accepted whatever it was based on, as long as those it does not
		// know of are still here for the others to move it over.
		if r.snap == nil || m.Base > r.rev || m.Base < r.snap.Rev-overlap || len(m.Data) == 0 {
			h.reset(r)
			return
		}
		// Sent again after the network dropped, though it had arrived.
		for i := len(r.ops) - 1; i >= 0 && m.ID != 0; i-- {
			if r.ops[i].ID == m.ID {
				return
			}
		}
		r.rev++
		op := message{T: "op", Space: m.Space, Doc: m.Doc, Rev: r.rev, Base: m.Base, ID: m.ID, By: p.id, Data: m.Data}
		r.ops = append(r.ops, op)
		if r.size += len(m.Data); r.size > maxRoom {
			h.reset(r)
			return
		}
		h.tell(r, nil, op)
	case "snap":
		if m.Rev > r.rev || (r.snap != nil && m.Rev <= r.snap.Rev) || len(m.Data) == 0 {
			return
		}
		first := r.snap == nil
		r.snap = &snapshot{Rev: m.Rev, Data: m.Data}
		// Some batches behind it stay, for a device about to send one based
		// on them.
		const spare = 200
		keep := r.ops[:0]
		size := len(m.Data)
		for _, op := range r.ops {
			if op.Rev > m.Rev-spare {
				keep = append(keep, op)
				size += len(op.Data)
			}
		}
		r.ops, r.size = keep, size
		if first {
			for other := range r.peers {
				if other != p {
					h.send(other, h.opened(r, other, m.Space, m.Doc, -1))
				}
			}
		}
	case "say":
		if len(m.Data) <= 4096 {
			h.tell(r, p, message{T: "say", Space: m.Space, Doc: m.Doc, By: p.id, User: p.user, Data: m.Data})
		}
	case "close":
		h.leave(p, key)
	}
}

func (h *Hub) open(p *peer, m message, a access) {
	h.mu.Lock()
	defer h.mu.Unlock()
	key := m.Space + "/" + m.Doc
	h.leave(p, key)
	r := h.rooms[key]
	if r != nil && len(r.peers) == 0 && m.Room != r.id {
		// Nobody is coming back to it: the file is what counts again.
		r = nil
	}
	if r == nil {
		if !a.writes() {
			// A reader alone has nobody to read from: told when someone comes.
			if h.alone[key] == nil {
				h.alone[key] = map[*peer]bool{}
			}
			h.alone[key][p] = true
			h.send(p, message{T: "alone", Space: m.Space, Doc: m.Doc})
			return
		}
		r = &room{id: randomID(8), key: key, peers: map[*peer]bool{}}
		h.rooms[key] = r
		for other := range h.alone[key] {
			h.send(other, message{T: "reset", Space: m.Space, Doc: m.Doc})
		}
		delete(h.alone, key)
	}
	if len(p.rooms) >= maxRooms {
		h.send(p, message{T: "refused", Space: m.Space, Doc: m.Doc})
		return
	}
	h.enter(p, r, m, m.Saves && a.writes())
	from := int64(-1)
	if m.Room == r.id && r.snap != nil && m.Rev <= r.rev {
		from = m.Rev
	}
	h.send(p, h.opened(r, p, m.Space, m.Doc, from))
}

func (h *Hub) enter(p *peer, r *room, m message, saves bool) {
	h.tell(r, nil, message{T: "joined", Space: m.Space, Doc: m.Doc, By: p.id, User: p.user, Saves: saves})
	r.peers[p] = saves
	p.rooms[r.key] = r
}

// opened says what a room holds: to a device coming back from revision from,
// only what it missed.
func (h *Hub) opened(r *room, to *peer, space, doc string, from int64) message {
	m := message{T: "opened", Space: space, Doc: doc, Room: r.id, Rev: r.rev}
	for p, saves := range r.peers {
		if p != to {
			m.Peers = append(m.Peers, message{By: p.id, User: p.user, Saves: saves})
		}
	}
	if r.snap == nil {
		return m
	}
	oldest := r.rev + 1
	if len(r.ops) > 0 {
		oldest = r.ops[0].Rev
	}
	if from < 0 || from+1 < oldest {
		m.Snap = r.snap
		from = r.snap.Rev
	}
	for _, op := range r.ops {
		if op.Rev > from {
			m.Ops = append(m.Ops, op)
		}
	}
	return m
}

func (h *Hub) tell(r *room, except *peer, m message) {
	for p := range r.peers {
		if p != except {
			h.send(p, m)
		}
	}
}

// reset ends a room whose devices can no longer agree through it; they open it
// again from the file.
func (h *Hub) reset(r *room) {
	space, doc := r.key[:32], r.key[33:]
	h.tell(r, nil, message{T: "reset", Space: space, Doc: doc})
	for p := range r.peers {
		delete(p.rooms, r.key)
	}
	delete(h.rooms, r.key)
}

func (h *Hub) leave(p *peer, key string) {
	r := p.rooms[key]
	if r == nil {
		return
	}
	delete(p.rooms, key)
	delete(r.peers, p)
	if r.snap == nil {
		// Whoever was to give the text is gone, perhaps: those who wait ask
		// again.
		h.reset(r)
		return
	}
	h.tell(r, nil, message{T: "left", Space: key[:32], Doc: key[33:], By: p.id})
	r.empty = time.Now()
}

func (h *Hub) gone(p *peer) {
	h.mu.Lock()
	defer h.mu.Unlock()
	delete(h.peers, p)
	for key, waiting := range h.alone {
		if delete(waiting, p); len(waiting) == 0 {
			delete(h.alone, key)
		}
	}
	for key := range p.rooms {
		h.leave(p, key)
	}
}

func (h *Hub) tidy() {
	h.mu.Lock()
	defer h.mu.Unlock()
	for key, r := range h.rooms {
		if len(r.peers) == 0 && time.Since(r.empty) > roomLife {
			delete(h.rooms, key)
		}
	}
}

// committed tells the members of a space that it moved on.
func (h *Hub) committed(space string, seq int64, device string) {
	h.toMembers(space, message{T: "commit", Space: space, Seq: seq, By: device})
}

// members tells those in a space, and those just out of it, that who is in
// changed.
func (h *Hub) members(space string) { h.changed(space, h.who(space)) }

// who is or was in a space, and whether they still are.
func (h *Hub) who(space string) map[string]bool {
	in := map[string]bool{}
	rows(h.server.store.db, func(r *sql.Rows) (any, error) {
		var user string
		var is bool
		err := r.Scan(&user, &is)
		in[user] = is
		return nil, err
	}, "SELECT user, removed IS NULL FROM members WHERE space = ?", space)
	return in
}

func (h *Hub) changed(space string, in map[string]bool) {
	h.mu.Lock()
	defer h.mu.Unlock()
	for p := range h.peers {
		allowed, known := in[p.user]
		if known {
			h.send(p, message{T: "members", Space: space})
		}
		if !allowed {
			for key := range p.rooms {
				if key[:32] == space {
					h.leave(p, key)
				}
			}
		}
	}
}

func (h *Hub) toMembers(space string, m message) {
	users, err := rows(h.server.store.db, scanString, "SELECT user FROM members WHERE space = ? AND removed IS NULL", space)
	if err != nil {
		return
	}
	in := map[string]bool{}
	for _, u := range users {
		in[u] = true
	}
	h.mu.Lock()
	defer h.mu.Unlock()
	for p := range h.peers {
		if in[p.user] {
			h.send(p, m)
		}
	}
}

// makeRoom ends the oldest connection of a device that has as many as it may;
// h.mu is held.
func (h *Hub) makeRoom(device string) {
	var oldest *peer
	n := 0
	for p := range h.peers {
		if p.device != device {
			continue
		}
		if n++; oldest == nil || p.since.Before(oldest.since) {
			oldest = p
		}
	}
	if n >= maxPeers {
		oldest.cancel()
	}
}

// drop ends the connections that match.
func (h *Hub) drop(match func(*peer) bool) {
	h.mu.Lock()
	defer h.mu.Unlock()
	for p := range h.peers {
		if match(p) {
			p.cancel()
		}
	}
}

func (h *Hub) connected() map[string]bool {
	h.mu.Lock()
	defer h.mu.Unlock()
	out := map[string]bool{}
	for p := range h.peers {
		out[p.device] = true
	}
	return out
}
