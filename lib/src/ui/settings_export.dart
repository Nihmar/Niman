import 'dart:async';

import 'package:flutter/material.dart';
import 'package:niman/src/export/paper_size.dart';
import 'package:niman/src/library/session.dart';
import 'package:niman/src/ui/settings_area.dart';
import 'package:niman/src/ui/settings_keys.dart';
import 'package:niman/src/ui/settings_rows.dart';
import 'package:niman/src/ui/settings_rows_section.dart';
import 'package:niman/src/ui/strings.dart';

/// The Export section of Import, convert, export (#1285): the paper a PDF is
/// printed on. The app's own setting on a library's page, and its row says so.
final class SettingsExportSection extends StatefulWidget {
  /// Creates the section for [controller]'s session.
  const new({required this.controller, super.key});

  /// The session whose app settings the row edits.
  final LibrarySession controller;

  @override
  State<SettingsExportSection> createState() => _SettingsExportSectionState();
}

final class _SettingsExportSectionState extends State<SettingsExportSection> {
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

  @override
  Widget build(BuildContext context) {
    return SettingsRowsSection(
      title: AppStrings.settingsSectionExport,
      rows: [
        HighlightRow(
          key: SettingsKeys.pdfPaper,
          child: SettingsValueRow(
            title: AppStrings.pdfPaperTitle,
            subtitle: AppStrings.pdfPaperSubtitle,
            value: AppStrings.paperSizeName(_paper),
            choice: true,
            onTap: () => unawaited(_choosePaper()),
          ),
        ),
      ],
    );
  }
}
