/// The Export area of the settings (#1285): what an export is made on,
/// the same for every library — the paper a PDF is printed on — and, with
/// a shell around it, a way into exporting the note on screen or the
/// library (#1411).
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:niman/src/export/paper_size.dart';
import 'package:niman/src/library/session.dart';
import 'package:niman/src/ui/settings_area.dart';
import 'package:niman/src/ui/settings_exports.dart';
import 'package:niman/src/ui/settings_keys.dart';
import 'package:niman/src/ui/settings_rows.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:path/path.dart' as p;

/// The Export area's screen.
final class SettingsExportScreen extends StatefulWidget {
  /// Creates the screen for [controller]'s session.
  const new({
    required this.controller,
    this.exports,
    this.highlight,
    super.key,
  });

  /// The session whose app settings the rows edit.
  final LibrarySession controller;

  /// The exports the screen starts; null where no shell is wired, and the
  /// screen then holds the paper alone.
  final SettingsExports? exports;

  /// The row to flash, when the screen was opened for one.
  final Key? highlight;

  @override
  State<SettingsExportScreen> createState() => _SettingsExportScreenState();
}

final class _SettingsExportScreenState extends State<SettingsExportScreen> {
  PaperSize _paper = PaperSize.a4;

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  Future<void> _load() async {
    final paper = await widget.controller.appSettings.pdfPaper;
    if (mounted) setState(() => _paper = paper);
  }

  /// Asks which paper the PDF exports are printed on.
  Future<void> _choosePaper() async {
    final paper = await showSettingsChoice<PaperSize>(
      context,
      dialogKey: const Key('pdf-paper-dialog'),
      title: AppStrings.pdfPaperTitle,
      subtitle: AppStrings.pdfPaperSubtitle,
      current: _paper,
      options: [
        for (final size in PaperSize.values)
          SettingsOption(size, AppStrings.paperSizeName(size)),
      ],
    );
    if (paper == null) return;
    await widget.controller.appSettings.setPdfPaper(paper);
    if (mounted) setState(() => _paper = paper);
  }

  /// The rows that start an export, and the way to a folder's.
  List<Widget> _exportRows(BuildContext context, SettingsExports exports) {
    final shown = exports.shownNote();
    final theme = Theme.of(context);
    return [
      // Kept in its place with no note on screen: disabled, and saying why.
      HighlightRow(
        key: SettingsKeys.exportNote,
        child: SettingsActionRow(
          title: AppStrings.exportNoteTitle,
          description: shown == null
              ? AppStrings.exportNoteOpenOne
              : p.posix.basenameWithoutExtension(shown),
          enabled: shown != null,
          onTap: () => unawaited(exports.exportNote(context)),
        ),
      ),
      HighlightRow(
        key: SettingsKeys.exportLibrary,
        child: SettingsActionRow(
          title: AppStrings.exportLibraryTitle,
          onTap: () => unawaited(exports.exportLibrary(context)),
        ),
      ),
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
        child: Align(
          alignment: AlignmentDirectional.centerStart,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: settingsRowMaxWidth),
            child: Text(
              AppStrings.exportFolderHint(AppStrings.exportFolderTitle),
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        ),
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final exports = widget.exports;
    return SettingsAreaShell(
      title: AppStrings.settingsSectionExport,
      controller: widget.controller,
      highlight: widget.highlight,
      body: ListView(
        padding: const EdgeInsets.only(bottom: 16),
        children: [
          if (exports != null) ..._exportRows(context, exports),
          HighlightRow(
            key: SettingsKeys.pdfPaper,
            child: SettingsValueRow(
              title: AppStrings.pdfPaperTitle,
              subtitle: AppStrings.pdfPaperSubtitle,
              value: AppStrings.paperSizeName(_paper),
              onTap: () => unawaited(_choosePaper()),
            ),
          ),
        ],
      ),
    );
  }
}
