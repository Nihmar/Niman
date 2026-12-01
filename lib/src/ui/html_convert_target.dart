/// What a web page is converted into (#1293): a note of the library, or —
/// as a note's own export is — an EPUB book or a PDF.
library;

import 'package:flutter/material.dart';
import 'package:niman/src/ui/strings.dart';

/// What the page becomes.
enum HtmlConvertTarget {
  /// A Markdown note (or a folder of them, for a page that is a book) in
  /// the library.
  note,

  /// One EPUB file.
  epub,

  /// One PDF file.
  pdf,
}

/// The three targets as radio rows, the section's label above them.
final class HtmlConvertTargetChoice extends StatelessWidget {
  /// Shows [target]; [onChanged] hears another one.
  const new({required this.target, required this.onChanged, super.key});

  /// The target chosen.
  final HtmlConvertTarget target;

  /// The user chose another target.
  final ValueChanged<HtmlConvertTarget> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppStrings.convertTarget,
          style: Theme.of(context).textTheme.titleSmall,
        ),
        RadioGroup<HtmlConvertTarget>(
          groupValue: target,
          onChanged: (value) {
            if (value != null) onChanged(value);
          },
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              RadioListTile<HtmlConvertTarget>(
                key: const Key('html-convert-target-note'),
                value: HtmlConvertTarget.note,
                dense: true,
                contentPadding: EdgeInsets.zero,
                title: Text(AppStrings.convertTargetNote),
              ),
              RadioListTile<HtmlConvertTarget>(
                key: const Key('html-convert-target-epub'),
                value: HtmlConvertTarget.epub,
                dense: true,
                contentPadding: EdgeInsets.zero,
                title: Text(AppStrings.exportFormatEpub),
              ),
              RadioListTile<HtmlConvertTarget>(
                key: const Key('html-convert-target-pdf'),
                value: HtmlConvertTarget.pdf,
                dense: true,
                contentPadding: EdgeInsets.zero,
                title: Text(AppStrings.exportFormatPdf),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
