/// The two questions a conversion may ask before it starts (#1548), as a
/// single note's export asks them: a book with no metadata, and a PDF that
/// would be a picture of the pages.
library;

import 'package:flutter/material.dart';
import 'package:niman/src/export/export_tree_book.dart';
import 'package:niman/src/projects/project_book.dart';
import 'package:niman/src/ui/strings.dart';

/// Asks whether a book should go on when its folder has no metadata source
/// (#303): it would carry the folder's name and no author, cover or series.
/// True when the user lets it go on.
Future<bool> confirmEpubMetadata(
  BuildContext context,
  EpubMetadataProblem problem,
) async {
  final message = switch (problem) {
    EpubMetadataProblem.missingIndex => AppStrings.exportEpubNoIndex,
    EpubMetadataProblem.missingFrontmatter =>
      AppStrings.exportEpubNoFrontmatter,
  };
  return await _confirm(
    context,
    key: const Key('convert-epub-metadata'),
    title: AppStrings.exportEpubNoMetadataTitle,
    message: message,
  );
}

/// Asks whether a PDF should be drawn when this machine has no print engine
/// (#63): what is written is a picture of the pages, with no text to select,
/// and a long note is minutes of drawing it. True when the user lets it go on.
Future<bool> confirmPdfPicture(BuildContext context) => _confirm(
  context,
  key: const Key('convert-pdf-picture'),
  title: AppStrings.exportPdfNoEngineTitle,
  message: AppStrings.exportPdfNoEngine,
);

/// Says what of a project is not in its [book] (#1594): the scenes in no
/// chapter, and the lines whose note is gone. True when it is converted as it
/// is.
Future<bool> confirmBookGaps(BuildContext context, ProjectBook book) {
  String named(String label, List<String> names) => names.isEmpty
      ? ''
      : '$label (${names.length}): ${names.take(12).join(', ')}'
            '${names.length > 12 ? '…' : ''}';
  return _confirm(
    context,
    key: const Key('convert-book-gaps'),
    title: AppStrings.overviewChecks,
    message: [
      named(AppStrings.overviewLoose, book.loose),
      named(AppStrings.manuscriptGone, book.gone),
    ].where((line) => line.isNotEmpty).join('\n\n'),
  );
}

Future<bool> _confirm(
  BuildContext context, {
  required Key key,
  required String title,
  required String message,
}) async {
  final go = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      key: key,
      title: Text(title),
      content: Text(message),
      actions: [
        TextButton(
          key: const Key('convert-question-cancel'),
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(AppStrings.actionCancel),
        ),
        FilledButton(
          key: const Key('convert-question-go'),
          onPressed: () => Navigator.of(context).pop(true),
          child: Text(AppStrings.exportAnyway),
        ),
      ],
    ),
  );
  return go ?? false;
}
