/// The one question Convert asks (#1548): what each kind of file becomes, how
/// the notes or books come out, and where the results go — for a note, marked
/// notes, a folder, the library, books, web pages, or a mix. A dialog where
/// the window is wide, a sheet from the bottom where it is a phone's.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:niman/src/convert/convert_choices.dart';
import 'package:niman/src/convert/convert_options.dart';
import 'package:niman/src/convert/convert_reasons.dart';
import 'package:niman/src/convert/convert_report.dart';
import 'package:niman/src/convert/convert_sources.dart';
import 'package:niman/src/ui/convert/convert_form.dart';
import 'package:niman/src/ui/convert/convert_problems.dart';
import 'package:niman/src/ui/convert/convert_readers.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:path/path.dart' as p;

/// Asks the questions for [sources]; null when it is dismissed.
///
/// [pickFolder] asks for another library folder, from the one given;
/// [libraryName] is what the library is called. A [sheet] is a phone's
/// bottom sheet, which is where the answer is not a dialog.
Future<ConvertChoices?> showConvertDialog(
  BuildContext context, {
  required ConvertSources sources,
  required bool pdfAvailable,
  required ConvertReaders readers,
  required Future<String?> Function(String current) pickFolder,
  required String libraryName,
  required bool sheet,
}) {
  final dialog = ConvertDialog(
    sources: sources,
    pdfAvailable: pdfAvailable,
    readers: readers,
    pickFolder: pickFolder,
    libraryName: libraryName,
    sheet: sheet,
  );
  if (!sheet) {
    return showDialog<ConvertChoices>(
      context: context,
      builder: (context) => dialog,
    );
  }
  return showModalBottomSheet<ConvertChoices>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    // On the root navigator, as a dialog is: the window it was asked from may
    // close while the sheet is up.
    useRootNavigator: true,
    builder: (context) => dialog,
  );
}

/// The dialog, or the sheet.
final class ConvertDialog extends StatefulWidget {
  /// Asks about [sources].
  const new({
    required this.sources,
    required this.pdfAvailable,
    required this.readers,
    required this.pickFolder,
    required this.libraryName,
    required this.sheet,
    super.key,
  });

  /// What is converted.
  final ConvertSources sources;

  /// Whether a print engine is there.
  final bool pdfAvailable;

  /// What is read before asking.
  final ConvertReaders readers;

  /// Asks for another library folder.
  final Future<String?> Function(String current) pickFolder;

  /// What the library is called.
  final String libraryName;

  /// Whether it is a bottom sheet.
  final bool sheet;

  @override
  State<ConvertDialog> createState() => _ConvertDialogState();
}

final class _ConvertDialogState extends State<ConvertDialog> {
  late ConvertChoices _choices = ConvertChoices.start(
    widget.sources,
    pdfAvailable: widget.pdfAvailable,
  );
  ConvertSourceInfo? _info;
  String? _problem;
  bool _reading = false;

  @override
  void initState() {
    super.initState();
    unawaited(_read());
  }

  Future<void> _read() async {
    final sources = widget.sources;
    if (sources.counting) {
      _reading = true;
      final folders = [for (final folder in sources.folders) folder.path];
      final counted = await widget.readers.count(folders);
      if (!mounted) return;
      setState(() {
        _choices = _choices.withSources(sources.withFolderNotes(counted));
        _reading = false;
      });
    }
    // A single book or page is read, to say what it is before it is asked.
    if (sources.books.length + sources.pages.length != 1 ||
        sources.noteCount > 0 ||
        sources.folders.isNotEmpty) {
      return;
    }
    setState(() => _reading = true);
    try {
      if (sources.books.length == 1) {
        final info = await widget.readers.book(sources.books.single);
        if (!mounted) return;
        setState(() {
          _info = info;
          // A book of one chapter is one note either way.
          if (info.notes <= 1) {
            _choices = _choices.withSplit(ConvertSplit.oneNote);
          }
        });
      } else {
        final info = await widget.readers.page(sources.pages.single);
        if (!mounted) return;
        setState(() {
          _info = info;
          _choices = _choices.withPageIsBook(isBook: info != null);
          if (info != null && info.notes <= 1) {
            _choices = _choices.withSplit(ConvertSplit.oneNote);
          }
        });
      }
    } on Object catch (error) {
      if (!mounted) return;
      final source = sources.books.isNotEmpty
          ? sources.books.single
          : sources.pages.single;
      setState(
        () => _problem = convertReasonText(
          ConvertFailure(source.label, reasonOfError(error)),
        ),
      );
    } finally {
      if (mounted) setState(() => _reading = false);
    }
  }

