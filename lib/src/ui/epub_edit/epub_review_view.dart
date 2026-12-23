/// The review before a save (#1535), as a phone's page or a desktop's dialog:
/// every change of the book, paragraph by paragraph, each undoable; what it
/// does to the notes; what happens to the book as it was; and the buttons.
library;

import 'package:flutter/material.dart';
import 'package:niman/src/epub/editing/epub_edit_saver.dart';
import 'package:niman/src/sync/sync_transfer_line.dart' show formatBytes;
import 'package:niman/src/ui/epub_edit/epub_review_controller.dart';
import 'package:niman/src/ui/epub_edit/epub_review_rows.dart';
import 'package:niman/src/ui/strings.dart';

/// What a failed save says, in words.
String epubSaveProblemWords(EpubSaveProblem problem) => switch (problem) {
  EpubSaveProblem.changedOnDisk => AppStrings.epubSaveChanged,
  EpubSaveProblem.unverified => AppStrings.epubSaveUnverified,
  EpubSaveProblem.refused => AppStrings.epubSaveRefused,
  EpubSaveProblem.unwritable => AppStrings.epubSaveUnwritable,
  EpubSaveProblem.stale => AppStrings.epubSaveStale,
  EpubSaveProblem.unexpected => AppStrings.epubSaveUnexpected,
};

/// The review of [controller]'s edits of the book called [bookTitle].
final class EpubReviewView extends StatelessWidget {
  /// The review; [wide] is a dialog with a Keep writing button, else a page.
  const new({
    required this.controller,
    required this.bookTitle,
    required this.titleOf,
    required this.onGoTo,
    required this.onDiscardAll,
    required this.onSave,
    required this.onClose,
    this.wide = false,
    super.key,
  });

  /// The review.
  final EpubReviewController controller;

  /// The book's name.
  final String bookTitle;

  /// A chapter's name by its file in the zip.
  final String Function(String file) titleOf;

  /// Goes to a paragraph of a chapter: the file and the line.
  final void Function(String file, int line) onGoTo;

  /// Throws every change away.
  final VoidCallback onDiscardAll;

  /// Saves.
  final VoidCallback onSave;

  /// Goes back to the editor.
  final VoidCallback onClose;

