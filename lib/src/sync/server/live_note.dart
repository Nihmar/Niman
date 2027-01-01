import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:niman/src/core/logging.dart';
import 'package:niman/src/diff/text_op.dart';
import 'package:niman/src/sync/server/live_base.dart';
import 'package:niman/src/sync/server/live_files.dart';
import 'package:niman/src/sync/server/live_text.dart';
import 'package:niman/src/sync/server/server_connection.dart';
import 'package:niman/src/sync/server/server_sync.dart';
import 'package:path/path.dart' as p;

/// The editor of a note, as its live session uses it.
abstract interface class LiveEditor {
  /// The note's text now.
  String get text;

  /// Makes [edit], made elsewhere to this very text.
  void take(TextOp edit);

  /// Whether the keyboard is in the middle of a word it may still change.
  bool get composing;

  /// Whether the text is in the note's file: a hint, it is looked at anyway.
  bool get saved;

  /// Where the caret is, and what it has selected.
  ({int anchor, int extent}) get selection;
}

/// Somebody else with the note open, on one device.
@immutable
final class LivePerson {
  /// The device [id] of [user], called [name].
  const new({
    required this.id,
    required this.user,
    this.name = '',
    this.saves = false,
    this.anchor,
    this.extent,
  });

  /// The device's name on the channel.
  final String id;

  /// The person.
  final String user;

  /// What they are called; empty until they said it.
  final String name;

  /// Whether the device could save the note for everyone.
  final bool saves;

  /// Where their selection began, in the text here; null until known.
  final int? anchor;

  /// Where their caret is.
  final int? extent;

  LivePerson _at(int anchor, int extent, {String? name}) => LivePerson(
    id: id,
    user: user,
    name: name ?? this.name,
    saves: saves,
    anchor: anchor,
    extent: extent,
  );
}

/// One note open here, written together with whoever else has it open
/// (docs/records/shared-sync-server.md, "Live editing without a CRDT").
///
/// Alone in it nothing is sent but the news that it is open. With somebody
/// else, what is typed goes out as it is typed; one device of those there
/// saves the file to the server ([leads]), and the others hold theirs back
/// ([LiveFiles]).
final class LiveNote extends ChangeNotifier implements LiveSeat {
  /// The note at [path] of [server]'s library, in [editor]. [saves] says
  /// whether this device syncs by itself, and so could save it for everyone.
  new({
    required this.server,
    required this.path,
    required this.editor,
    required this.saves,
  }) {
    _hearing = server.liveMessages.listen(_heard);
    server
      ..files.seats[path] = this
      ..addListener(_serverChanged);
    _serverChanged();
  }

  static const _log = AppLogger(name: 'sync');

  /// The longest text written together, in UTF-16 units: the whole of it goes
  /// to each who joins.
  static const int limit = 1 << 20;

  /// How long typing gathers before it is sent.
  static const _gather = Duration(milliseconds: 40);

  /// How long what others write waits for the keyboard to finish a word.
  static const _patience = Duration(milliseconds: 1200);

  /// The library's server.
  final ServerSync server;

  /// The note, in the library.
  final String path;

  /// Its editor.
  final LiveEditor editor;

  /// Whether this device could save it for everyone.
  final bool Function() saves;

  late final StreamSubscription<Map<String, Object?>> _hearing;

  /// The others there now, those who came first ahead.
  List<LivePerson> get people => List.unmodifiable(_people.values);
  final Map<String, LivePerson> _people = {};

  ServerLocation? _at;
  late LiveBase _base;
  bool _asking = false;
  bool _open = false;
  bool _refused = false;
  bool _closed = false;

  /// Whether this device opened the room, and gives its text to who joins.
  bool _first = false;

  @override
  String get room => _room;
  // ignore: read before one opens
  String _room = '';

  LiveText? _live;

  /// Where the text a session that broke had got to, for the next one.
  String? _left;

  @override
  int get rev => _live?.rev ?? -1;

  @override
  bool get others => _people.isNotEmpty;

  @override
  bool get leads {
    if (!(_at?.writes ?? false) || !saves()) return false;
    final me = server.connection?.peer ?? '';
    return _people.values.every(
      (one) => !one.saves || one.id.compareTo(me) > 0,
    );
  }

  /// Whether the note's text is, for now, what the session says and not what
  /// the disk does: that of who may only read.
  bool get ownsText => _live != null && others && !_writes;

  /// Whether all that was written here has been heard back.
  bool get quiet => _live?.quiet ?? true;

  @override
  bool get writes => _writes;

  bool get _writes => _at?.writes ?? false;

  // --- the room -------------------------------------------------------------

