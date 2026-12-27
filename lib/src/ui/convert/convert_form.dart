/// What the Convert dialog asks (#1548): the format of each kind of file, how
/// the notes or books come out, and where the results go — each only when
/// there is a choice.
library;

import 'package:flutter/material.dart';
import 'package:niman/src/convert/convert_choices.dart';
import 'package:niman/src/convert/convert_options.dart';
import 'package:niman/src/ui/convert/convert_choice_row.dart';
import 'package:niman/src/ui/convert/convert_format_chips.dart';
import 'package:niman/src/ui/strings.dart';

/// What the single book, or page, said of itself when it was read.
typedef ConvertSourceInfo = ({
  String title,
  List<String> authors,
  int notes,
  int folders,
});

/// The questions, over [choices]; every change goes to [onChanged].
final class ConvertForm extends StatelessWidget {
  /// Asks what [choices] says is to be asked.
  const new({
    required this.choices,
    required this.onChanged,
    required this.onPickFolder,
    this.info,
    super.key,
  });

  /// The choices, and what they allow.
  final ConvertChoices choices;

  /// The user changed a choice.
  final ValueChanged<ConvertChoices> onChanged;

  /// The user wants another library folder.
  final VoidCallback onPickFolder;

  /// What the single book or page is, when it has been read.
  final ConvertSourceInfo? info;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final sources = choices.sources;
    final sectionStyle = theme.textTheme.labelLarge?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    Widget heading(String text) => Padding(
      padding: const EdgeInsets.only(top: 16, bottom: 4),
      child: Semantics(header: true, child: Text(text, style: sectionStyle)),
    );
    final several = choices.kinds > 1;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (choices.asksNoteFormat) ...[
          heading(
            several
                ? AppStrings.convertKindNotes(sources.noteCount)
                : AppStrings.convertFormat,
          ),
          ConvertFormatChips<ConvertNoteFormat>(
            keyPrefix: 'convert-format-note',
            values: choices.noteFormats,
            value: choices.noteFormat,
            label: _noteFormatName,
            onChanged: (value) => onChanged(choices.withNoteFormat(value)),
          ),
        ],
        if (choices.asksBookFormat) ...[
          heading(AppStrings.convertKindBooks(sources.books.length)),
          ConvertFormatChips<ConvertPageFormat>(
            keyPrefix: 'convert-format-book',
            values: const [ConvertPageFormat.note],
            value: ConvertPageFormat.note,
            label: (_) => AppStrings.convertTargetNote,
            onChanged: (_) {},
          ),
        ],
        if (choices.asksPageFormat) ...[
          heading(
            several
                ? AppStrings.convertKindPages(sources.pages.length)
                : AppStrings.convertFormat,
          ),
          ConvertFormatChips<ConvertPageFormat>(
            keyPrefix: 'convert-format-page',
            values: choices.pageFormats,
            value: choices.pageFormat,
            label: _pageFormatName,
            onChanged: (value) => onChanged(choices.withPageFormat(value)),
          ),
        ],
        if (choices.asksHow) ...[
          heading(AppStrings.convertHow),
          for (final how in choices.hows)
            ConvertChoiceRow(
              key: Key('convert-how-${how.name}'),
              title: _howName(how),
              detail: _howDetail(how),
              selected: choices.how == how,
              onTap: () => onChanged(choices.withHow(how)),
            ),
        ],
        if (choices.asksSplit) ...[
          heading(several ? AppStrings.convertHowBooks : AppStrings.convertHow),
          ConvertChoiceRow(
            key: const Key('convert-split-chapters'),
            title: AppStrings.convertPerChapter,
            detail: info == null
                ? AppStrings.convertPerChapterBooks
                : AppStrings.convertPerChapterDetail(
                    info!.notes,
                    info!.folders,
                  ),
            selected: choices.split == ConvertSplit.chapters,
            onTap: () => onChanged(choices.withSplit(ConvertSplit.chapters)),
          ),
          ConvertChoiceRow(
            key: const Key('convert-split-one'),
            title: AppStrings.convertOneNote,
            detail: AppStrings.convertOneNoteDetail,
            selected: choices.split == ConvertSplit.oneNote,
            onTap: () => onChanged(choices.withSplit(ConvertSplit.oneNote)),
          ),
        ],
        heading(AppStrings.convertWhere),
        for (final where in choices.wheres)
          ConvertChoiceRow(
            key: Key('convert-where-${where.name}'),
            title: _whereName(where),
            detail: _whereDetail(where),
            selected: choices.where == where,
            trailing: where == ConvertWhere.library && choices.where == where
                ? const Padding(
                    padding: EdgeInsets.only(left: 8, top: 2),
                    child: Icon(Icons.chevron_right),
                  )
                : null,
            onTap: () => choices.where == where && where == ConvertWhere.library
                ? onPickFolder()
                : onChanged(choices.withWhere(where)),
          ),
      ],
    );
  }

  static String _noteFormatName(ConvertNoteFormat format) => switch (format) {
    ConvertNoteFormat.html => AppStrings.exportFormatHtml,
    ConvertNoteFormat.pdf => AppStrings.exportFormatPdf,
    ConvertNoteFormat.epub => AppStrings.exportFormatEpub,
    ConvertNoteFormat.markdown => AppStrings.exportFormatMarkdown,
  };

  static String _pageFormatName(ConvertPageFormat format) => switch (format) {
    ConvertPageFormat.note => AppStrings.convertTargetNote,
    ConvertPageFormat.epub => AppStrings.exportFormatEpub,
    ConvertPageFormat.pdf => AppStrings.exportFormatPdf,
  };

  bool get _isPdf => choices.noteFormat == ConvertNoteFormat.pdf;

  String _howName(ConvertHow how) => switch (how) {
    ConvertHow.file => AppStrings.convertHowFile,
    ConvertHow.book when _isPdf => AppStrings.convertHowOnePdf,
    ConvertHow.book => AppStrings.convertHowBook,
    ConvertHow.zip => AppStrings.convertHowZip,
  };

  String _howDetail(ConvertHow how) => switch (how) {
    ConvertHow.file => AppStrings.convertHowFileDetail,
    ConvertHow.book when _isPdf => AppStrings.convertHowOnePdfDetail,
    ConvertHow.book => AppStrings.convertHowBookDetail,
    ConvertHow.zip => AppStrings.convertHowZipDetail,
  };

  static String _whereName(ConvertWhere where) => switch (where) {
    ConvertWhere.outside => AppStrings.exportDestinationOutside,
    ConvertWhere.library => AppStrings.exportDestinationLibrary,
    ConvertWhere.beside => AppStrings.convertWhereBeside,
  };

  String _whereDetail(ConvertWhere where) => switch (where) {
    ConvertWhere.outside =>
      choices.hasBooks ||
              (choices.hasPages && choices.pageFormat == ConvertPageFormat.note)
          ? AppStrings.convertWhereOutsideMixed
          : choices.sources.isOneFolder && choices.separate
          ? AppStrings.convertWhereOutsideFiles
          : AppStrings.exportDestinationOutsideDetail,
    ConvertWhere.library => AppStrings.convertWhereLibraryAt(
      choices.folder.isEmpty ? AppStrings.libraryRoot : choices.folder,
    ),
    ConvertWhere.beside => AppStrings.convertWhereBesideDetail,
  };
}
