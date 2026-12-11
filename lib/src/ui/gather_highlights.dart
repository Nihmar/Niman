/// Gathering a file's highlights and annotations (#1474): the dialog that
/// shows them as one list, grouped by chapter or page, to copy or to keep as
/// a section of the file's annotation note.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:niman/src/annotations/annotation_gather.dart';
import 'package:niman/src/annotations/annotation_mark_source.dart';
import 'package:niman/src/core/settings/library_settings.dart' show LinkType;
import 'package:niman/src/reading/book_location.dart';
import 'package:niman/src/ui/strings.dart';

/// Gathers the marks of the file at [path] (library-relative) from [source]
/// and shows them; says so in a snackbar when there are none.
///
/// [groupOf] says which chapter or page a place falls under, the reader's
/// own: a book's contents, a PDF's outline.
Future<void> showGatheredMarks(
  BuildContext context, {
  required AnnotationMarkSource source,
  required String path,
  required GatherGroup Function(BookLocation place) groupOf,
  required LinkType linkType,
}) async {
  final marks = await source.marksOf(path);
  if (!context.mounted) return;
  final text = gatherMarks(
    path: path,
    marks: marks,
    groupOf: groupOf,
    linkType: linkType,
    heading: AppStrings.gatherHighlightsHeading,
    unlabelled: AppStrings.gatherHighlightsHeading,
  );
  if (text.isEmpty) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(AppStrings.gatherHighlightsEmpty)));
    return;
  }
  await showDialog<void>(
    context: context,
    builder: (context) =>
        _GatheredDialog(text: text, source: source, path: path),
  );
}

/// The gathering as Markdown, and what to do with it.
final class _GatheredDialog extends StatelessWidget {
  const new({required this.text, required this.source, required this.path});

  final String text;
  final AnnotationMarkSource source;
  final String path;

  /// What is shown and copied: the section without the comments that fence
  /// it in the note.
  String get _shown =>
      text.replaceAll(gatheredStart, '').replaceAll(gatheredEnd, '').trim();

  Future<void> _copy(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    final copied = AppStrings.cheatsheetCopied;
    await Clipboard.setData(ClipboardData(text: _shown));
    messenger.showSnackBar(SnackBar(content: Text(copied)));
  }

  Future<void> _keep(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    final kept = AppStrings.gatherHighlightsKept;
    Navigator.of(context).pop();
    await source.keepGathered(path, text);
    messenger.showSnackBar(SnackBar(content: Text(kept)));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AlertDialog(
      key: const Key('gathered-dialog'),
      title: Text(AppStrings.gatherHighlightsAction),
      content: SizedBox(
        width: 560,
        height: 380,
        child: SingleChildScrollView(
          child: SelectableText(
            _shown,
            key: const Key('gathered-text'),
            style: theme.textTheme.bodySmall?.copyWith(fontFamily: 'monospace'),
          ),
        ),
      ),
      actions: [
        TextButton(
          key: const Key('gathered-copy'),
          onPressed: () => unawaited(_copy(context)),
          child: Text(AppStrings.cheatsheetCopy),
        ),
        TextButton(
          key: const Key('gathered-keep'),
          onPressed: () => unawaited(_keep(context)),
          child: Text(AppStrings.gatherHighlightsKeep),
        ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(AppStrings.replaceCancel),
        ),
      ],
    );
  }
}
