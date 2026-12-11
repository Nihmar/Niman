import 'package:flutter/material.dart';
import 'package:niman/src/history/history_manifest.dart';
import 'package:niman/src/library/session.dart';
import 'package:niman/src/ui/diff/diff_view.dart';
import 'package:niman/src/ui/history/versions_compare_screen.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:niman/src/ui/window_controller.dart';

/// Which two versions of a note are being picked to compare (#1467): the
/// state the history page and the dock's History pane share, so both pick the
/// same way and open the same [VersionsCompareScreen].
final class VersionPicker extends ChangeNotifier {
  bool _comparing = false;
  final List<int> _picked = [];

  /// Whether versions are being picked.
  bool get comparing => _comparing;

  /// The version numbers picked, in the order they were.
  List<int> get picked => List.unmodifiable(_picked);

  /// Whether two are picked: the comparison can run.
  bool get ready => _picked.length == 2;

  /// Whether version [number] is one of the picked.
  bool isPicked(int number) => _picked.contains(number);

  /// Starts picking, or stops and lets go of what was picked.
  void toggle() {
    _comparing = !_comparing;
    _picked.clear();
    notifyListeners();
  }

  /// Picks [number], or lets it go when it was picked; a third pick lets go
  /// of the first.
  void pick(int number) {
    if (!_picked.remove(number)) {
      if (_picked.length == 2) _picked.removeAt(0);
      _picked.add(number);
    }
    notifyListeners();
  }

  /// Opens the two picked versions of [manifest] against each other, the
  /// older first, as a page over [context]'s route.
  Future<void> compare(
    BuildContext context, {
    required NoteOperations ops,
    required String path,
    required HistoryManifest manifest,
    WindowController? window,
    DateTime Function() now = DateTime.now,
    DiffComputer compute = computeDiff,
  }) {
    final two = [
      for (final number in [..._picked]..sort()) manifest.version(number)!,
    ];
    return Navigator.push<void>(
      context,
      MaterialPageRoute(
        builder: (context) => VersionsCompareScreen(
          ops: ops,
          path: path,
          older: two.first,
          newer: two.last,
          window: window,
          now: now,
          compute: compute,
        ),
      ),
    );
  }
}

/// The row that starts and runs a comparison of two versions: the toggle,
/// what to do while picking, and **Compare** once two are picked.
final class VersionCompareBar extends StatelessWidget {
  /// The bar of [picker]; [onRun] opens the comparison.
  const new({required this.picker, required this.onRun, super.key});

  /// What is being picked.
  final VersionPicker picker;

  /// Runs the comparison of the two picked.
  final VoidCallback onRun;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListenableBuilder(
      listenable: picker,
      builder: (context, _) => Padding(
        key: const Key('history-compare-bar'),
        padding: const EdgeInsets.fromLTRB(8, 4, 16, 0),
        child: Row(
          children: [
            IconButton(
              key: const Key('history-compare-toggle'),
              tooltip: AppStrings.historyCompareTooltip,
              isSelected: picker.comparing,
              icon: const Icon(Icons.compare_arrows),
              onPressed: picker.toggle,
            ),
            Expanded(
              child: picker.comparing
                  ? Text(
                      AppStrings.historyComparePick,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    )
                  : const SizedBox.shrink(),
            ),
            if (picker.comparing)
              FilledButton(
                key: const Key('history-compare-run'),
                onPressed: picker.ready ? onRun : null,
                child: Text(AppStrings.historyCompareAction),
              ),
          ],
        ),
      ),
    );
  }
}
