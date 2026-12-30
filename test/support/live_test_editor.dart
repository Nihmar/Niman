import 'dart:async';

import 'package:niman/src/diff/text_op.dart';
import 'package:niman/src/sync/server/live_note.dart';
import 'package:niman/src/sync/sync_store.dart';

import 'sync_server_rig.dart';

/// The editor of a note in a live session, without the screen: it holds the
/// text, and saves it to the device's file a moment after each change.
final class LiveTestEditor implements LiveEditor {
  /// Opens [path] on [device], whose service runs.
  new(this.device, this.path) : text = device.read(path)! {
    live = LiveNote(
      server: device.service!.server,
      path: path,
      editor: this,
      saves: () => true,
    );
  }

  final SyncServerDevice device;
  final String path;
  late final LiveNote live;

  @override
  String text;

  @override
  bool composing = false;

  @override
  bool get saved => _saving == null;

  @override
  ({int anchor, int extent}) selection = (anchor: 0, extent: 0);

  /// Whether what comes is saved too: not where the note may only be read.
  bool saves = true;

  Timer? _saving;

  /// Writes [words] after the first [after] in the note.
  void type(String after, String words) {
    final at = after.isEmpty ? 0 : text.indexOf(after) + after.length;
    text = text.replaceRange(at, at, words);
    selection = (anchor: at + words.length, extent: at + words.length);
    _changed();
    live.edited();
  }

  @override
  void take(TextOp edit) {
    text = edit.apply(text);
    if (saves) _changed();
  }

  void _changed() {
    _saving?.cancel();
    _saving = Timer(const Duration(milliseconds: 60), save);
  }

  /// Saves now.
  void save() {
    _saving?.cancel();
    _saving = null;
    device.write(path, text);
    device.service!.hint(path, SyncOpKind.changed);
    live.settle();
  }

  /// Leaves the note, as switching to another does.
  Future<void> close() async {
    final left = live.close();
    if (_saving != null) save();
    await left;
  }
}
