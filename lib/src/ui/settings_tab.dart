import 'package:flutter/material.dart';
import 'package:niman/src/core/settings/library_settings.dart';
import 'package:niman/src/library/session.dart';
import 'package:niman/src/ocr/ocr_installation.dart';
import 'package:niman/src/spellcheck/editor_spell_check.dart';
import 'package:niman/src/transcription/transcription_models.dart';
import 'package:niman/src/ui/device_shape.dart';
import 'package:niman/src/ui/keyboard_presence.dart';
import 'package:niman/src/ui/settings.dart';
import 'package:niman/src/ui/settings_areas.dart';
import 'package:niman/src/ui/settings_host.dart';
import 'package:niman/src/ui/settings_navigation.dart';
import 'package:niman/src/ui/settings_section_pane.dart';
import 'package:niman/src/ui/unsaved_notes.dart';

/// The Settings tab: the settings list without its own Scaffold — the
/// shell provides the app bar.
///
/// Wide (issue #172), it is two columns: the search and the areas on the
/// left, the selected area on the right — a window with room for both
/// shows them both, instead of navigating from one to the other. Narrow,
/// it is the phone's list, whose areas open as screens of their own.
final class SettingsTab extends StatefulWidget {
  /// Creates the settings tab.
  const new({
    required this.controller,
    this.unsaved,
    this.spellCheck,
    this.transcription,
    this.ocr,
    this.libraryRows = true,
    this.target,
    this.host = const SettingsHost(),
    super.key,
  });

  /// The session of the library whose settings this tab edits.
  final LibrarySession controller;

  /// The open notes, saved before the library leaves (#351): the switch
  /// screen the settings open saves them through it. Null where none is
  /// wired.
  final UnsavedTracker? unsaved;

  /// The editor's spelling state (T-PP-09), for its toggle; null hides it.
  final EditorSpellCheck? spellCheck;

  /// The installation's transcription models; null hides their section.
  final TranscriptionModels? transcription;

  /// What is installed for text recognition; null hides its area.
  final OcrInstallation? ocr;

  /// Whether Settings offers Switch library and Close library; the
  /// settings window leaves them to the library window (#203).
  final bool libraryRows;

  /// Where to open: an area and a row in it (#229); null opens the home.
  final SettingsTarget? target;

  /// What the Features area asks of the shell (#1109): the reminder count
  /// for its snackbar, and the introduction a normal open asked for.
  final SettingsHost host;

  /// The left column's width: the areas' names and the search, no more.
  static const double listWidth = 280;

  @override
  State<SettingsTab> createState() => _SettingsTabState();
}

final class _SettingsTabState extends State<SettingsTab> {
  final SettingsNavigation _navigation = SettingsNavigation();

  @override
  void dispose() {
    _navigation.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        // The pane's own room decides whether the list and a section fit
        // side by side, and a phone never shows them so, turned or not
        // (#849): its Settings is the list, then a page per area.
        if (constraints.maxWidth < wideBreakpoint || isPhone(context)) {
          return SettingsBody(
            controller: widget.controller,
            unsaved: widget.unsaved,
            spellCheck: widget.spellCheck,
            transcription: widget.transcription,
            ocr: widget.ocr,
            libraryRows: widget.libraryRows,
            target: widget.target,
            host: widget.host,
          );
        }
        return Row(
          children: [
            SizedBox(
              width: SettingsTab.listWidth,
              child: SettingsBody(
                controller: widget.controller,
                unsaved: widget.unsaved,
                spellCheck: widget.spellCheck,
                transcription: widget.transcription,
                ocr: widget.ocr,
                navigation: _navigation,
                libraryRows: widget.libraryRows,
                target: widget.target,
                host: widget.host,
              ),
            ),
            const VerticalDivider(width: 1),
            Expanded(
              child: SettingsSectionPane(
                navigation: _navigation,
                refresh: Listenable.merge([
                  widget.controller.librarySettings.features,
                  KeyboardPresence.shared,
                ]),
                areas: () => settingsAreas(
                  controller: widget.controller,
                  spellCheck: widget.spellCheck,
                  transcription: widget.transcription,
                  ocr: widget.ocr,
                  keyboardAttached: KeyboardPresence.shared.attached,
                  host: widget.host,
                  openArea: (area, row) =>
                      _navigation.select(area, highlight: row),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
