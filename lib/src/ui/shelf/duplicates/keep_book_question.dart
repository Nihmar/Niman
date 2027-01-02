import 'package:flutter/material.dart';
import 'package:niman/src/shelf/duplicates/book_duplicates.dart';
import 'package:niman/src/ui/strings.dart';

/// Asks whether to keep [kept] of [group] in the place of the others: which
/// file stays and which go, what passes from them to it, and what does not.
Future<bool> askKeepBook(
  BuildContext context,
  BookDuplicates group,
  BookDuplicate kept,
) async {
  final others = [
    for (final book in group.books)
      if (book != kept) book,
  ];
  final lost = [
    for (final book in others)
      if (book.losesPlaceTo(kept)) book.path,
  ];
  final differs = others.any((book) => !book.isSameAs(kept));
  final noted = group.books.where((book) => book.noted).length;
  Widget file(IconData icon, String path, String what) => ListTile(
    contentPadding: EdgeInsets.zero,
    dense: true,
    leading: Icon(icon),
    title: Text(path),
    subtitle: Text(what),
  );
  Widget line(String text, {Key? key}) => Padding(
    padding: const EdgeInsets.only(top: 12),
    child: Text(text, key: key),
  );
  return await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          key: const Key('keep-book'),
          title: Text(AppStrings.shelfKeepTitle),
          content: SizedBox(
            width: 480,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  file(
                    Icons.bookmark_added_outlined,
                    kept.path,
                    AppStrings.shelfKeepStays,
                  ),
                  for (final book in others)
                    file(
                      Icons.delete_outline,
                      book.path,
                      AppStrings.syncMassTrashConfirm,
                    ),
                  line(AppStrings.shelfKeepFollows),
                  if (differs)
                    line(
                      AppStrings.shelfKeepDiffers,
                      key: const Key('keep-book-differs'),
                    ),
                  if (noted > 1)
                    line(
                      AppStrings.shelfKeepNotes,
                      key: const Key('keep-book-notes'),
                    ),
                  for (final path in lost)
                    line(
                      AppStrings.shelfKeepPlaceLost(path),
                      key: Key('keep-book-lost-$path'),
                    ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(AppStrings.actionCancel),
            ),
            FilledButton(
              key: const Key('keep-book-confirm'),
              onPressed: () => Navigator.pop(context, true),
              child: Text(AppStrings.syncMassTrashConfirm),
            ),
          ],
        ),
      ) ??
      false;
}