  /// The left-out names, bounded: a huge selection cannot make a page-long
  /// line, and the count of the rest is still said.
  static String _leftOutNames(List<String> names) {
    if (names.length <= 6) return names.join(', ');
    return '${names.take(5).join(', ')} +${names.length - 5}';
  }

  /// What is being read: the folders' notes, a book, or a page.
  String get _readingText => widget.sources.counting
      ? AppStrings.convertCounting
      : widget.sources.books.isNotEmpty
      ? AppStrings.epubConvertReading
      : AppStrings.htmlConvertReading;

  Future<void> _pickFolder() async {
    final picked = await widget.pickFolder(_choices.folder);
    if (picked == null || !mounted) return;
    setState(() => _choices = _choices.withFolder(picked));
  }

  String _folderName() {
    final path = widget.sources.folders.single.path;
    return path.isEmpty ? widget.libraryName : p.posix.basename(path);
  }

  /// Names what is converted: the one thing, or how many of each kind.
  String _what() {
    final choices = _choices;
    final sources = choices.sources;
    if (sources.isOneFile) {
      final only = [
        ...sources.notes,
        ...sources.books,
        ...sources.pages,
      ].single;
      return only.kind == ConvertKind.note
          ? p.posix.basenameWithoutExtension(only.path)
          : only.label;
    }
    final parts = [
      if (sources.folders.length == 1 && sources.notes.isEmpty) _folderName(),
      if (choices.hasNotes && !sources.counting)
        AppStrings.convertKindNotes(sources.noteCount),
      if (choices.hasBooks) AppStrings.convertKindBooks(sources.books.length),
      if (choices.hasPages) AppStrings.convertKindPages(sources.pages.length),
    ];
    return parts.join(' · ');
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final sources = widget.sources;
    final empty = !_choices.sources.counting && !_choices.canConvert;
    final body = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          _what(),
          key: const Key('convert-what'),
          style: theme.textTheme.titleMedium,
        ),
        if (_info case final info?)
          Text(
            [
              info.title,
              if (info.authors.isNotEmpty) info.authors.join(', '),
            ].join(' · '),
            key: const Key('convert-info'),
            style: theme.textTheme.bodyMedium,
          ),
        if (sources.leftOut.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              AppStrings.convertLeftOut(_leftOutNames(sources.leftOut)),
              key: const Key('convert-left-out'),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodySmall,
            ),
          ),
        if (_reading)
          Padding(
            padding: const EdgeInsets.only(top: 16),
            child: Row(
              key: const Key('convert-reading'),
              children: [
                const SizedBox.square(
                  dimension: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
                const SizedBox(width: 16),
                Expanded(child: Text(_readingText)),
              ],
            ),
          )
        else if (_problem != null)
          Padding(
            padding: const EdgeInsets.only(top: 16),
            child: Text(_problem!, key: const Key('convert-problem')),
          )
        else if (empty)
          Padding(
            padding: const EdgeInsets.only(top: 16),
            child: Text(
              AppStrings.convertNoNotes,
              key: const Key('convert-no-notes'),
            ),
          )
        else ...[
          ConvertForm(
            choices: _choices,
            info: _info,
            onChanged: (choices) => setState(() => _choices = choices),
            onPickFolder: () => unawaited(_pickFolder()),
          ),
          Padding(
            padding: const EdgeInsets.only(top: 16),
            child: Text(
              AppStrings.convertOriginalsStay,
              style: theme.textTheme.bodySmall,
            ),
          ),
        ],
      ],
    );
    final enabled = !_reading && _problem == null && _choices.canConvert;
    final actions = [
      TextButton(
        key: const Key('convert-cancel'),
        onPressed: () => Navigator.of(context).pop(),
        child: Text(AppStrings.actionCancel),
      ),
      FilledButton(
        key: const Key('convert-start'),
        onPressed: enabled ? () => Navigator.of(context).pop(_choices) : null,
        child: Text(AppStrings.convertStart),
      ),
    ];
    if (widget.sheet) {
      return Column(
        key: const Key('convert-sheet'),
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
            child: Text(
              AppStrings.convertStart,
              style: theme.textTheme.headlineSmall,
            ),
          ),
          Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 8),
              child: body,
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: Wrap(
              alignment: WrapAlignment.end,
              spacing: 8,
              runSpacing: 4,
              children: actions,
            ),
          ),
        ],
      );
    }
    return AlertDialog(
      key: const Key('convert-dialog'),
      title: Text(AppStrings.convertStart),
      scrollable: true,
      content: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 440),
        child: body,
      ),
      actions: actions,
    );
  }
}
