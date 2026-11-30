/// The menu of a recognized line picked on a scan (#596): look up a word of
/// it (#1384), annotate it, copy its text, or copy a link to its page.
library;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:niman/src/annotations/annotation.dart';
import 'package:niman/src/core/settings/library_settings.dart' show LinkType;
import 'package:niman/src/dictionary/line_words.dart';
import 'package:niman/src/ocr/ocr_placed_lines.dart';
import 'package:niman/src/reading/book_location.dart';
import 'package:niman/src/ui/ocr/ocr_line_layer.dart';
import 'package:niman/src/ui/ocr/ocr_lines_scope.dart';
import 'package:niman/src/ui/pdf_look_up.dart';
import 'package:niman/src/ui/place_link_button.dart';
import 'package:niman/src/ui/pointer_menu.dart';
import 'package:niman/src/ui/strings.dart';

/// Shows the menu of a line of the scan at [path] in a library (null
/// outside one).
final class PdfLineMenu {
  /// The menu of the lines of the file kept under [path]. [label] names a
  /// page for an annotation or a link; [onAnnotate] writes an annotation, null
  /// where the file cannot be annotated; [lookUp] is the file's look-up.
  const new({
    required this.path,
    required this.label,
    required this.linkType,
    required this.lookUp,
    this.onAnnotate,
  });

  /// The file's path in the library, or null outside one.
  final String? path;

  /// The label of page `n`.
  final String Function(int page) label;

  /// How a link to the page is written.
  final LinkType linkType;

  /// Looks the words of a line up.
  final PdfLookUp lookUp;

  /// Writes an annotation.
  final void Function(Annotation annotation)? onAnnotate;

  /// What annotates [line]: its page, with its text as the quote; null
  /// where the file cannot be annotated.
  Annotation? annotationOf(OcrPlacedLine line) {
    final key = path;
    if (key == null || onAnnotate == null) return null;
    return Annotation(
      path: key,
      place: PdfLocation(page: line.page),
      label: label(line.page),
      quote: line.text,
    );
  }

  /// Selects [line] on both sides, then offers what can be done with it,
  /// under the point [tap] fell on. *Look up* comes first, where the
  /// thumb is; it is greyed for a line with no letter in it.
  Future<void> show(
    BuildContext context,
    OcrPlacedLine line,
    OcrLineTap tap,
  ) async {
    OcrLinesScope.maybeOf(context)?.selected = line;
    final key = path;
    final annotation = annotationOf(line);
    final choice = await showMenu<String>(
      context: context,
      position: RelativeRect.fromLTRB(
        tap.at.dx,
        tap.at.dy,
        tap.at.dx,
        tap.at.dy,
      ),
      items: [
        menuItem(
          context,
          key: const Key('ocr-line-look-up'),
          value: 'look-up',
          enabled: LineWords.of(line.text).words.isNotEmpty,
          child: Text(AppStrings.lookUpAction),
        ),
        if (annotation != null)
          menuItem(
            context,
            key: const Key('ocr-line-annotate'),
            value: 'annotate',
            child: Text(AppStrings.annotateAction),
          ),
        menuItem(
          context,
          key: const Key('ocr-line-copy'),
          value: 'copy',
          child: Text(AppStrings.ocrCopyText),
        ),
        if (key != null)
          menuItem(
            context,
            key: const Key('ocr-line-link'),
            value: 'link',
            child: Text(AppStrings.copyPlaceLink),
          ),
      ],
    );
    if (!context.mounted) return;
    switch (choice) {
      case 'look-up':
        await lookUp.lookUpLine(line, tap, annotation: annotation);
      case 'annotate' when annotation != null:
        onAnnotate?.call(annotation);
      case 'copy':
        await Clipboard.setData(ClipboardData(text: line.text));
      case 'link' when key != null:
        await copyPlaceLink(context, (
          path: key,
          place: PdfLocation(page: line.page),
          label: label(line.page),
        ), linkType);
    }
  }
}
