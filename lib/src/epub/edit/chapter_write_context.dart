/// What one write-back works with (#1534): the chapter, the edited text, what
/// is which, and the edits made so far.
library;

import 'package:niman/src/epub/edit/chapter_atoms.dart';
import 'package:niman/src/epub/edit/chapter_changes.dart';
import 'package:niman/src/epub/edit/chapter_failure.dart';
import 'package:niman/src/epub/edit/chapter_lock.dart';
import 'package:niman/src/epub/edit/chapter_markup.dart';
import 'package:niman/src/epub/edit/chapter_md.dart';
import 'package:niman/src/epub/edit/chapter_md_canon.dart';
import 'package:niman/src/epub/edit/chapter_old_inline.dart';
import 'package:niman/src/epub/edit/chapter_pairing.dart';
import 'package:niman/src/epub/edit/chapter_source.dart';
import 'package:niman/src/epub/edit/chapter_splice.dart';
import 'package:niman/src/markdown/inline/link_references.dart';

/// The state of one write-back.
final class WriteContext {
  /// A write-back of [edited] into [source].
  new(this.source, this.edited)
    : old = source.document,
      markup = source.markup!,
      newline = _newlineOf(source.xhtml) {
    final notes = source.notes!;
    reader = OldInlineReader(markup, notes, source.pictureInBook);
    atoms = AtomBank(markup, notes, source.pictureInBook);
    formulas = {for (final element in markup.elements) ?mathKey(element)};
    pairing = pairDocuments(
      old,
      edited,
      MdReading.shape(old, formulas: formulas),
      MdReading.shape(edited, formulas: formulas),
    );
    oldReading = MdReading(old, _oldNoteKey, formulas: formulas);
    newReading = MdReading(edited, _newNoteKey, formulas: formulas);
  }

  /// The chapter.
  final EpubChapterSource source;

  /// The chapter's Markdown.
  final MdDoc old;

  /// The edited Markdown.
  final MdDoc edited;

  /// The XHTML as a tree.
  final XDoc markup;

  /// The line ending the chapter writes.
  final String newline;

  /// Reads blocks of the XHTML.
  late final OldInlineReader reader;

  /// Writes what is not a character.
  late final AtomBank atoms;

  /// The keys of the formulas the chapter draws.
  late final Set<String> formulas;

  /// What is which.
  late final Pairing pairing;

  /// The chapter's Markdown, read by its own notes.
  late final MdReading oldReading;

  /// The edited Markdown, its notes named by the notes they are in the
  /// chapter.
  late final MdReading newReading;

  /// The edits.
  final Splices splices = Splices();

  /// What the edits change.
  final List<ChapterChange> changes = <ChapterChange>[];

  /// The text of the chapter.
  String get text => source.xhtml;

  String _oldNoteKey(String label) {
    final leaf = old.notes[LinkReferences.normalize(label)];
    final id = leaf?.site?.element?.id;
    return 'note:${id ?? 'old:$label'}';
  }

  String _newNoteKey(String label) {
    final leaf = edited.notes[LinkReferences.normalize(label)];
    final mate = leaf == null ? null : pairing.oldOfNew[leaf];
    final id = mate?.site?.element?.id;
    return id == null || id.isEmpty ? 'note:new:$label' : 'note:$id';
  }

  /// A failure about the block of the edited Markdown at [line].
  ChapterWriteFailure fail(
    ChapterFailureReason reason,
    int line,
    String detail, {
    ChapterLock? lock,
  }) => ChapterWriteFailure(
    reason,
    line,
    line >= 0 && line < edited.lines.length
        ? excerptOf(edited.lines[line])
        : '',
    detail,
    lock: lock,
  );

  /// The white space the line [offset] is on starts with, when nothing else
  /// is before [offset] there; empty otherwise.
  String indentAt(int offset) {
    final lineStart = text.lastIndexOf('\n', offset - 1) + 1;
    final before = text.substring(lineStart, offset);
    return before.trim().isEmpty ? before : '';
  }

  /// Notes a change.
  void note(
    ChapterChangeKind kind, {
    MdLeaf? from,
    MdLeaf? to,
    int insertLine = 0,
  }) {
    changes.add(
      ChapterChange(
        kind: kind,
        oldText: from == null ? '' : old.linesText(from.line, _last(from)),
        newText: to == null ? '' : edited.linesText(to.line, _last(to)),
        line: to?.line ?? insertLine,
        oldFirstLine: from?.line ?? -1,
        oldLastLine: from == null ? -1 : _last(from),
        newFirstLine: to?.line ?? insertLine,
        newLastLine: to == null ? insertLine : _last(to),
      ),
    );
  }

  static int _last(MdLeaf leaf) =>
      leaf.lastLine < leaf.line ? leaf.line : leaf.lastLine;

  static String _newlineOf(String text) {
    final crlf = '\r\n'.allMatches(text).length;
    final all = '\n'.allMatches(text).length;
    return crlf * 2 > all ? '\r\n' : '\n';
  }
}
