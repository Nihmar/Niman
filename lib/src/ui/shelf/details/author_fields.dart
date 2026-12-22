import 'package:flutter/material.dart';
import 'package:niman/src/epub/details/epub_author.dart';
import 'package:niman/src/ui/pointer_menu.dart';
import 'package:niman/src/ui/shelf/details/author_row.dart';
import 'package:niman/src/ui/shelf/details/details_draft.dart';
import 'package:niman/src/ui/shelf/details/details_suggestions.dart';
import 'package:niman/src/ui/shelf/details/next_field.dart';
import 'package:niman/src/ui/shelf/details/suggest_field.dart';
import 'package:niman/src/ui/strings.dart';

/// The authors of the form: a field for each, with a menu that moves it,
/// takes it out and says how it is sorted, and a button for one more.
final class AuthorFields extends StatelessWidget {
  /// The authors of [draft], with those of the library offered.
  const new({required this.draft, required this.suggestions, super.key});

  /// What is typed.
  final DetailsDraft draft;

  /// What the library has.
  final DetailsSuggestions suggestions;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (final (i, row) in draft.authors.indexed)
        Padding(
          key: ObjectKey(row),
          padding: const EdgeInsets.only(bottom: 8),
          child: _Author(
            draft: draft,
            suggestions: suggestions,
            row: row,
            place: i,
          ),
        ),
      Align(
        alignment: AlignmentDirectional.centerStart,
        child: TextButton.icon(
          key: const Key('details-add-author'),
          onPressed: draft.addAuthor,
          icon: const Icon(Icons.add),
          label: Text(AppStrings.epubDetailsAddAuthor),
        ),
      ),
    ],
  );
}

final class _Author extends StatelessWidget {
  const new({
    required this.draft,
    required this.suggestions,
    required this.row,
    required this.place,
  });

  final DetailsDraft draft;
  final DetailsSuggestions suggestions;
  final AuthorRow row;
  final int place;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Row(
        children: [
          Expanded(
            child: SuggestField<EpubAuthor>(
              fieldKey: Key('details-author-$place'),
              controller: row.name,
              focusNode: row.focus,
              suggest: suggestions.authors,
              textOf: (author) => author.name,
              labelOf: (author) => author.name,
              onPicked: (author) => draft.takeAuthor(row, author),
              capitalization: TextCapitalization.words,
              decoration: InputDecoration(labelText: AppStrings.shelfAuthor),
            ),
          ),
          PopupMenuButton<VoidCallback>(
            key: Key('details-author-$place-menu'),
            icon: const Icon(Icons.more_vert),
            onSelected: (action) => action(),
            itemBuilder: (context) => [
              menuItem(
                context,
                key: const Key('details-author-sorted'),
                value: () => draft.showFileAs(row),
                enabled: !row.showsFileAs,
                child: Text(AppStrings.epubDetailsSortedAs),
              ),
              menuItem(
                context,
                key: const Key('details-author-up'),
                value: () => draft.moveAuthor(row, -1),
                enabled: place > 0,
                child: Text(AppStrings.homeMoveUp),
              ),
              menuItem(
                context,
                key: const Key('details-author-down'),
                value: () => draft.moveAuthor(row, 1),
                enabled: place < draft.authors.length - 1,
                child: Text(AppStrings.homeMoveDown),
              ),
              menuItem(
                context,
                key: const Key('details-author-remove'),
                value: () => draft.removeAuthor(row),
                child: Text(AppStrings.catalogRemove),
              ),
            ],
          ),
        ],
      ),
      if (row.showsFileAs)
        Padding(
          padding: const EdgeInsetsDirectional.only(start: 24, top: 8, end: 48),
          child: TextField(
            key: Key('details-author-$place-sorted'),
            controller: row.fileAs,
            textInputAction: TextInputAction.next,
            onEditingComplete: () => focusNextField(context),
            decoration: InputDecoration(
              labelText: AppStrings.epubDetailsSortedAs,
              hintText: AuthorRow.turned(row.name.text),
            ),
          ),
        ),
    ],
  );
}
