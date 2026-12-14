/// An edited chapter back into its XHTML, block by block (#1534).
///
/// The chapter is never rewritten from its Markdown. A block the user did
/// not touch is not touched: its bytes stay. One whose words changed is
/// patched between its tags; one whose formatting changed has its inside
/// written again inside the same element; new blocks dress as the ones near
/// them; blocks taken out go, their `id`s to the next block.
///
/// Then the chapter written is converted again and compared with what was
/// edited. If it does not read back as edited, or is not well-formed, it is
/// not returned.
library;

import 'dart:typed_data';

import 'package:flutter/foundation.dart' show visibleForTesting;

import 'package:niman/src/epub/edit/chapter_changes.dart';
import 'package:niman/src/epub/edit/chapter_convert.dart';
import 'package:niman/src/epub/edit/chapter_failure.dart';
import 'package:niman/src/epub/edit/chapter_group.dart';
import 'package:niman/src/epub/edit/chapter_insertions.dart';
import 'package:niman/src/epub/edit/chapter_leaf_edit.dart';
import 'package:niman/src/epub/edit/chapter_lock.dart';
import 'package:niman/src/epub/edit/chapter_md.dart';
import 'package:niman/src/epub/edit/chapter_md_canon.dart';
import 'package:niman/src/epub/edit/chapter_removals.dart';
import 'package:niman/src/epub/edit/chapter_source.dart';
import 'package:niman/src/epub/edit/chapter_verify.dart';
import 'package:niman/src/epub/edit/chapter_write_context.dart';
import 'package:niman/src/epub/edit/chapter_write_shapes.dart';
import 'package:niman/src/markdown/inline/link_references.dart';
import 'package:xml/xml.dart';

/// A chapter written back.
final class ChapterWriteBack {
  /// A write-back.
  const new({
    required this.xhtml,
    required this.bytes,
    required this.markdown,
    required this.changes,
    this.usedSource = false,
    this.fellBack = false,
  });

  /// The new XHTML.
  final String xhtml;

  /// The new bytes, as the chapter's file is encoded.
  final Uint8List bytes;

  /// The new XHTML as Markdown: what the chapter reads as now.
  final String markdown;

  /// What changed, block by block.
  final List<ChapterChange> changes;

  /// Whether blocks that became more or fewer, or rows that moved, were
  /// written from their own source.
  final bool usedSource;

  /// Whether writing them from their own source did not come out well, and
  /// the chapter was written from the Markdown for them instead.
  final bool fellBack;

  /// This write-back, as the one that took the way round.
  ChapterWriteBack afterFallback() => ChapterWriteBack(
    xhtml: xhtml,
    bytes: bytes,
    markdown: markdown,
    changes: changes,
    fellBack: true,
  );

  /// Whether anything changed.
  bool get changed => changes.isNotEmpty;
}

/// [source] with the Markdown [edited] made its text.
///
/// Throws [ChapterWriteFailure] naming the block that cannot be written,
/// and why, when the edit would need more than a chapter can do, or would
/// not read back as it was written.
ChapterWriteBack writeBackChapter(
  EpubChapterSource source,
  String edited, {
  @visibleForTesting bool sourceFails = false,
}) {
  try {
    return _write(source, edited, fromSource: true, sourceFails: sourceFails);
  } on ChapterWriteFailure catch (failure) {
    // Blocks written from their own source that do not come out well: written
    // from the Markdown, as the others are, loses a class and refuses
    // nothing.
    if (!_sourceMayHaveFailed(failure)) rethrow;
    final back = _write(source, edited, fromSource: false, sourceFails: false);
    return back.afterFallback();
  }
}

bool _sourceMayHaveFailed(ChapterWriteFailure failure) =>
    failure.reason == ChapterFailureReason.malformed ||
    failure.reason == ChapterFailureReason.mismatch ||
    failure.reason == ChapterFailureReason.unreadable;

