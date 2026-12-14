/// What the chapter editor says about what cannot be edited (#1535): the one
/// place a reason of the engine becomes words.
library;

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

/// Why a block of a chapter cannot be edited, in words: [reason] is the
/// engine's, a short English phrase that is shown as it is.
String epubLockWords(String reason) => AppStrings.epubEditLocked(reason);

/// Why a chapter cannot be edited at all, in words.
String epubChapterLockWords(String reason) =>
    AppStrings.epubEditChapterLocked(reason);