  void _serverChanged() {
    if (_closed || _leaving) return;
    if (!server.liveOn) return;
    final peer = server.connection?.peer;
    if (server.connected && (!_open || peer == _as)) {
      if (!_open) unawaited(_enter());
      return;
    }
    if (!_open && _people.isEmpty) return;
    // Kept as it is: back within two minutes, only what was missed comes.
    _open = false;
    _people.clear();
    notifyListeners();
    if (server.connected) unawaited(_enter());
  }

  /// The name on the channel the room was opened with.
  String? _as;

  /// The note was synced, or shared: a session that could not begin may now.
  void retry() {
    if (!_open && !_refused && server.connected) unawaited(_enter());
  }

  Future<void> _enter() async {
    if (_asking || _closed || _refused) return;
    _asking = true;
    try {
      final connection = server.connection;
      if (connection == null || editor.text.length > limit) return;
      final at = await connection.locate(path);
      final base = await server.agreed(path);
      // Never synced: nobody else can have it open.
      if (_closed || at.hash == null || base == null) return;
      _at = at;
      _base = base;
      _as = connection.peer;
      _open = await connection.send({
        't': 'open',
        's': at.space,
        'd': at.id,
        'w': at.writes && saves(),
        if (_live != null) ...{'room': _room, 'rev': _live!.rev},
      });
    } on Object catch (e) {
      _log.info('live: $path is not open with others: $e');
    } finally {
      _asking = false;
    }
  }

  Future<void> _send(
    String what, [
    Map<String, Object?> more = const {},
  ]) async {
    final at = _at;
    if (at == null || !_open) return;
    try {
      await server.connection?.send({
        't': what,
        's': at.space,
        'd': at.id,
        ...more,
      });
    } on Object catch (e) {
      _log.debug('live: $what of $path: $e');
    }
  }

  static List<int> _pack(Object? value) => utf8.encode(jsonEncode(value));

  static Object? _unpack(Object? data) =>
      jsonDecode(utf8.decode(data! as List<int>));

  void _heard(Map<String, Object?> message) {
    // On the way out only its own last letters matter.
    if (_leaving && message['t'] != 'op') return;
    if (_closed || message['s'] != _at?.space || message['d'] != _at?.id) {
      return;
    }
    // While the keyboard is composing a word, what others write waits: the
    // word would be broken off under the writer's fingers.
    if (_waiting.isNotEmpty || (message['t'] == 'op' && _busy)) {
      _waiting.add(message);
      _wait ??= Timer(const Duration(milliseconds: 100), _drain);
      return;
    }
    _hear(message);
  }

  final List<Map<String, Object?>> _waiting = [];
  Timer? _wait;
  final Stopwatch _sinceTyped = Stopwatch()..start();

  bool get _busy => editor.composing && _sinceTyped.elapsed < _patience;

  void _drain() {
    _wait = null;
    if (_closed) return;
    if (_busy) {
      _wait = Timer(const Duration(milliseconds: 100), _drain);
      return;
    }
    final all = [..._waiting];
    _waiting.clear();
    all.forEach(_hear);
  }

  void _hear(Map<String, Object?> message) {
    try {
      switch (message['t']) {
        case 'opened':
          _opened(message);
        case 'joined':
          final one = _person(message);
          _people[one.id] = one;
          if (_live == null && _first && _writes && !_leaving) {
            unawaited(_give());
          }
          _sayWhere();
          notifyListeners();
        case 'left':
          if (_people.remove(message['by']) == null) return;
          notifyListeners();
          settle();
        case 'op':
          if (_live != null) _hearBatch(message);
          _pump();
        case 'say':
          _hearWhere(message);
        case 'reset':
          _startOver('the server asked');
        case 'refused':
          // Of an open: no longer let in. Of a batch: may only read now.
          _refused = _live == null;
          _open = false;
          _people.clear();
          if (!_refused) _startOver('refused');
          notifyListeners();
      }
    } on Object catch (e) {
      _startOver('$e');
    }
  }

  LivePerson _person(Map<String, Object?> one) => LivePerson(
    id: one['by']! as String,
    user: one['user'] as String? ?? '',
    saves: one['w'] == true,
  );

  void _opened(Map<String, Object?> message) {
    final again = _live != null && message['room'] == _room;
    _room = message['room']! as String;
    _people.clear();
    for (final one in message['peers'] as List<Object?>? ?? const []) {
      final person = _person(one! as Map<String, Object?>);
      _people[person.id] = person;
    }
    final snap = message['snap'] as Map<String, Object?>?;
    if (snap != null) {
      if (_live case final live?) _left = live.agreed;
      _live = null;
      _join(snap, message['ops']);
    } else if (again) {
      _flush();
      _hearAll(message['ops']);
      // What was on its way when the network dropped, and did not arrive.
      if (_live!.sent case final sent?) unawaited(_sendBatch(sent));
      _pump();
    } else {
      if (_live case final live?) _left = live.agreed;
      _live = null;
      _first = _people.isEmpty;
    }
    _sayWhere();
    notifyListeners();
  }

