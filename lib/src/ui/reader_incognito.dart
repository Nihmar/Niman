/// Reading in incognito, as a reader's pane has it: the mode turned on and
/// off, the way back to the place the file was left at, and the sign that it
/// is on. What it keeps from being written is `ReadingTracker`'s to say.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:niman/src/reading/book_location.dart';
import 'package:niman/src/reading/incognito_reading.dart';
import 'package:niman/src/reading/reading_tracker.dart';
import 'package:niman/src/ui/strings.dart';

/// The mode off, and what turns it on.
const IconData incognitoIcon = Icons.visibility_off_outlined;

/// The mode on: filled, as every state that is on.
const IconData incognitoOnIcon = Icons.visibility_off;

/// The incognito of the file one pane shows. It notifies when the mode
/// changes, whoever changed it.
final class ReaderIncognito extends ChangeNotifier {
  /// The incognito of the file [tracker] follows; [show] takes the view to a
  /// place of it, its start when null, and answers where it went.
  new({required this.tracker, required this.show}) {
    IncognitoReading.shared.addListener(_onMode);
  }

  /// What follows the reader through the file shown now.
  final ReadingTracker Function() tracker;

  /// Takes the view to a place, or to the start.
  final FutureOr<BookLocation?> Function(BookLocation? place) show;

  bool _was = false;
  bool _disposed = false;

  /// Whether the file is read in incognito.
  bool get on {
    final id = tracker().id;
    return id != null && IncognitoReading.shared.isOn(id);
  }

  /// Whether the file keeps a place at all: one that keeps none has nothing
  /// to keep back.
  bool get offered => tracker().id != null;

  void _onMode() {
    final now = on;
    // Ended by something else than this pane, which would have the tracker
    // told: the reading was in incognito, and the view goes back.
    if (_was && !now && tracker().readIncognito) unawaited(_goBack());
    if (_was == now) return;
    _was = now;
    notifyListeners();
  }

  /// Turns the mode on; or off, asking first where to go on from when the
  /// reader has moved meanwhile.
  Future<void> toggle(BuildContext context) async {
    final tracker = this.tracker();
    final id = tracker.id;
    if (id == null) return;
    if (!on) return IncognitoReading.shared.start(id);
    final strayed = await tracker.strayed();
    if (!context.mounted || _disposed || tracker != this.tracker()) return;
    if (!strayed) return tracker.stayHere(keep: false);
    final keep = await _ask(context);
    if (keep == null || _disposed || tracker != this.tracker() || !on) return;
    keep ? tracker.stayHere(keep: true) : await _goBack();
  }

  Future<void> _goBack() async {
    final tracker = this.tracker();
    final left = await tracker.goBack();
    if (_disposed || tracker != this.tracker()) return;
    tracker.placed(await show(left));
  }

  /// Whether to go on from here, or back; null when it was dismissed.
  Future<bool?> _ask(BuildContext context) => showDialog<bool>(
    context: context,
    builder: (context) {
      Widget answer(String key, String label, {bool? keep}) => TextButton(
        key: Key(key),
        onPressed: () => Navigator.of(context).pop(keep),
        child: Text(label),
      );
      return AlertDialog(
        key: const Key('incognito-ask'),
        title: Text(AppStrings.incognitoStop),
        content: Text(AppStrings.incognitoAsk),
        actions: [
          answer('incognito-cancel', AppStrings.actionCancel),
          answer('incognito-stay', AppStrings.incognitoGoOn, keep: true),
          answer('incognito-back', AppStrings.incognitoGoBack, keep: false),
        ],
      );
    },
  );

  /// The sign that the mode is on, over the page; null while it is off.
  /// [small] where the page has the whole screen.
  Widget? sign(BuildContext context, {bool small = false}) => !on
      ? null
      : small
      ? const IncognitoBadge()
      : IncognitoStrip(onStop: () => unawaited(toggle(context)));

  /// The button a row of icons has for the mode.
  Widget button(BuildContext context) => IconButton(
    key: const Key('incognito-button'),
    tooltip: on ? AppStrings.incognitoStop : AppStrings.incognitoRead,
    isSelected: on,
    icon: const Icon(incognitoIcon),
    selectedIcon: const Icon(incognitoOnIcon),
    visualDensity: VisualDensity.compact,
    onPressed: offered ? () => unawaited(toggle(context)) : null,
  );

  @override
  void dispose() {
    _disposed = true;
    IncognitoReading.shared.removeListener(_onMode);
    // A book of no library is on a screen of its own, and closed with it; a
    // library's is open as long as its tab is.
    final id = tracker().id;
    if (id != null && id.root == null) IncognitoReading.shared.end(id);
    super.dispose();
  }
}

/// The strip over a file read in incognito: what that means, and the way out.
final class IncognitoStrip extends StatelessWidget {
  /// The strip; [onStop] turns the mode off.
  const new({required this.onStop, super.key});

  /// Turns the mode off.
  final VoidCallback onStop;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ink = theme.colorScheme.onSecondaryContainer;
    return Material(
      key: const Key('incognito-strip'),
      color: theme.colorScheme.secondaryContainer,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        child: Row(
          children: [
            Icon(incognitoOnIcon, size: 20, color: ink),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                AppStrings.incognitoOn,
                style: theme.textTheme.labelLarge?.copyWith(color: ink),
              ),
            ),
            TextButton(
              key: const Key('incognito-stop'),
              onPressed: onStop,
              child: Text(AppStrings.incognitoTurnOff),
            ),
          ],
        ),
      ),
    );
  }
}

/// The sign in full screen: an icon in the page's corner, that takes no touch
/// from it.
final class IncognitoBadge extends StatelessWidget {
  /// The sign.
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return IgnorePointer(
      child: Container(
        key: const Key('incognito-badge'),
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          color: colors.secondaryContainer,
          shape: BoxShape.circle,
        ),
        child: Icon(
          incognitoOnIcon,
          size: 16,
          color: colors.onSecondaryContainer,
          semanticLabel: AppStrings.incognitoOn,
        ),
      ),
    );
  }
}
