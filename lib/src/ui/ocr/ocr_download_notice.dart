/// What recognizing text still has to download, with its size (#594, #1479):
/// said in the Recognize text sheet and in the dialog that reads an area.
library;

import 'package:flutter/material.dart';
import 'package:niman/src/core/download/downloadable.dart';
import 'package:niman/src/ocr/ocr_engine_build.dart';
import 'package:niman/src/ocr/ocr_language.dart';
import 'package:niman/src/ui/strings.dart';

/// What a first recognition downloads: the total, and each piece.
final class OcrDownloadNotice extends StatelessWidget {
  /// The notice of what [missing] still has to download.
  const new({required this.missing, super.key});

  /// What is still to download.
  final List<Downloadable> missing;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final total = missing.fold(0, (sum, item) => sum + item.bytes);
    final pieces = [
      for (final item in missing)
        '${switch (item) {
          OcrLanguageFile(:final language) => language.native,
          OcrEngineBuild() => AppStrings.ocrEngineTitle,
          _ => item.id,
        }} ${AppStrings.byteSize(item.bytes)}',
    ].join(' · ');
    return DecoratedBox(
      key: const Key('recognize-download'),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Icons.download_outlined, color: theme.colorScheme.tertiary),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(AppStrings.ocrNeedsDownload(AppStrings.byteSize(total))),
                  const SizedBox(height: 2),
                  Text(
                    '$pieces. ${AppStrings.ocrNeedsDownloadHint}',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
