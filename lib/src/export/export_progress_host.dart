/// Where an export's progress shows (#712): a modal surface that holds the
/// window on a phone, and on a desktop a card in the window's corner that
/// holds nothing — the note stays to be written in while a long PDF is drawn.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:niman/src/ui/pointer_density.dart';

/// Shows the progress [build] draws until [done] completes. [build] is
/// told whether it is a modal surface, which closes itself, or a card,
/// which this takes down. With [sheet] the phone surface is a bottom sheet,
/// as the app's panels are; otherwise it is a centered dialog.
void showExportProgress(
  BuildContext context, {
  required Future<void> done,
  required Widget Function(BuildContext context, {required bool modal}) build,
  bool sheet = false,
}) {
  if (!pointerDense(Theme.of(context))) {
    if (sheet) {
      final scheme = Theme.of(context).colorScheme;
      unawaited(
        showModalBottomSheet<void>(
          context: context,
          isScrollControlled: true,
          isDismissible: false,
          enableDrag: false,
          // No handle: it drags nothing here, and to a screen reader it is a
          // button that closes the sheet, with the run's only Stop.
          showDragHandle: false,
          useSafeArea: true,
          useRootNavigator: true,
          backgroundColor: scheme.surface,
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
          ),
          builder: (context) => build(context, modal: true),
        ),
      );
    } else {
      unawaited(
        showDialog<void>(
          context: context,
          barrierDismissible: false,
          builder: (context) => build(context, modal: true),
        ),
      );
    }
    return;
  }
  final overlay = Overlay.of(context, rootOverlay: true);
  final card = OverlayEntry(
    builder: (context) => Positioned(
      right: 16,
      bottom: 16,
      child: ConstrainedBox(
        key: const Key('export-progress-card'),
        constraints: const BoxConstraints(maxWidth: 420),
        // The dialog's own margins are for the middle of a window.
        child: MediaQuery.removeViewInsets(
          context: context,
          child: Theme(
            data: Theme.of(context).copyWith(
              dialogTheme: Theme.of(context).dialogTheme
                  .copyWith(insetPadding: EdgeInsets.zero),
            ),
            child: build(context, modal: false),
          ),
        ),
      ),
    ),
  );
  overlay.insert(card);
  void remove(Object? _) {
    // Out of the overlay whether or not a frame has built it: an export over
    // before the next frame leaves an entry that is in the overlay's list and
    // not yet mounted, and one still in it cannot be disposed.
    card
      ..remove()
      ..dispose();
  }

  unawaited(done.then(remove, onError: remove));
}
