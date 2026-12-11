/// Reading a note aloud (#1476): from the caret in the editor, from the top in
/// the read view, with the engine, the queue and the controls a book is read
/// with.
///
/// The voice reads the note as it stood when it was asked: a change to the
/// note stops the reading, since the lines it was following are gone.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:niman/src/core/language.dart';
import 'package:niman/src/frontmatter/note_language.dart';
import 'package:niman/src/markdown/render/range_highlight.dart';
import 'package:niman/src/markdown/source_buffer.dart';
import 'package:niman/src/reading/note_read_aloud_text.dart';
import 'package:niman/src/ui/epub_read_aloud_engine.dart';
import 'package:niman/src/ui/note_view_parts.dart';
import 'package:niman/src/ui/read_aloud_host.dart';
import 'package:path/path.dart' as p;

/// The reading aloud of the note a [NoteViewParts] holds.
final class NoteReadAloud extends ChangeNotifier {
  /// The reading aloud of the note [parts] holds, with the platform's engine
  /// unless [_engine] is given.
  new(this.parts, {this._engine});

  /// The note view's parts.
  final NoteViewParts parts;

  final ReadAloudEngine? _engine;

  ReadAloudHost? _host;
  SourceBuffer? _live;
  int _revision = 0;
  int _starts = 0;

  /// The engine notes are read with here; null where there is none.
  ReadAloudEngine? get engine => _engine ?? ReadAloudEngine.platform;

  /// Whether a reading is on: its controls take a place under the note.
  bool get active => _host?.active ?? false;

  /// The sentence spoken, as the read view marks it.
  List<BlockMark> get marks => _host?.marks ?? const [];

  /// Reads the note aloud: from the caret while the editor is on screen,
  /// from the top of the read view while that is.
  Future<void> start() async {
    final engine = this.engine;
    final live = parts.unifiedSurfaceBuffer;
    if (engine == null || live == null) return;
    final line = _startLine(live);
    final mine = ++_starts;
    _drop();
    _live = live;
    _revision = live.revision;
    final text = await NoteReadAloudText.of(live.snapshot());
    if (mine != _starts || !parts.mounted()) return;
    final title = p.basenameWithoutExtension(parts.view.path);
    final language = noteLanguage(parts.text.text) ?? AppLanguages.resolved.id;
    final count = text.partLines.length;
    final host = _host = ReadAloudHost(
      engine: engine,
      language: language,
      title: title,
      chapterLines: text.partLines,
      lineCount: text.lineCount,
      paragraphsOf: text.paragraphs,
      chapterTitle: (part) =>
          count == 1 ? title : '$title · ${part + 1}/$count',
      view: () => NoteViewParts.previewIn(parts.view)
          ? parts.readViewKey.currentState
          : null,
      onSpoken: _spoken,
    )..addListener(notifyListeners);
    if (!parts.context().mounted) return;
    await host.start(parts.context(), line);
    notifyListeners();
  }

  /// Where the voice starts: the caret's line in the editor, the top line of
  /// the read view in the preview.
  int _startLine(SourceBuffer live) {
    if (NoteViewParts.previewIn(parts.view)) {
      return parts.readViewKey.currentState?.topAnchor?.line ?? 0;
    }
    final surface = parts.session.surface;
    if (surface == null) return 0;
    final extent = surface.selection.extent.clamp(0, live.length);
    return live.lineOf(extent);
  }

  /// The voice reached [line]: a note that changed since is not the note it is
  /// reading.
  void _spoken(int line) {
    final live = _live;
    if (live != null && live.revision != _revision) _host?.reading?.stop();
  }

  void _drop() {
    _host
      ?..removeListener(notifyListeners)
      ..dispose();
    _host = null;
  }

  /// The player's controls, over the note's footer while a reading is on.
  Widget player() => ListenableBuilder(
    listenable: this,
    builder: (context, _) =>
        active ? _host!.bar(context) : const SizedBox.shrink(),
  );

  /// [read] with *Back to the voice* over it, once the reader has scrolled
  /// away from the voice.
  Widget around(Widget read) {
    final host = _host;
    return ReadAloudHost.over(
      read,
      away: host != null && host.active && host.away,
      onScrolled: () => host?.scrolledByHand(),
      onBack: () => host?.back(),
    );
  }

  @override
  void dispose() {
    _starts++;
    _drop();
    super.dispose();
  }
}
