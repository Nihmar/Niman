/// Showing the review and saving (#1535): a page on a phone, a dialog on a
/// desktop, and what the writer chose in it.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:niman/src/epub/editing/epub_edit_saver.dart';
import 'package:niman/src/epub/editing/epub_edit_session.dart';
import 'package:niman/src/ui/epub_edit/epub_review_controller.dart';
import 'package:niman/src/ui/epub_edit/epub_review_view.dart';
import 'package:niman/src/ui/strings.dart';

/// What the writer did in the review.
sealed class EpubReviewOutcome {
  const new();
}

/// Went back to the editor.
final class EpubReviewBack extends EpubReviewOutcome {
  /// Back.
  const new();
}

/// Went to a paragraph that cannot be written.
final class EpubReviewGoTo extends EpubReviewOutcome {
  /// To [line] of [file].
  const new(this.file, this.line);

  /// The chapter.
  final String file;

  /// The line of its text.
  final int line;
}

/// Threw every change away.
final class EpubReviewDiscarded extends EpubReviewOutcome {
  /// Discarded.
  const new();
}

/// Saved the book.
final class EpubReviewSaved extends EpubReviewOutcome {
  /// Saved, with what the save came to.
  const new(this.result);

  /// The save.
  final EpubSaved result;
}

/// The book changed on disk meanwhile: the draft is to be applied to its
/// new text.
final class EpubReviewChangedOnDisk extends EpubReviewOutcome {
  /// The book changed.
  const new();
}

/// Shows the review of [session]'s edits and answers what the writer did.
Future<EpubReviewOutcome> showEpubReview(
  BuildContext context, {
  required EpubEditSession session,
  required EpubSaveSeams seams,
  required String bookTitle,
  required String Function(String file) titleOf,
  required bool wide,
}) async {
  final controller = EpubReviewController(session: session, seams: seams);
  unawaited(controller.load());
  try {
    final outcome = await (wide
        ? showDialog<EpubReviewOutcome>(
            context: context,
            barrierDismissible: false,
            builder: (context) => Dialog(
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: 680,
                  maxHeight: 760,
                ),
                child: _Review(
                  controller: controller,
                  bookTitle: bookTitle,
                  titleOf: titleOf,
                  wide: true,
                ),
              ),
            ),
          )
        : Navigator.of(context).push<EpubReviewOutcome>(
            MaterialPageRoute<EpubReviewOutcome>(
              fullscreenDialog: true,
              builder: (context) => Scaffold(
                body: SafeArea(
                  child: _Review(
                    controller: controller,
                    bookTitle: bookTitle,
                    titleOf: titleOf,
                    wide: false,
                  ),
                ),
              ),
            ),
          ));
    return outcome ?? const EpubReviewBack();
  } finally {
    controller.dispose();
  }
}

/// The review with its buttons wired.
final class _Review extends StatelessWidget {
  const new({
    required this.controller,
    required this.bookTitle,
    required this.titleOf,
    required this.wide,
  });

  final EpubReviewController controller;
  final String bookTitle;
  final String Function(String file) titleOf;
  final bool wide;

  Future<void> _save(BuildContext context) async {
    final result = await controller.save();
    if (!context.mounted) return;
    switch (result) {
      case EpubSaved():
        Navigator.of(context).pop(EpubReviewSaved(result));
      case EpubSaveFailed(problem: EpubSaveProblem.changedOnDisk):
        Navigator.of(context).pop(const EpubReviewChangedOnDisk());
      case _:
        break;
    }
  }

  Future<void> _discard(BuildContext context) async {
    final sure = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(AppStrings.epubEditDiscardTitle),
        content: Text(AppStrings.epubEditDiscardBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(AppStrings.actionCancel),
          ),
          TextButton(
            key: const Key('review-discard-confirm'),
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(AppStrings.epubEditDiscard),
          ),
        ],
      ),
    );
    if (!(sure ?? false) || !context.mounted) return;
    await controller.session.discard();
    if (context.mounted) {
      Navigator.of(context).pop(const EpubReviewDiscarded());
    }
  }

  bool get _saving => controller.phase == EpubReviewPhase.saving;

  // The review cannot be left while it saves: the book is being written, and
  // what ends the save has to find the page it was started from.
  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: controller,
    builder: (context, _) => PopScope(
      canPop: !_saving,
      child: EpubReviewView(
        controller: controller,
        bookTitle: bookTitle,
        titleOf: titleOf,
        wide: wide,
        onClose: () {
          if (!_saving) {
            Navigator.of(context).pop(const EpubReviewBack());
          }
        },
        onGoTo: (file, line) {
          if (!_saving) {
            Navigator.of(context).pop(EpubReviewGoTo(file, line));
          }
        },
        onDiscardAll: () {
          if (!_saving) unawaited(_discard(context));
        },
        onSave: () => unawaited(_save(context)),
      ),
    ),
  );
}
