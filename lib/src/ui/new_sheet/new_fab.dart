/// The one `+` of the phone's places: the same widget on Home, Notes, Todo and
/// the Journal, so that it does not flicker as the place changes. A press
/// opens the **New** sheet; a long press makes the place's own thing at once.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:niman/src/ui/strings.dart';

/// The button.
final class NewFab extends StatelessWidget {
  /// A `+` that opens the sheet through [onNew]; held, it runs [onOwn], and
  /// says so to a screen reader as [ownLabel].
  const new({
    required this.onNew,
    required this.onOwn,
    required this.ownLabel,
    super.key,
  });

  /// Opens the sheet.
  final VoidCallback onNew;

  /// Makes the place's own item.
  final VoidCallback onOwn;

  /// What a long press makes, as a screen reader says it.
  final String ownLabel;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      onLongPress: onOwn,
      onLongPressHint: ownLabel,
      child: GestureDetector(
        onLongPress: () {
          unawaited(HapticFeedback.mediumImpact());
          onOwn();
        },
        // A tooltip's own long press would show beside the thing it makes.
        child: Tooltip(
          message: AppStrings.newItemTooltip,
          triggerMode: TooltipTriggerMode.manual,
          child: FloatingActionButton(
            key: const Key('new-note-fab'),
            heroTag: 'new-fab',
            onPressed: onNew,
            child: const Icon(Icons.add),
          ),
        ),
      ),
    );
  }
}
