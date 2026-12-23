import 'package:flutter/material.dart';
import 'package:niman/src/library/session.dart';
import 'package:niman/src/ui/settings_area.dart';
import 'package:niman/src/ui/settings_convert.dart';
import 'package:niman/src/ui/settings_convert_section.dart';
import 'package:niman/src/ui/settings_export.dart';
import 'package:niman/src/ui/settings_import_section.dart';
import 'package:niman/src/ui/strings.dart';

/// The Import, convert, export area of the settings: what comes into the
/// library, what it is turned into, and the paper it is printed on.
final class SettingsTransferScreen extends StatelessWidget {
  /// Creates the screen for [controller]'s library session.
  const new({
    required this.controller,
    this.convert,
    this.highlight,
    super.key,
  });

  /// The session of the library.
  final LibrarySession controller;

  /// The conversions the screen starts; null where no shell is wired, and the
  /// screen then has no Convert section.
  final SettingsConvert? convert;

  /// The row the settings search landed on, flashed once.
  final Key? highlight;

  @override
  Widget build(BuildContext context) {
    final convert = this.convert;
    return SettingsAreaShell(
      title: AppStrings.settingsAreaTransfer,
      controller: controller,
      library: true,
      highlight: highlight,
      body: ListView(
        padding: const EdgeInsets.only(bottom: 16),
        children: [
          SettingsImportSection(controller: controller),
          if (convert != null) SettingsConvertSection(convert: convert),
          SettingsExportSection(controller: controller),
        ],
      ),
    );
  }
}