ChapterWriteBack _write(
  EpubChapterSource source,
  String edited, {
  required bool fromSource,
  required bool sourceFails,
}) {
  final text = edited.replaceAll('\r\n', '\n');
  if (text == source.markdown) {
    return ChapterWriteBack(
      xhtml: source.xhtml,
      bytes: source.bytes,
      markdown: source.markdown,
      changes: const <ChapterChange>[],
    );
  }
  if (!source.editable) {
    throw ChapterWriteFailure(
      ChapterFailureReason.readOnly,
      -1,
      '',
      'the chapter is read-only: ${source.lock}',
      lock: source.lock,
    );
  }
  final doc = MdDoc(text);
  if (!doc.leaves.any((l) => l.kind != MdKind.note && l.kind != MdKind.rule)) {
    throw const ChapterWriteFailure(
      ChapterFailureReason.emptyChapter,
      -1,
      '',
      'the edit leaves the chapter with no text; chapters are not removed',
    );
  }
  final c = WriteContext(
    source,
    doc,
    fromSource: fromSource,
    sourceFails: sourceFails,
  );
  findGroups(c);
  _checkReferences(c);
  _pairs(c);
  final removals = planRemovals(c);
  planInsertions(c);
  removals();
  planBoxes(c);
  for (final MapEntry(key: n, value: o) in c.pairing.movedFromOld.entries) {
    c.note(ChapterChangeKind.moved, from: o, to: n);
  }
  if (c.splices.isEmpty) {
    // The Markdown is written otherwise, and says what it said.
    return ChapterWriteBack(
      xhtml: source.xhtml,
      bytes: source.bytes,
      markdown: source.markdown,
      changes: const <ChapterChange>[],
    );
  }
  final xhtml = c.splices.applyTo(source.xhtml);
  try {
    XmlDocument.parse(
      xhtml,
      entityMapping: const XmlDefaultEntityMapping.html5(),
    );
  } on XmlException catch (error) {
    throw ChapterWriteFailure(
      ChapterFailureReason.malformed,
      -1,
      '',
      'the chapter written is not well-formed: ${error.message}',
    );
  }
  final written = chapterConverter(source.pictureInBook)
      .convert(xhtml, xhtml: true)
      .markdown;
  final mismatch = firstMismatch(c.edited, MdDoc(written), c.formulas);
  if (mismatch != null) {
    throw c.fail(ChapterFailureReason.mismatch, mismatch.line, mismatch.detail);
  }
  return ChapterWriteBack(
    xhtml: xhtml,
    bytes: source.encoding.encode(xhtml),
    markdown: written,
    changes: c.changes,
    usedSource: c.usedSource,
  );
}

/// A reference to a note the Markdown does not define would be written as
/// the characters it is: the note was taken out while it is cited, or the
/// reference is one the user typed.
void _checkReferences(WriteContext c) {
  final code = RegExp('`[^`]*`');
  final reference = RegExp(r'(?<!\\)\[\^([^\]\s]+)\]');
  void check(String text, int line) {
    if (!text.contains('[^')) return;
    for (final match in reference.allMatches(text.replaceAll(code, ''))) {
      final label = LinkReferences.normalize(match[1]!);
      if (c.edited.notes.containsKey(label)) continue;
      final cited = c.old.notes.containsKey(label);
      throw c.fail(
        cited
            ? ChapterFailureReason.noteStillCited
            : ChapterFailureReason.danglingNote,
        line,
        cited
            ? 'the note ${match[1]} is taken out while it is still cited: '
                  'take the reference out too'
            : 'there is no note ${match[1]}',
      );
    }
  }

  for (final leaf in c.edited.leaves) {
    switch (leaf.kind) {
      case MdKind.paragraph || MdKind.heading || MdKind.item || MdKind.note:
        check(leaf.text, leaf.line);
      case MdKind.table:
        for (final row in leaf.rows) {
          for (final cell in row) {
            check(cell, leaf.line);
          }
        }
      case MdKind.code || MdKind.rule || MdKind.opaque:
        break;
    }
  }
}

/// The leaves that are in both, the ones that differ made the same.
void _pairs(WriteContext c) {
  for (final n in c.edited.leaves) {
    final o = c.pairing.oldOfNew[n];
    if (o == null) continue;
    final group = c.pairing.groupOfNew[n];
    if (group != null) {
      // Blocks that became more or fewer: written from their own source.
      final kind = editGroup(c, group);
      c.note(kind, from: o, to: n);
      for (final m in group.news) {
        if (m != n) c.note(ChapterChangeKind.added, to: m);
      }
      continue;
    }
    if (rawKey(o) == rawKey(n) && !o.text.contains('[^')) continue;
    final was = c.oldReading.shape(o);
    final now = c.newReading.shape(n);
    if (was == now) continue;
    final site = o.site;
    if (o.lock != null || site == null) {
      throw c.fail(
        ChapterFailureReason.readOnly,
        n.line,
        'the block is read-only: ${o.lock}',
        lock: o.lock ?? const ChapterLock(ChapterLockReason.notTraced),
      );
    }
    final kind = editLeaf(c, o, n, site);
    c.note(kind, from: o, to: n);
  }
}
