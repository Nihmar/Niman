import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:niman/src/diff/text_op.dart';
import 'package:niman/src/markdown/edit/edit_guard.dart';
import 'package:niman/src/markdown/source_edit.dart';
import 'package:niman/src/markdown/surface_controller.dart';
import 'package:niman/src/sync/server/live_note.dart';
import 'package:niman/src/sync/server/server_sync.dart';
import 'package:niman/src/ui/strings.dart';

/// The open note on the sync server: written together with whoever has it open
/// too ([LiveNote]), or only read where this member may only read it.
///
/// Idle, at no cost, in a library that is on no sync server.
final class NoteLive extends ChangeNotifier {
  /// The note at [path] of the library, on [surface], once [ready]. [saved]
  /// says whether its text is in its file, [onlyRead] is told that the text
  /// shown came from others and is nobody's to save, [reread] shows the file
  /// again, and [refused] says why an edit was not made.
  new({
    required this.server,
    required this.path,
    required this.surface,
    required this.ready,
    required this.saved,
    required this.onlyRead,
    required this.reread,
    required this.refused,
  });

  /// The library's sync server, or null.
  final ServerSync? Function() server;

  /// The note's path in the library, or null outside one.
  final String? Function() path;

  /// The note's surface, or null while it loads.
  final MarkdownSurfaceController? Function() surface;

  /// Whether the note is loaded.
  final bool Function() ready;

  /// Whether nothing waits to be saved.
  final bool Function() saved;

  /// Hears that what is shown is not to be saved.
  final VoidCallback onlyRead;

  /// Reads the file again.
  final VoidCallback reread;

  /// Says that an edit was refused, and why.
  final void Function(String why) refused;

  ServerSync? _server;
  LiveNote? _note;
  bool _owned = false;

  /// The others in the note now.
  List<LivePerson> get people => _note?.people ?? const [];

  /// Whether the note may only be read here.
  bool get readOnly => _guard.on;
  late final _ReadOnly _guard = _ReadOnly(refused);

  /// Whether the text shown is the others', newer than the file here.
  bool get ownsText => _note?.ownsText ?? false;

  /// Ticks when the letters or the scroll moved, and with them where the
  /// others are on the screen.
  final ValueNotifier<int> moves = ValueNotifier(0);

  /// The note was opened, or moved, or the server came or went.
  void follow() {
    final server = this.server();
    if (!identical(server, _server)) {
      _server?.removeListener(follow);
      _server = server?..addListener(follow);
    }
    final surface = this.surface();
    final path = this.path();
    if (surface == null || !ready()) return;
    final buffer = surface.buffer;
    final readOnly = path != null && (server?.isReadOnly(path) ?? false);
    if (readOnly != _guard.on ||
        (readOnly && !identical(buffer.guard, _guard))) {
      _guard.on = readOnly;
      if (readOnly) {
        buffer.guard ??= _guard;
      } else if (identical(buffer.guard, _guard)) {
        buffer.guard = null;
      }
      notifyListeners();
    }
    final wanted =
        path != null && server != null && server.active && server.liveOn;
    if (_note case final note?) {
      if (wanted && note.path == path && identical(note.server, server)) return;
      leave();
    }
    // In another pane already: this one follows the file, as ever.
    if (!wanted || server.files.busy(path)) return;
    _note = LiveNote(
      server: server,
      path: path,
      editor: _Editor(surface, this),
      saves: server.automatic,
    )..addListener(_changed);
  }

  void _changed() {
    if (_owned && !ownsText) scheduleMicrotask(reread);
    _owned = ownsText;
    notifyListeners();
  }

  /// The note was edited, here or by what came.
  void edited() {
    moves.value++;
    if (_note == null) return;
    if (_note!.path != path()) follow();
    _note?.edited();
  }

  /// The caret moved.
  void moved() => _note?.moved();

  /// The note reached its file.
  void landed() => _note?.settle();

  /// Runs [work], which may change a note that is only read: the file's own
  /// text coming in.
  Future<void> letIn(Future<void> Function() work) async {
    if (ownsText) return;
    _guard.lifted++;
    try {
      await work();
    } finally {
      _guard.lifted--;
    }
  }

  /// The note is being left: what was typed last still goes out.
  void leave() {
    final note = _note;
    if (note == null) return;
    _note = null;
    _owned = false;
    note.removeListener(_changed);
    unawaited(note.close());
  }

  @override
  void dispose() {
    leave();
    _server?.removeListener(follow);
    moves.dispose();
    super.dispose();
  }
}

final class _ReadOnly implements EditGuard {
  new(this._refused);

  final void Function(String why) _refused;
  bool on = false;
  int lifted = 0;

  @override
  String? refusal(Iterable<(int, int)> spans) =>
      on && lifted == 0 ? AppStrings.srvReadOnly : null;

  @override
  void refused(String reason) => _refused(reason);

  @override
  void applied(SourceEdit edit) {}
}

/// The editor as its session has it: the one surface the session began with,
/// so that nothing of another note is ever taken for this one's.
final class _Editor implements LiveEditor {
  new(this._surface, this._live);

  final MarkdownSurfaceController _surface;
  final NoteLive _live;

  @override
  String get text => _surface.buffer.text;

  @override
  void take(TextOp edit) {
    _live._guard.lifted++;
    try {
      _surface.takeOutside(edit);
    } finally {
      _live._guard.lifted--;
    }
    if (_live.readOnly) _live.onlyRead();
  }

  @override
  bool get composing => _surface.composing;

  @override
  bool get saved => !identical(_live.surface(), _surface) || _live.saved();

  @override
  ({int anchor, int extent}) get selection {
    final at = _surface.selection;
    return (anchor: at.anchor, extent: at.extent);
  }
}
