import 'package:niman/src/library/session.dart';
import 'package:niman/src/ui/strings.dart';

/// What the lists of the settings search's rows (#104) share: the library
/// the values are read from, and the wording every area uses.
final class SettingsSearchScope {
  /// A scope over [controller]'s library.
  const new({required this.controller, this.managesAttachments = false});

  /// The library whose settings the values read.
  final LibrarySession controller;

  /// Whether the shell opens the attachment manager from here (#1580).
  final bool managesAttachments;

  /// The result line of a switch that is [on].
  String onOff({required bool on}) =>
      on ? AppStrings.settingsToggleOn : AppStrings.settingsToggleOff;
}
