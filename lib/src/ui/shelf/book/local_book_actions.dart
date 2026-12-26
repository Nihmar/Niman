import 'package:flutter/material.dart';
import 'package:niman/src/ui/strings.dart';

/// The buttons of a library book's page (#1524): **Open** — **Continue
/// reading** once the book is begun —, **Mark as read** or **Mark as
/// unread**, and, where there is room for them, **Read in incognito**, **Read
/// again from the start**, **Edit details…**, **Set cover…** and, last,
/// **Delete**.
///
/// Every button keeps its place and its size when its label changes. Until
/// the book is [ready] they are all there, disabled.
final class LocalBookActions extends StatelessWidget {
  /// The buttons of a book that is [reading], [read] or neither.
  ///
  /// [annotates] says the library annotates: without it there is no mark
  /// button. [hasPlace] says the book has a place to forget. On a [wide] page
  /// the buttons wrap in a row, **Read again** among them, and **Edit
  /// details…** and **Set cover…** unless [onEditDetails] and [onSetCover] are
  /// null; **Delete** ends them when [onDelete] is given. On a narrow one the
  /// mark and **Open** share the width and the menu has the rest.
  const new({
    required this.wide,
    required this.ready,
    required this.reading,
    required this.read,
    required this.annotates,
    required this.hasPlace,
    required this.onOpen,
    required this.onReadAgain,
    required this.onToggleRead,
    this.onReadIncognito,
    this.onEditDetails,
    this.onSetCover,
    this.rewriteBar,
    this.onDelete,
    super.key,
  });

  /// Whether the page is wide.
  final bool wide;

  /// Whether the book has been read; the buttons do nothing before.
  final bool ready;

  /// Whether the book is being read.
  final bool reading;

  /// Whether the book is read.
  final bool read;

  /// Whether the library annotates.
  final bool annotates;

  /// Whether the book has a place, or is read.
  final bool hasPlace;

  /// Opens the book in the reader.
  final VoidCallback onOpen;

  /// Opens the book at its start, its place forgotten.
  final VoidCallback onReadAgain;

  /// Opens the book in incognito; null where that is not offered.
  final VoidCallback? onReadIncognito;

  /// Marks the book read, or not read.
  final VoidCallback onToggleRead;

  /// Asks what the book is to say of itself; null when it cannot be changed.
  final VoidCallback? onEditDetails;

  /// Asks for a cover for the book; null when it cannot be given one.
  final VoidCallback? onSetCover;

  /// Why the book would not take either now: the two are greyed with it.
  final String? rewriteBar;

  /// Deletes the book; null where nothing can be deleted.
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final open = FilledButton(
      key: const Key('local-book-open'),
      onPressed: ready ? onOpen : null,
      child: _StableLabel(
        current: reading
            ? AppStrings.homeTileContinueReading
            : AppStrings.actionOpen,
        all: [AppStrings.actionOpen, AppStrings.homeTileContinueReading],
      ),
    );
    final mark = annotates
        ? OutlinedButton(
            key: const Key('local-book-mark-read'),
            onPressed: ready ? onToggleRead : null,
            child: _StableLabel(
              current: read
                  ? AppStrings.shelfMarkUnread
                  : AppStrings.shelfMarkRead,
              all: [AppStrings.shelfMarkRead, AppStrings.shelfMarkUnread],
            ),
          )
        : null;
    if (!wide) {
      return IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (mark != null) ...[
              Expanded(child: mark),
              const SizedBox(width: 12),
            ],
            Expanded(child: open),
          ],
        ),
      );
    }
    final edit = onEditDetails;
    final cover = onSetCover;
    final delete = onDelete;
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        open,
        ?mark,
        if (onReadIncognito case final read?)
          TextButton(
            key: const Key('local-book-incognito'),
            onPressed: ready ? read : null,
            child: Text(AppStrings.incognitoRead),
          ),
        // Before the book is read the button is there, disabled, so that it
        // is not what moves the others when the answer comes.
        if (hasPlace || !ready)
          TextButton(
            key: const Key('local-book-read-again'),
            onPressed: ready ? onReadAgain : null,
            child: Text(AppStrings.shelfReadAgain),
          ),
        if (edit != null)
          _rewrite('local-book-edit-details', AppStrings.epubDetailsMenu, edit),
        if (cover != null)
          _rewrite('local-book-set-cover', AppStrings.epubCoverMenu, cover),
        if (delete != null)
          TextButton(
            key: const Key('local-book-delete'),
            style: TextButton.styleFrom(
              foregroundColor: Theme.of(context).colorScheme.error,
            ),
            onPressed: ready ? delete : null,
            child: Text(AppStrings.actionDelete),
          ),
      ],
    );
  }

  Widget _rewrite(String key, String label, VoidCallback run) => Tooltip(
    message: rewriteBar ?? '',
    child: TextButton(
      key: Key(key),
      onPressed: ready && rewriteBar == null ? run : null,
      child: Text(label),
    ),
  );
}

// The longest of the labels a button may have takes its place all the time.
final class _StableLabel extends StatelessWidget {
  const new({required this.current, required this.all});

  final String current;
  final List<String> all;

  @override
  Widget build(BuildContext context) => Stack(
    alignment: Alignment.center,
    children: [
      for (final label in all)
        Visibility(
          visible: label == current,
          maintainSize: true,
          maintainAnimation: true,
          maintainState: true,
          child: Text(label, textAlign: TextAlign.center),
        ),
    ],
  );
}
