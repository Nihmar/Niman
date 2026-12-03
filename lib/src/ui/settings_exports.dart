import 'package:flutter/widgets.dart';

/// The exports Settings → Export starts (#1411): the shell's own flows,
/// handed to the settings so that the area is a way into exporting, not
/// only the paper a PDF is printed on.
final class SettingsExports {
  /// Exports over the shell's flows: [shownNote] is the note on screen,
  /// [exportNote] and [exportLibrary] run an export over a [BuildContext]
  /// — the settings' own, so a dialog or a message shows over them.
  const new({
    required this.shownNote,
    required this.exportNote,
    required this.exportLibrary,
  });

  /// The library-relative path of the note on screen, or null when none is.
  final String? Function() shownNote;

  /// Exports the note on screen: asks the format and where it goes.
  final Future<void> Function(BuildContext context) exportNote;

  /// Exports the whole library as one zip or book.
  final Future<void> Function(BuildContext context) exportLibrary;
}
