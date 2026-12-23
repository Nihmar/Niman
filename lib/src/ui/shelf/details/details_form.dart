import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:niman/src/epub/details/epub_details.dart';
import 'package:niman/src/ui/dictionaries/dictionary_names.dart';
import 'package:niman/src/ui/shelf/details/author_fields.dart';
import 'package:niman/src/ui/shelf/details/details_draft.dart';
import 'package:niman/src/ui/shelf/details/details_suggestions.dart';
import 'package:niman/src/ui/shelf/details/next_field.dart';
import 'package:niman/src/ui/shelf/details/subject_fields.dart';
import 'package:niman/src/ui/shelf/details/suggest_field.dart';
import 'package:niman/src/ui/strings.dart';

/// The fields of a book's details, one under the other; a short one beside
/// the one it goes with where there is room for both.
final class DetailsForm extends StatelessWidget {
  /// The form of [draft], which it is built again for.
  const new({
    required this.draft,
    required this.suggestions,
    this.autofocus = false,
    super.key,
  });

  /// The narrowest form that has two fields side by side, at normal text
  /// size.
  static const double pairMinWidth = 400;

  /// What is typed.
  final DetailsDraft draft;

  /// What the library has.
  final DetailsSuggestions suggestions;

  /// Whether the cursor starts in the title.
  final bool autofocus;

  static const Widget _gap = SizedBox(height: 16);

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      TextField(
        key: const Key('details-title'),
        controller: draft.title,
        autofocus: autofocus,
        textCapitalization: TextCapitalization.sentences,
        textInputAction: TextInputAction.next,
        onEditingComplete: () => focusNextField(context),
        decoration: InputDecoration(
          labelText: AppStrings.shelfSortTitle,
          errorText: draft.titleError,
          errorMaxLines: 3,
        ),
      ),
      _gap,
      AuthorFields(draft: draft, suggestions: suggestions),
      const SizedBox(height: 8),
      _Pair(first: _series(), second: _number(context), firstFlex: 2),
      _gap,
      _Pair(first: _publisher(), second: _year(context), firstFlex: 2),
      _gap,
      _language(),
      _gap,
      TextField(
        key: const Key('details-description'),
        controller: draft.description,
        minLines: 3,
        maxLines: 8,
        textCapitalization: TextCapitalization.sentences,
        decoration: InputDecoration(
          labelText: AppStrings.todoDescriptionHint,
          alignLabelWithHint: true,
          helperText: draft.was.descriptionHasMarkup
              ? AppStrings.epubDetailsDescriptionNote
              : null,
          helperMaxLines: 4,
        ),
      ),
      _gap,
      SubjectFields(draft: draft),
      if (_identifier case final identifier?) ...[
        _gap,
        SelectableText(
          identifier,
          key: const Key('details-identifier'),
          style: Theme.of(context).textTheme.bodyMedium
              ?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
        ),
      ],
    ],
  );

  /// What identifies the book, which is shown and not changed.
  String? get _identifier => switch (draft.was) {
    EpubDetails(:final isbn) when isbn.isNotEmpty => 'ISBN $isbn',
    EpubDetails(:final identifier) when identifier.isNotEmpty =>
      AppStrings.epubDetailsIdentifier(identifier),
    _ => null,
  };

  Widget _series() => _suggested(
    key: 'details-series',
    controller: draft.series,
    suggest: suggestions.series,
    label: AppStrings.shelfSeries,
  );

  Widget _publisher() => _suggested(
    key: 'details-publisher',
    controller: draft.publisher,
    suggest: suggestions.publishers,
    label: AppStrings.epubDetailsPublisher,
  );

  Widget _suggested({
    required String key,
    required TextEditingController controller,
    required Future<List<String>> Function(String typed) suggest,
    required String label,
  }) => SuggestField<String>(
    fieldKey: Key(key),
    controller: controller,
    suggest: suggest,
    textOf: (name) => name,
    labelOf: (name) => name,
    capitalization: TextCapitalization.sentences,
    decoration: InputDecoration(labelText: label),
  );

  // Without a series there is nothing to be a number of.
  Widget _number(BuildContext context) => TextField(
    key: const Key('details-number'),
    controller: draft.number,
    enabled: draft.series.text.trim().isNotEmpty,
    keyboardType: const TextInputType.numberWithOptions(decimal: true),
    textInputAction: TextInputAction.next,
    onEditingComplete: () => focusNextField(context),
    decoration: InputDecoration(
      labelText: AppStrings.epubDetailsNumber,
      errorText: draft.numberError,
      errorMaxLines: 4,
    ),
  );

  Widget _year(BuildContext context) => TextField(
    key: const Key('details-year'),
    controller: draft.year,
    keyboardType: TextInputType.number,
    inputFormatters: [
      FilteringTextInputFormatter.digitsOnly,
      LengthLimitingTextInputFormatter(4),
    ],
    textInputAction: TextInputAction.next,
    onEditingComplete: () => focusNextField(context),
    decoration: InputDecoration(
      labelText: AppStrings.epubDetailsYear,
      errorText: draft.yearError,
      errorMaxLines: 4,
    ),
  );

  Widget _language() {
    final code = draft.languageCode;
    final name = DictionaryNames.native(code);
    return SuggestField<String>(
      fieldKey: const Key('details-language'),
      controller: draft.language,
      suggest: DetailsSuggestions.languages,
      textOf: (code) => code,
      labelOf: (code) => '${DictionaryNames.native(code)} ($code)',
      decoration: InputDecoration(
        labelText: AppStrings.languageTitle,
        errorText: draft.languageError,
        errorMaxLines: 4,
        // The name of the code, or an empty line: the field does not grow
        // under the hand that types it.
        helperText: name == code ? ' ' : name,
      ),
    );
  }
}

/// Two fields side by side, or one under the other where they would be too
/// narrow to read.
final class _Pair extends StatelessWidget {
  const new({
    required this.first,
    required this.second,
    required this.firstFlex,
  });

  final Widget first;
  final Widget second;
  final int firstFlex;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final scale = MediaQuery.textScalerOf(context).scale(1);
      if (box.maxWidth < DetailsForm.pairMinWidth * scale) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [first, DetailsForm._gap, second],
        );
      }
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(flex: firstFlex, child: first),
          const SizedBox(width: 12),
          Expanded(child: second),
        ],
      );
    },
  );
}
