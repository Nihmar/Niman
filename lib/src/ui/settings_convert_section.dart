import 'dart:async';

import 'package:flutter/material.dart';
import 'package:niman/src/ui/settings_area.dart';
import 'package:niman/src/ui/settings_convert.dart';
import 'package:niman/src/ui/settings_keys.dart';
import 'package:niman/src/ui/settings_rows.dart';
import 'package:niman/src/ui/settings_rows_section.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:path/path.dart' as p;

/// The Convert section of Import, convert, export: the note on screen and the
/// library (#1411), and a book or a saved web page picked outside it (#1138,
/// #1293, #1548) — the tree's menu, the reader's row and a drop convert one
/// already at hand.
final class SettingsConvertSection extends StatelessWidget {
  /// The rows that start [convert]'s conversions.
  const new({required this.convert, super.key});

  /// The shell's own conversions.
  final SettingsConvert convert;

  @override
  Widget build(BuildContext context) {
    final shown = convert.shownNote();
    return SettingsRowsSection(
      title: AppStrings.settingsSectionConvert,
      rows: [
        // Kept in its place with no note on screen.
        HighlightRow(
          key: SettingsKeys.exportNote,
          child: SettingsActionRow(
            title: AppStrings.convertCommand,
            description: shown == null
                ? null
                : p.posix.basenameWithoutExtension(shown),
            disabledNote: shown == null ? AppStrings.exportNoteOpenOne : null,
            onTap: () => unawaited(convert.convertNote(context)),
          ),
        ),
        HighlightRow(
          key: SettingsKeys.exportLibrary,
          child: SettingsActionRow(
            title: AppStrings.convertLibraryCommand,
            onTap: () => unawaited(convert.convertLibrary(context)),
          ),
        ),
        HighlightRow(
          key: SettingsKeys.epubConvert,
          child: SettingsActionRow(
            title: AppStrings.convertBookCommand,
            onTap: () =>
                unawaited(convert.pickAndConvert(context, page: false)),
          ),
        ),
        HighlightRow(
          key: SettingsKeys.htmlConvert,
          child: SettingsActionRow(
            title: AppStrings.convertPageCommand,
            onTap: () => unawaited(convert.pickAndConvert(context, page: true)),
          ),
        ),
      ],
    );
  }
}
