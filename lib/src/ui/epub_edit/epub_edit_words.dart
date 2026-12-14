/// What the chapter editor says about what cannot be edited or written
/// (#1535): the one place the engine's codes become words. The engine's own
/// sentences are English and for the log; none is shown.
library;

import 'package:niman/src/epub/edit/chapter_failure.dart';
import 'package:niman/src/epub/edit/chapter_lock.dart';
import 'package:niman/src/epub/edit/epub_edit_refusal.dart';
import 'package:niman/src/ui/strings.dart';

/// Why a whole book may not be edited, in words.
String epubRefusalWords(EpubEditRefusal refusal) => switch (refusal) {
  EpubEditRefusal.protected => AppStrings.epubEditProtected,
  EpubEditRefusal.signed => AppStrings.epubEditSigned,
  EpubEditRefusal.unsupportedZip => AppStrings.epubEditUnsupportedZip,
  EpubEditRefusal.notABook => AppStrings.epubEditNotABook,
  EpubEditRefusal.unreadable => AppStrings.epubEditUnreadable,
};

/// What makes a block or a chapter read-only, as a phrase.
String epubLockPhrase(ChapterLockReason reason) => switch (reason) {
  ChapterLockReason.bytes => AppStrings.epubLockBytes,
  ChapterLockReason.notXml => AppStrings.epubLockNotXml,
  ChapterLockReason.noBody => AppStrings.epubLockNoBody,
  ChapterLockReason.notTraced => AppStrings.epubLockNotTraced,
  ChapterLockReason.severalElements => AppStrings.epubLockSeveralElements,
  ChapterLockReason.mergedCells => AppStrings.epubLockMergedCells,
  ChapterLockReason.nestedTable => AppStrings.epubLockNestedTable,
  ChapterLockReason.unevenRows => AppStrings.epubLockUnevenRows,
  ChapterLockReason.svg => AppStrings.epubLockSvg,
  ChapterLockReason.mathml ||
  ChapterLockReason.formulaBlock => AppStrings.epubLockFormula,
  ChapterLockReason.foreignElement => AppStrings.epubLockForeign,
  ChapterLockReason.missingPicture => AppStrings.epubLockMissingPicture,
  ChapterLockReason.code => AppStrings.epubLockCode,
  ChapterLockReason.term => AppStrings.epubLockTerm,
  ChapterLockReason.callout ||
  ChapterLockReason.diagram => AppStrings.epubLockCallout,
  ChapterLockReason.textAfterList => AppStrings.epubLockTextAfterList,
  ChapterLockReason.frontMatter => AppStrings.epubLockFrontMatter,
  ChapterLockReason.htmlBlock => AppStrings.epubLockHtmlBlock,
  ChapterLockReason.linkDefinition => AppStrings.epubLockLinkDefinition,
  ChapterLockReason.columns => AppStrings.epubLockColumns,
  ChapterLockReason.appBlock => AppStrings.epubLockAppBlock,
  ChapterLockReason.contents => AppStrings.epubLockContents,
};

/// Why a block of a chapter cannot be edited, in words.
String epubLockWords(ChapterLock lock) =>
    AppStrings.epubEditLocked(epubLockPhrase(lock.reason));

/// Why a chapter cannot be edited at all, in words.
String epubChapterLockWords(ChapterLock lock) =>
    AppStrings.epubEditChapterLocked(epubLockPhrase(lock.reason));

/// Why a chapter could not be written, in words.
String epubFailureWords(ChapterWriteFailure failure) {
  final lock = failure.lock;
  return switch (failure.reason) {
    ChapterFailureReason.readOnly =>
      lock == null
          ? AppStrings.epubEditLocked(AppStrings.epubLockNotTraced)
          : epubLockWords(lock),
    ChapterFailureReason.notStorable => AppStrings.epubFailNotStorable(
      lock == null ? '' : epubLockPhrase(lock.reason),
    ),
    ChapterFailureReason.noteAdded => AppStrings.epubFailNoteAdded,
    ChapterFailureReason.noteStillCited => AppStrings.epubFailNoteStillCited,
    ChapterFailureReason.danglingNote => AppStrings.epubFailDanglingNote,
    ChapterFailureReason.tableColumns => AppStrings.epubFailTableColumns,
    ChapterFailureReason.tableAlignment => AppStrings.epubFailTableAlignment,
    ChapterFailureReason.taskBox => AppStrings.epubFailTaskBox,
    ChapterFailureReason.kindChange => AppStrings.epubFailKindChange,
    ChapterFailureReason.noPlace => AppStrings.epubFailNoPlace,
    ChapterFailureReason.formatting => AppStrings.epubFailFormatting,
    ChapterFailureReason.runsMerge => AppStrings.epubFailRunsMerge,
    ChapterFailureReason.itemShape => AppStrings.epubFailItemShape,
    ChapterFailureReason.emptyChapter => AppStrings.epubFailEmptyChapter,
    ChapterFailureReason.unreadable => AppStrings.epubFailUnreadable,
    ChapterFailureReason.mismatch => AppStrings.epubFailMismatch,
    ChapterFailureReason.malformed => AppStrings.epubFailMalformed,
  };
}
