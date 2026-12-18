/// One chapter being edited (#1535): its text in a buffer the editor draws,
/// the lines it may not change, the words it changed, and its undo history.
library;

import 'package:niman/src/epub/edit/chapter_lock.dart';
import 'package:niman/src/epub/editing/changed_paragraphs.dart';
import 'package:niman/src/epub/editing/chapter_load.dart';
import 'package:niman/src/epub/editing/chapter_marks.dart';
import 'package:niman/src/epub/editing/locked_lines.dart';
import 'package:niman/src/markdown/edit/edit_history.dart';
import 'package:niman/src/markdown/source_buffer.dart';
import 'package:niman/src/markdown/source_edit.dart';
import 'package:niman/src/markdown/surface_controller.dart';

/// A chapter in the editor.
final class ChapterEditing {
  /// Opens [chapter] for editing, its text [edited] when a draft has it.
  ///
  /// [caret] is the offset the caret starts at. [onEdited] is told of every
  /// edit, and [onRefused] of every edit the chapter's locked lines keep from
  /// being made.
  factory open({
    required ChapterToEdit chapter,
    String? edited,
    List<String> unplaced = const [],
    int caret = 0,
    void Function(SourceEdit edit)? onEdited,
    void Function(ChapterLock lock)? onRefused,
  }) {
    final original = chapter.markdown;
    var text = edited ?? original;
    var origin = edited == null
        ? null
        : ChapterMarks.originsOf(original, edited);
    var buffer = SourceBuffer.fromText(text);
    var stretches = _stretches(chapter, buffer, origin);
    if (stretches == null) {
      // A draft that lost a locked block is not the chapter: it is not used.
      text = original;
      origin = null;
      buffer = SourceBuffer.fromText(text);
      stretches = _stretches(chapter, buffer, null)!;
    }
    final lock = chapter.lock;
    final guard = lock != null
        ? LockedLines.whole(
            lineCount: buffer.lineCount,
            lock: lock,
            onRefused: onRefused,
          )
        : LockedLines(
            blocks: stretches,
            isBlank: (line) => buffer.lineAt(line).trim().isEmpty,
            lineCount: buffer.lineCount,
            onRefused: onRefused,
          );
    final marks = ChapterMarks(
      original: original.split('\n'),
      buffer: buffer,
      origin: origin,
    );
    guard.onApplied = (edit) {
      marks.edited(edit);
      onEdited?.call(edit);
    };
    buffer.guard = guard;
    return ChapterEditing._(
      chapter,
      buffer,
      guard,
      marks,
      MarkdownSurfaceController(buffer, caret: caret),
      unplaced: [...unplaced],
      restored: edited != null && text != original,
    );
  }

  const new _(
    this.chapter,
    this.buffer,
    this.guard,
    this.marks,
    this.surface, {
    required this.unplaced,
    required this.restored,
  });

  /// The chapter as it was read.
  final ChapterToEdit chapter;

  /// Its text, being edited.
  final SourceBuffer buffer;

  /// The lines it may not change.
  final LockedLines guard;

  /// The words changed.
  final ChapterMarks marks;

  /// What the editor shows and the toolbar drives.
  final MarkdownSurfaceController surface;

  /// Whether the text came from a draft.
  final bool restored;

  /// The user's paragraphs a changed book had no place for, kept until they
  /// are put where they belong or dismissed.
  final List<String> unplaced;

  /// The undo history.
  EditHistory get history => surface.history;

  /// The line of the chapter as the book has it that [line] of the text
  /// stands at: where the reader goes when the editing is left.
  int readerLine(int line) => marks.originOf(line);

  /// The line of the text where [line] of the chapter as the book has it
  /// stands: where the editing opens from the reader.
  int lineOfReader(int line) => marks.lineFrom(line);

  /// The chapter's text now.
  String get text => buffer.text;

  /// Whether the text is not the chapter's as it was.
  bool get isChanged => text != chapter.markdown;

  /// The words of line [line] changed since the chapter was read, local.
  List<(int, int)> changedIn(int line) => marks.changedIn(line);

  /// The paragraphs changed since the chapter was read, as the text is now.
  ChangedParagraphs get changes => ChangedParagraphs(
    lineCount: buffer.lineCount,
    lineAt: buffer.lineAt,
    isChanged: marks.isChangedLine,
  );

  /// Why line [line] is locked.
  ChapterLock? lockOf(int line) => guard.lockOf(line);

  /// Whether [line] opens a locked block.
  bool opensLock(int line) => guard.opensBlock(line);

  /// The lines the chapter's locked blocks stand on in [buffer], or null when
  /// [origin] (which original line each line came from) cannot place one.
  static List<LockedStretch>? _stretches(
    ChapterToEdit chapter,
    SourceBuffer buffer,
    List<int>? origin,
  ) {
    final locked = [
      for (final block in chapter.blocks)
        if (block.lock != null) block,
    ];
    if (origin == null) {
      return [
        for (final block in locked)
          (first: block.firstLine, last: block.lastLine, lock: block.lock!),
      ];
    }
    final now = <int, int>{};
    for (var line = 0; line < origin.length; line++) {
      if (origin[line] >= 0) now[origin[line]] = line;
    }
    final out = <LockedStretch>[];
    final lines = chapter.markdown.split('\n');
    for (final block in locked) {
      final first = now[block.firstLine];
      final last = now[block.lastLine];
      if (first == null ||
          last == null ||
          last - first != block.lastLine - block.firstLine) {
        return null;
      }
      for (var i = 0; i <= block.lastLine - block.firstLine; i++) {
        if (buffer.lineAt(first + i) != lines[block.firstLine + i]) return null;
      }
      out.add((first: first, last: last, lock: block.lock!));
    }
    return out;
  }
}