  /// Gives the note's text to the first who joins.
  Future<void> _give() async {
    final text = editor.text;
    _live = LiveText(text);
    await _sendText(_live!);
  }

  Future<void> _sendText(LiveText live) async {
    final base = _left ?? _base.text;
    await _send('snap', {
      'rev': live.rev,
      'data': _pack({
        'x': live.agreed,
        'o': live.past,
        // What it has grown from, for who joins with another version.
        'q': _seq,
        'b': TextOp.between(live.agreed, base),
      }),
    });
  }

  /// How new the version is that this device's text has grown from; 0 when
  /// the server has a newer one.
  int get _seq => _at!.hash == _base.hash ? _at!.seq : 0;

  /// Takes the text of the others, and gives them what was written here.
  void _join(Map<String, Object?> snap, Object? ops) {
    final rev = snap['rev'] as int? ?? 0;
    final given = _unpack(snap['data'])! as Map<String, Object?>;
    final text = given['x']! as String;
    final live = LiveText(
      text,
      rev: rev,
      past: [
        for (final op in given['o']! as List<Object?>) TextOp.fromJson(op),
      ],
    );
    _hearInto(live, ops);
    final mine = editor.text;
    if (!_writes) {
      _live = live;
      _take(TextOp.between(mine, live.text));
      return;
    }
    // Both texts have grown from the older of the two versions; the one here
    // is the older too when it is an earlier point of this very room.
    final here = _at!.hash == _base.hash
        ? LiveMark.read(_at!.live)?.room
        : null;
    final base =
        _left ??
        (here != _room && _seq > (given['q']! as int)
            ? TextOp.fromJson(given['b']).apply(text)
            : _base.text);
    _left = null;
    final theirs = TextOp.between(base, live.text);
    final ours = TextOp.between(base, mine);
    // Where both changed the same words, both stay.
    _live = live;
    _take(theirs.mergedOver(ours) ?? theirs.over(ours, first: true));
    live.typed(editor.text);
    _pump();
  }

  void _take(TextOp edit) {
    if (edit.isEmpty || _leaving) return;
    _taking = true;
    try {
      editor.take(edit);
    } finally {
      _taking = false;
    }
    _shift(edit);
  }

  bool _taking = false;

  void _startOver(String why) {
    _log.info('live: $path starts over: $why');
    if (_live case final live?) _left = live.agreed;
    _live = null;
    _open = false;
    _room = '';
    _people.clear();
    // Of the session that ended.
    _waiting.clear();
    notifyListeners();
    if (!_closed) {
      Timer(Duration(milliseconds: 200 + Random().nextInt(600)), retry);
    }
  }

  // --- the batches ----------------------------------------------------------

  // Names of batches, never the same on two devices: what the server knows
  // one sent twice by.
  int _name = Random().nextInt(1 << 31) * (1 << 20) + 1;
  Timer? _typing;

  /// The note changed here; the change of others is told apart.
  void edited() {
    if (_taking || _closed) return;
    _sinceTyped.reset();
    if (_live == null || !_writes) return;
    _typing ??= Timer(_gather, () {
      _typing = null;
      _flush();
      _pump();
      _sayWhere();
    });
  }

  void _flush() {
    if (_writes && !_leaving) _live?.typed(editor.text);
  }

  /// Sends what waits, or settles when nothing does.
  void _pump() {
    final live = _live;
    if (live == null || !_open) return;
    if (live.next() case final op?) {
      _name++;
      unawaited(_sendBatch(op));
    } else if (live.quiet) {
      settle();
    }
  }

  Future<void> _sendBatch(TextOp op) =>
      _send('op', {'base': _live!.rev, 'id': _name, 'data': _pack(op)});

  void _hearAll(Object? ops) {
    for (final op in ops as List<Object?>? ?? const []) {
      _hearBatch(op! as Map<String, Object?>);
    }
  }

  void _hearInto(LiveText live, Object? ops) {
    for (final op in ops as List<Object?>? ?? const []) {
      final batch = op! as Map<String, Object?>;
      live.heard(
        TextOp.fromJson(_unpack(batch['data'])),
        base: batch['base'] as int? ?? 0,
        number: batch['rev']! as int,
      );
    }
  }