  /// Whether it is a desktop's dialog.
  final bool wide;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: controller,
    builder: (context, _) => LayoutBuilder(
      builder: (context, box) => Column(
        children: [
          _header(context),
          Expanded(child: _body(context)),
          if (controller.phase != EpubReviewPhase.broken)
            _footer(context, box.maxHeight * 0.4),
        ],
      ),
    ),
  );

  Widget _header(BuildContext context) {
    final theme = Theme.of(context);
    final count = controller.changeCount;
    final title = wide
        ? AppStrings.epubReviewTitleIn(count, bookTitle)
        : AppStrings.epubEditChanged(count);
    return Padding(
      padding: EdgeInsets.fromLTRB(wide ? 24 : 4, wide ? 20 : 8, 16, 8),
      child: Row(
        children: [
          if (!wide)
            IconButton(
              key: const Key('review-back'),
              tooltip: AppStrings.epubReviewKeepWriting,
              icon: const Icon(Icons.arrow_back),
              onPressed: controller.phase == EpubReviewPhase.saving
                  ? null
                  : onClose,
            ),
          Expanded(
            child: Text(
              controller.phase == EpubReviewPhase.working ? '' : title,
              key: const Key('review-title'),
              style: theme.textTheme.titleLarge,
            ),
          ),
        ],
      ),
    );
  }

  Widget _body(BuildContext context) {
    switch (controller.phase) {
      case EpubReviewPhase.working:
        return Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const CircularProgressIndicator(key: Key('review-working')),
              const SizedBox(height: 16),
              Text(AppStrings.epubReviewWorking),
            ],
          ),
        );
      case EpubReviewPhase.broken:
        return Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(AppStrings.epubReviewBroken),
                const SizedBox(height: 8),
                Text(AppStrings.epubReviewBrokenChanged),
                const SizedBox(height: 16),
                TextButton(
                  key: const Key('review-keep-writing'),
                  onPressed: onClose,
                  child: Text(AppStrings.epubReviewKeepWriting),
                ),
              ],
            ),
          ),
        );
      case EpubReviewPhase.ready ||
          EpubReviewPhase.saving ||
          EpubReviewPhase.saved:
        final rows = controller.rows;
        if (rows.isEmpty) {
          return Center(child: Text(AppStrings.epubReviewEmpty));
        }
        return ListView.builder(
          key: const Key('review-list'),
          itemCount: rows.length,
          itemBuilder: (context, i) => EpubReviewRowView(
            row: rows[i],
            controller: controller,
            titleOf: titleOf,
            onGoTo: onGoTo,
          ),
        );
    }
  }

  /// What the save does besides the text, no taller than [most] — it scrolls,
  /// on a phone on its side — and the buttons, always in sight.
  Widget _footer(BuildContext context, double most) {
    final theme = Theme.of(context);
    final plan = controller.plan;
    final saving = controller.phase == EpubReviewPhase.saving;
    final result = controller.result;
    final counts = plan?.changing;
    final lines = <String>[
      if (counts != null && counts.highlights > 0)
        AppStrings.epubReviewHighlights(counts.highlights),
      if (counts != null && counts.annotations > 0)
        AppStrings.epubReviewAnnotations(counts.annotations),
      if (counts != null && counts.bookmarks > 0)
        AppStrings.epubReviewBookmarks(counts.bookmarks),
      if (counts != null && counts.links > 0)
        AppStrings.epubReviewLinks(counts.links),
      if (plan != null && plan.quotesKept > 0)
        AppStrings.epubReviewQuotesKept(plan.quotesKept),
      if (plan != null && plan.unread.isNotEmpty)
        AppStrings.epubReviewUnread(plan.unread.length),
    ];
    final lost = plan?.lost ?? const [];
    final style = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    return Material(
      color: theme.colorScheme.surfaceContainerLow,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ConstrainedBox(
              constraints: BoxConstraints(maxHeight: most),
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (final line in lines) Text(line, style: style),
                    if (lost.isNotEmpty) ...[
                      Text(
                        AppStrings.epubReviewLost(lost.length),
                        key: const Key('review-lost'),
                        style: style,
                      ),
                      for (final passage in lost.take(5))
                        Padding(
                          padding: const EdgeInsets.only(left: 12),
                          child: Text(
                            AppStrings.epubReviewLostItem(
                              passage.note,
                              passage.quote,
                            ),
                            style: style,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                    ],
                    const SizedBox(height: 8),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          controller.trashOn
                              ? Icons.delete_outline
                              : Icons.warning_amber_outlined,
                          size: 18,
                          color: controller.trashOn
                              ? theme.colorScheme.onSurfaceVariant
                              : theme.colorScheme.error,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            [
                              if (controller.trashOn)
                                AppStrings.epubReviewTrash
                              else
                                AppStrings.epubReviewNoTrash,
                              if (controller.syncs && controller.size != null)
                                AppStrings.epubReviewSyncSize(
                                  formatBytes(controller.size!),
                                ),
                            ].join(' '),
                            key: const Key('review-trash'),
                            style: style,
                          ),
                        ),
                      ],
                    ),
                    if (!controller.trashOn)
                      CheckboxListTile(
                        key: const Key('review-no-way-back'),
                        dense: true,
                        contentPadding: EdgeInsets.zero,
                        controlAffinity: ListTileControlAffinity.leading,
                        title: Text(AppStrings.epubReviewNoTrashConfirm),
                        value: controller.noWayBackConfirmed,
                        onChanged: saving
                            ? null
                            : (value) => controller.noWayBackConfirmed =
                                  value ?? false,
                      ),
                    if (result is EpubSaveFailed)
                      Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Text(
                          epubSaveProblemWords(result.problem),
                          key: const Key('review-save-failed'),
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.error,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            if (saving)
              const LinearProgressIndicator(key: Key('review-saving')),
            Wrap(
              alignment: WrapAlignment.end,
              spacing: 8,
              runSpacing: 8,
              children: [
                TextButton(
                  key: const Key('review-discard'),
                  onPressed: saving ? null : onDiscardAll,
                  child: Text(AppStrings.epubReviewDiscardAll),
                ),
                if (wide)
                  OutlinedButton(
                    key: const Key('review-keep-writing'),
                    onPressed: saving ? null : onClose,
                    child: Text(AppStrings.epubReviewKeepWriting),
                  ),
                FilledButton(
                  key: const Key('review-save'),
                  onPressed: controller.canSave && !saving ? onSave : null,
                  child: Text(
                    saving ? AppStrings.epubSaving : AppStrings.epubReviewSave,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
