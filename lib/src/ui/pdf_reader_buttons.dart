/// The buttons a PDF's row carries to move through it (#1472): find in the
/// text, the contents, the pages as thumbnails.
library;

import 'package:flutter/material.dart';
import 'package:niman/src/ui/action_sheet.dart';
import 'package:niman/src/ui/strings.dart';

/// Find, contents and pages, side by side.
///
/// Each is there from the first, off until the PDF is laid out, and the
/// contents off for a PDF without an outline: the row does not move as the
/// PDF opens.
final class PdfReaderButtons extends StatelessWidget {
  /// The buttons; a null callback leaves its button off.
  const new({
    required this.onFind,
    required this.onContents,
    required this.onPages,
    this.finding = false,
    super.key,
  });

  /// Opens the find bar, or closes it when it is open.
  final VoidCallback? onFind;

  /// Opens the contents, from the rectangle of the button; null while the
  /// PDF has none.
  final void Function(Rect? anchor)? onContents;

  /// Opens the pages.
  final VoidCallback? onPages;

  /// Whether the find bar is open: the button takes the accent colour.
  final bool finding;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      IconButton(
        key: const Key('pdf-find-button'),
        tooltip: AppStrings.editorFindHint,
        icon: const Icon(Icons.search),
        isSelected: finding,
        visualDensity: VisualDensity.compact,
        onPressed: onFind,
      ),
      Builder(
        builder: (context) => IconButton(
          key: const Key('pdf-contents-button'),
          tooltip: AppStrings.outlineTooltip,
          icon: const Icon(Icons.toc),
          visualDensity: VisualDensity.compact,
          onPressed: onContents == null
              ? null
              : () => onContents!(menuAnchorOf(context)),
        ),
      ),
      IconButton(
        key: const Key('pdf-pages-button'),
        tooltip: AppStrings.ocrPagesTitle,
        icon: const Icon(Icons.grid_view_outlined),
        visualDensity: VisualDensity.compact,
        onPressed: onPages,
      ),
    ],
  );
}
