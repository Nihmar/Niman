/// What one write-back works with (#1534): the chapter, the edited text, what
/// is which, and the edits made so far.
library;

import 'package:niman/src/epub/edit/chapter_atoms.dart';
import 'package:niman/src/epub/edit/chapter_changes.dart';
import 'package:niman/src/epub/edit/chapter_dress.dart';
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
  new(
    this.source,
    this.edited, {
    this.fromSource = true,
    this.sourceFails = false,
  }) : old = source.document,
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

  /// Whether blocks that became more or fewer, and rows that moved, are
  /// written from their own source; else from the Markdown.
  final bool fromSource;

  /// For a test: the blocks written from their own source come out wrong.
  final bool sourceFails;

  /// Whether the write-back used the source of blocks that became more or
  /// fewer, or of rows that moved.
  bool usedSource = false;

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

  /// What the paragraphs the editor added are dressed in.
  late final DressBook dress = DressBook(this);

  /// The blocks of the chapter that stand in an element that holds nothing
  /// else — the contents list, a definition list, a figure — by that
  /// element, in order.
  late final Map<XEl, List<MdLeaf>> strictGroups = () {
    final out = <XEl, List<MdLeaf>>{};
    for (final leaf in old.leaves) {
      final site = leaf.site;
      if (site == null) continue;
      final up = site.nav ?? site.element?.parent ?? site.container;
      if (up != null &&
          (up.local == 'nav' || up.local == 'dl' || up.local == 'figure')) {
        (out[up] ??= <MdLeaf>[]).add(leaf);
      }
    }
    return out;
  }();

  /// The edits.
  Splices splices = Splices();

  /// The ids of the source a block that moved carries with it: they are not
  /// left behind as anchors.
  final Set<String> carried = <String>{};

  /// Every element with an `id`, in order.
  late final List<XEl> named = [
    for (final e in markup.elements)
      if (e.id.isNotEmpty) e,
  ];

  /// The ids in `[start, end)`, which are taken along with the source there.
  void carryIds(int start, int end) {
    var lo = 0;
    var hi = named.length;
    while (lo < hi) {
      final mid = (lo + hi) >> 1;
      if (named[mid].start < start) {
        lo = mid + 1;
      } else {
        hi = mid;
      }
    }
    for (var i = lo; i < named.length && named[i].start < end; i++) {
      if (named[i].end <= end) carried.add(named[i].id);
    }
  }

  /// The text of `[start, end)` of the chapter with the edits [edit] makes
  /// to it, which are not made to the chapter: for source that goes
  /// elsewhere.
  String madeWithin(int start, int end, void Function() edit) {
    final saved = splices;
    splices = Splices();
    try {
      edit();
      return splices.applyWithin(text, start, end);
    } finally {
      splices = saved;
    }
  }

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

  /// The line of the edited Markdown after which the block [leaf] of the
  /// chapter stood: after the block before it that stayed.
  int lineAfter(MdLeaf leaf) {
    final leaves = old.leaves;
    for (var i = leaves.indexOf(leaf) - 1; i >= 0; i--) {
      final mate = pairing.newOfOld[leaves[i]];
      if (mate != null) {
        return (mate.lastLine < mate.line ? mate.line : mate.lastLine) + 2;
      }
    }
    return 0;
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
        fromLine: kind == ChapterChangeKind.moved && from != null
            ? lineAfter(from)
            : -1,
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