  void _hearBatch(Map<String, Object?> batch) {
    final live = _live!;
    final number = batch['rev']! as int;
    // Came with the text already.
    if (number <= live.rev) return;
    _flush();
    final mine = live.sent != null && batch['id'] == _name;
    final change = live.heard(
      TextOp.fromJson(_unpack(batch['data'])),
      base: batch['base'] as int? ?? 0,
      number: number,
      mine: mine,
    );
    _take(change);
    // The room keeps few batches: now and then one device sends the whole.
    if (mine && number % 200 == 0) unawaited(_sendText(live));
  }

  // --- where everybody is ----------------------------------------------------

  Timer? _telling;

  /// The caret moved.
  void moved() {
    if (_people.isEmpty || _live == null) return;
    _telling ??= Timer(const Duration(milliseconds: 80), () {
      _telling = null;
      _sayWhere();
    });
  }

  void _sayWhere() {
    if (_people.isEmpty || _closed || _leaving) return;
    final (:anchor, :extent) = editor.selection;
    unawaited(
      _send('say', {
        'data': _pack({
          'n': server.connection?.account.name ?? '',
          'a': anchor,
          'e': extent,
        }),
      }),
    );
  }

  void _hearWhere(Map<String, Object?> message) {
    final one = _people[message['by']];
    if (one == null) return;
    final said = _unpack(message['data'])! as Map<String, Object?>;
    final live = _live;
    // Their text and this one differ by what is still on its way: close
    // enough, and right again at their next move.
    final most = live?.text.length ?? 0;
    int place(String key) => (said[key] as int? ?? 0).clamp(0, most);
    _people[one.id] = one._at(
      place('a'),
      place('e'),
      name: said['n'] as String?,
    );
    notifyListeners();
  }

  /// Moves everybody past [edit].
  void _shift(TextOp edit) {
    if (_people.isEmpty) return;
    for (final one in people) {
      if (one.extent == null) continue;
      _people[one.id] = one._at(edit.map(one.anchor!), edit.map(one.extent!));
    }
    notifyListeners();
  }

  // --- the file --------------------------------------------------------------

  Timer? _settling;

  /// Once all that is here has been heard by the others, and is in the file:
  /// says which point of the session the file is, so that it can be synced.
  void settle() {
    if (_live == null || _closed) return;
    _settling?.cancel();
    _settling = Timer(const Duration(milliseconds: 60), () {
      _settling = null;
      unawaited(_mark());
    });
  }

  /// The point the file was last said to be.
  int _marked = -1;

  Future<bool> _mark() async {
    final live = _live;
    if (live == null || !live.quiet || live.rev == _marked) return false;
    if (!_writes || !editor.saved) return false;
    final (rev, text) = (live.rev, live.text);
    final file = await readLiveFile(
      p.joinAll([server.root, ...p.posix.split(path)]),
    );
    if (file == null || file.text != text) return false;
    if (_live != live || live.rev != rev) return false;
    final mark = LiveMark(_room, rev, sha256: file.sha256);
    server.files.marks[path] = mark;
    try {
      await server.connection?.mark(path, file.sha1, '$mark');
    } on Object catch (e) {
      _log.debug('live: the mark of $path: $e');
      return false;
    }
    _marked = rev;
    if (!others || leads) server.onPaths([path]);
    return true;
  }

  @override
  bool get leaving => _leaving;
  bool _leaving = false;

  /// Ends the session: what was typed last still goes out, and the file is
  /// let to the sync again. The editor may be gone: it is not asked again.
  Future<void> close() async {
    if (_closed || _leaving) return;
    _typing?.cancel();
    _flush();
    _leaving = true;
    _pump();
    server.removeListener(_serverChanged);
    // The last save lands after the note is left.
    final patience = Stopwatch()..start();
    while (_live != null &&
        _writes &&
        _open &&
        _marked != rev &&
        patience.elapsed < const Duration(seconds: 3) &&
        !await _mark()) {
      await Future<void>.delayed(const Duration(milliseconds: 100));
    }
    // Opened again meanwhile, the room is the new session's.
    if (identical(server.files.seats[path], this)) unawaited(_send('close'));
    dispose();
  }

  @override
  void dispose() {
    if (_closed) return;
    _closed = true;
    _typing?.cancel();
    _telling?.cancel();
    _settling?.cancel();
    _wait?.cancel();
    server.removeListener(_serverChanged);
    unawaited(_hearing.cancel());
    if (identical(server.files.seats[path], this)) {
      server.files.seats.remove(path);
      if (_live != null || _left != null) server.onPaths([path]);
    }
    super.dispose();
  }
}
