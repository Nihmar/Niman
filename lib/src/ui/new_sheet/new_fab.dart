/// The one `+` of the phone's places: the same widget on Home, Notes, Todo and
/// the Journal, so that it does not flicker as the place changes. A press and a
/// long press do the two things it has: the **New** sheet, and the place's own
/// thing at once. Which is which is the place's (`shell_phone_chrome.dart`).
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// The button.
final class NewFab extends StatelessWidget {
  /// A `+` that runs [onTap], named [label]; held, it runs [onHold], and says
  /// so to a screen reader as [holdLabel].
  const new({
    required this.onTap,
    required this.label,
    required this.onHold,
    required this.holdLabel,
    super.key,
  });

  /// What a press does.
  final VoidCallback onTap;

  /// The name of what a press does.
  final String label;

  /// What a long press does.
  final VoidCallback onHold;

  /// What a long press does, as a screen reader says it.
  final String holdLabel;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      onLongPress: onHold,
      onLongPressHint: holdLabel,
      child: GestureDetector(
        onLongPress: () {
          unawaited(HapticFeedback.mediumImpact());
          onHold();
        },
        // A tooltip's own long press would show beside the thing it makes.
        child: Tooltip(
          message: label,
          triggerMode: TooltipTriggerMode.manual,
          child: FloatingActionButton(
            key: const Key('new-note-fab'),
            heroTag: 'new-fab',
            onPressed: onTap,
            child: const Icon(Icons.add),
          ),
        ),
      ),
    );
  }
}
