/// Which notes have their format panel open (#1413), told to the wide shell:
/// the panel takes the soft keyboard's place, so the window's insets drop to
/// nothing while the note is still being written in.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// The format panels that are on screen, as a [bool]: whether any is.
///
/// The shell's `SoftKeyboardWatch` counts it as the keyboard being up. Panels
/// are told apart by their [report]er, so one note's panel going away does
/// not hide another's.
final class FormatPanelPresence extends ChangeNotifier
    implements ValueListenable<bool> {
  final Set<Object> _showing = {};

  @override
  bool get value => _showing.isNotEmpty;

  /// [source]'s panel is on screen, or no longer is.
  void report(Object source, {required bool showing}) {
    final was = value;
    if (showing ? !_showing.add(source) : !_showing.remove(source)) return;
    if (was != value) notifyListeners();
  }
}

/// Hands a [FormatPanelPresence] down to the panels below it.
final class FormatPanelScope extends InheritedWidget {
  /// Panels under [child] report to [presence].
  const new({required this.presence, required super.child, super.key});

  /// Who is told.
  final FormatPanelPresence presence;

  /// The presence above [context], or null where nothing watches (a phone's
  /// shell has no tree to give way).
  static FormatPanelPresence? maybeOf(BuildContext context) =>
      context.getInheritedWidgetOfExactType<FormatPanelScope>()?.presence;

  @override
  bool updateShouldNotify(FormatPanelScope oldWidget) =>
      presence != oldWidget.presence;
}
