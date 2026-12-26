/// The menu of a book of the Shelf, and of the books selected: one list of
/// entries, in the sheet a thumb gets and in the menu at the pointer.
library;

import 'package:flutter/material.dart';
import 'package:niman/src/ui/action_sheet.dart';
import 'package:niman/src/ui/pointer_density.dart';
import 'package:niman/src/ui/reader_incognito.dart';
import 'package:niman/src/ui/shelf/book/local_book_stars.dart';
import 'package:niman/src/ui/strings.dart';

/// What is asked of a book, or of the books selected.
enum ShelfBookAction {
  /// Opens it in its reader.
  open,

  /// Opens it in incognito.
  incognito,

  /// Opens its page.
  details,

  /// Gives it stars, or takes them away.
  rate,

  /// Says it was read today.
  markRead,

  /// Says it was not read.
  markUnread,

  /// Puts a copy of it somewhere else.
  save,

  /// Asks what it is to say of itself, and writes it into it.
  edit,

  /// Asks for a picture and writes it into it as its cover.
  cover,

  /// Starts a selection with it.
  select,

  /// Moves it to the trash.
  delete,
}

/// An entry chosen, with the stars when it is [ShelfBookAction.rate].
typedef ShelfBookChoice = ({ShelfBookAction action, int? stars});

/// What the menu is about.
@immutable
final class ShelfBookMenuSubject {
  /// One book called [title], with its [rating], [read] or not.
  const new book({
    required this.title,
    required this.rating,
    required bool read,
    required this.isRewritable,
    required this.annotates,
    required this.trash,
    this.rewriteBar,
    this.offersIncognito = false,
  }) : single = true,
       offersRead = !read,
       offersUnread = read;

  /// The books selected, as [title] counts them: what they are is not asked,
  /// so both marks are offered and no star is on.
  const new selected({
    required this.title,
    required this.annotates,
    required this.trash,
  }) : single = false,
       offersIncognito = false,
       isRewritable = false,
       rewriteBar = null,
       rating = null,
       offersRead = true,
       offersUnread = true;

  /// What the menu is headed.
  final String title;

  /// Whether it is of one book, which can be opened and start a selection.
  final bool single;

  /// Whether **Read in incognito** is there.
  final bool offersIncognito;

  /// The stars now.
  final int? rating;

  /// Whether **Mark as read** is there.
  final bool offersRead;

  /// Whether **Mark as unread** is.
  final bool offersUnread;

  /// Whether **Edit details…** and **Set cover…** are there: for a book that
  /// can be written again with a change.
  final bool isRewritable;

  /// Why the book would not take either now: they are greyed with it.
  final String? rewriteBar;

  /// Whether the library annotates: without it a book has neither stars nor a
  /// read mark to give.
  final bool annotates;

  /// Whether the library has its trash on: without it **Delete** is there,
  /// disabled. Null where nothing can be deleted.
  final bool? trash;
}

/// Shows the menu of [subject], growing from [anchor]; [atPointer] when a
/// right click opened it, for it to be there on a touch screen as well.
/// Resolves to what was chosen, or null.
Future<ShelfBookChoice?> showShelfBookMenu(
  BuildContext context, {
  required ShelfBookMenuSubject subject,
  required Rect? anchor,
  bool atPointer = false,
}) {
  // A menu at the pointer has the book beside it; the sheet covers it.
  final named =
      !subject.single || !(atPointer || pointerDense(Theme.of(context)));
  return showActionSheet<ShelfBookChoice>(
    context,
    anchor: anchor,
    anchored: atPointer,
    title: named ? subject.title : null,
    sheetKey: const Key('shelf-book-menu'),
    items: (context) => _entries(context, subject),
  );
}

List<Widget> _entries(BuildContext context, ShelfBookMenuSubject subject) {
  final scheme = Theme.of(context).colorScheme;
  void choose(ShelfBookAction action, [int? stars]) =>
      Navigator.pop<ShelfBookChoice>(context, (action: action, stars: stars));
  Widget entry(
    ShelfBookAction action,
    IconData icon,
    String label, {
    String? why,
  }) {
    final color = action == ShelfBookAction.delete && why == null
        ? scheme.error
        : null;
    return ListTile(
      key: Key('shelf-menu-${action.name}'),
      leading: Icon(icon),
      title: Text(label),
      subtitle: why == null ? null : Text(why),
      enabled: why == null,
      iconColor: color,
      textColor: color,
      onTap: () => choose(action),
    );
  }

  final groups = [
    if (subject.single)
      [
        entry(
          ShelfBookAction.open,
          Icons.menu_book_outlined,
          AppStrings.actionOpen,
        ),
        if (subject.offersIncognito)
          entry(
            ShelfBookAction.incognito,
            incognitoIcon,
            AppStrings.incognitoRead,
          ),
        entry(
          ShelfBookAction.details,
          Icons.info_outline,
          AppStrings.shelfBookDetails,
        ),
      ],
    if (subject.annotates)
      [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: LocalBookStars(
            stars: subject.rating,
            spread: true,
            size: 24,
            place: pointerDense(Theme.of(context)) ? 36 : 48,
            onChanged: (stars) => choose(ShelfBookAction.rate, stars),
          ),
        ),
        if (subject.offersRead)
          entry(
            ShelfBookAction.markRead,
            Icons.check_circle_outline,
            AppStrings.shelfMarkRead,
          ),
        if (subject.offersUnread)
          entry(
            ShelfBookAction.markUnread,
            Icons.radio_button_unchecked,
            AppStrings.shelfMarkUnread,
          ),
      ],
    [
      entry(
        ShelfBookAction.save,
        Icons.save_alt_outlined,
        AppStrings.shelfSaveCopy,
      ),
      if (subject.isRewritable) ...[
        entry(
          ShelfBookAction.edit,
          Icons.edit_outlined,
          AppStrings.epubDetailsMenu,
          why: subject.rewriteBar,
        ),
        entry(
          ShelfBookAction.cover,
          Icons.image_outlined,
          AppStrings.epubCoverMenu,
          why: subject.rewriteBar,
        ),
      ],
      if (subject.single)
        entry(
          ShelfBookAction.select,
          Icons.check_box_outlined,
          AppStrings.selectRowAction,
        ),
    ],
    if (subject.trash case final trash?)
      [
        entry(
          ShelfBookAction.delete,
          Icons.delete_outline,
          AppStrings.actionDelete,
          why: trash ? null : AppStrings.shelfTrashOff,
        ),
      ],
  ];
  return [
    for (final (index, group) in groups.indexed) ...[
      if (index > 0) const Divider(height: 1, indent: 16, endIndent: 16),
      ...group,
    ],
  ];
}

/// Asks for the stars of the books selected, growing from [anchor]: a star,
/// or none for all of them. Null when it was closed.
Future<ShelfBookChoice?> showShelfStarsMenu(
  BuildContext context, {
  required Rect? anchor,
}) => showActionSheet<ShelfBookChoice>(
  context,
  anchor: anchor,
  title: AppStrings.shelfYourRating,
  sheetKey: const Key('shelf-stars-menu'),
  items: (context) {
    void choose(int? stars) => Navigator.pop<ShelfBookChoice>(context, (
      action: ShelfBookAction.rate,
      stars: stars,
    ));
    return [
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: LocalBookStars(
          stars: null,
          spread: true,
          size: 24,
          onChanged: choose,
        ),
      ),
      ListTile(
        key: const Key('shelf-stars-clear'),
        leading: const Icon(Icons.star_border),
        title: Text(AppStrings.actionClear),
        onTap: () => choose(null),
      ),
    ];
  },
);
