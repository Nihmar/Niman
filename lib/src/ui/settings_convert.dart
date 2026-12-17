import 'package:flutter/widgets.dart';

/// The conversions Settings starts (#1411, #1548): the shell's own flow,
/// handed to the settings so that the Export area is a way into converting,
/// not only the paper a PDF is printed on, and the Maintenance rows can
/// convert a book or a page picked there.
final class SettingsConvert {
  /// Converts over the shell's flow: [shownNote] is the note on screen,
  /// [convertNote], [convertLibrary] and [pickAndConvert] run a conversion over
  /// a [BuildContext] — the settings' own, so a dialog or a message shows over
  /// them.
  const new({
    required this.shownNote,
    required this.convertNote,
    required this.convertLibrary,
    required this.pickAndConvert,
  });

  /// The library-relative path of the note on screen, or null when none is.
  final String? Function() shownNote;

  /// Converts the note on screen: asks the format and where it goes.
  final Future<void> Function(BuildContext context) convertNote;

  /// Converts the whole library.
  final Future<void> Function(BuildContext context) convertLibrary;

  /// Asks for a book — or, with `page`, a saved web page — outside the
  /// library with the system's picker, and converts it.
  final Future<void> Function(BuildContext context, {required bool page})
  pickAndConvert;
}
