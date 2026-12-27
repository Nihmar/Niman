import 'package:flutter/widgets.dart';

/// One thing the bar over the drawing does to the selected part (#1583): a
/// button, or, with [choices], a menu.
final class SelectionAction {
  /// A button that says [label] and calls [onPressed], off without one.
  const new({
    required this.name,
    required this.label,
    required this.icon,
    required this.onPressed,
    this.isOn,
  }) : choices = const [],
       value = null;

  /// A menu of [choices], of which [value] is the one in force; without a
  /// [value] it is off.
  const new menu({
    required this.name,
    required this.label,
    required this.icon,
    required this.choices,
    required this.value,
  }) : onPressed = null,
       isOn = null;

  /// The end of its widget key, `selection-…`.
  final String name;

  /// What it says.
  final String label;

  /// Its picture.
  final Widget icon;

  /// What the button does.
  final VoidCallback? onPressed;

  /// What the menu offers, or empty for a button.
  final List<SelectionChoice> choices;

  /// Whether what a press turns on and off is on, or null for a button that
  /// does no such thing.
  final bool? isOn;

  /// The label of the choice in force, empty for a menu that has none, or
  /// null when it is off.
  final String? value;

  /// What it says with the choice in force.
  String get fullLabel =>
      value == null || value!.isEmpty ? label : '$label: $value';
}

/// One choice of a [SelectionAction]'s menu.
final class SelectionChoice {
  /// The choice that says [label] and calls [onChosen].
  const new({
    required this.label,
    required this.onChosen,
    this.icon,
    this.isCurrent,
  });

  /// What it says.
  final String label;

  /// Makes the choice.
  final VoidCallback onChosen;

  /// Its picture, or null.
  final Widget? icon;

  /// Whether it is the one in force; null where its label says so.
  final bool? isCurrent;
}
