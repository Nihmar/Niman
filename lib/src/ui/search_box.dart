/// The box that stands for the palette in the window's chrome: a magnifier, the
/// words *Search or run* and the key of Go to note, outlined, in the title bar
/// or at the end of the panes' tab row. It is never a field: it opens the
/// palette, and the typing is there.
library;

import 'package:flutter/material.dart';
import 'package:niman/src/ui/app_shortcuts.dart';
import 'package:niman/src/ui/key_map.dart';
import 'package:niman/src/ui/keyboard_presence.dart';
import 'package:niman/src/ui/note_tab_bar.dart';
import 'package:niman/src/ui/pointer_density.dart';
import 'package:niman/src/ui/strings.dart';

/// Where the palette hangs from: the box's rectangle, in the window.
typedef OpenSearch = void Function(Rect box);

/// The box, or the magnifier alone where it has no room.
final class SearchBox extends StatelessWidget {
  /// The box; [compact] draws the magnifier alone. A thumb's box is as tall as
  /// a thumb's target.
  const new({
    required this.onOpen,
    this.compact = false,
    this.width = fullWidth,
    super.key,
  });

  /// How wide the box runs in the title bar, from its edge to the menu.
  static const double fullWidth = 250;

  /// How wide the magnifier alone is.
  static const double compactWidth = 36;

  /// How wide a panes' tab row has to be for the box there to be whole: a
  /// narrower one leaves the tabs the room and the box the magnifier.
  static const double paneRowRoom = 720;

  /// The box's width in a panes' tab row, where the key is not shown.
  static const double paneRowWidth = 150;

  /// What the tab row of the title bar keeps beside the whole box: two tabs
  /// at the width they have, a pinned chip and the row's two buttons. That is
  /// nearly twice the box's own width, so the tabs always have the larger part
  /// and the box shrinks to its magnifier before they give.
  static const double tabsRoom = 480;

  /// What a tab row has to keep, whatever the box: its two buttons and the
  /// least of the filler. A row with less shows no box at all.
  static double leastRow({required bool touch}) =>
      NoteTabBar.minWidth(touch: touch) + NoteTabBar.minFiller;

  /// Which box a tab row [rowWidth] wide is given, or null for none: whole in
  /// the title bar where it leaves the tabs [tabsRoom], and in a row of the
  /// panes from [paneRowRoom]; the magnifier where the tabs would have less;
  /// none where it would take what the tab row itself needs. [chrome] is the
  /// panes' row, [touch] a thumb's.
  static ({bool compact, double width})? fit(
    double rowWidth, {
    required bool chrome,
    required bool touch,
  }) {
    final magnifier = touch ? thumbTarget + 8 : compactWidth;
    if (rowWidth - magnifier < leastRow(touch: touch)) return null;
    final whole = chrome
        ? rowWidth >= paneRowRoom
        : rowWidth - fullWidth >= tabsRoom;
    return (compact: !whole, width: chrome ? paneRowWidth : fullWidth);
  }

  /// Opens the palette under the box.
  final OpenSearch onOpen;

  /// How wide the box is while it is not [compact].
  final double width;

  /// Whether only the magnifier shows.
  final bool compact;

  void _open(BuildContext context) {
    final box = context.findRenderObject();
    if (box is! RenderBox || !box.attached) return;
    onOpen(box.localToGlobal(Offset.zero) & box.size);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final thumb = thumbDense(theme);
    return ValueListenableBuilder<KeyMap>(
      // The key is remappable (#159): the box shows the one that runs Go to
      // note now.
      valueListenable: AppKeyMap.current,
      builder: (context, keyMap, _) {
        final keys = keyMap.bindingOf(AppCommand.goToNote);
        final label = AppStrings.searchBoxLabel;
        final tooltip = tooltipWithKeys(label, keys);
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Tooltip(
            message: tooltip,
            child: Semantics(
              button: true,
              label: tooltip,
              excludeSemantics: true,
              child: Builder(
                // The box's own rectangle is where the palette hangs from.
                builder: (box) => InkWell(
                  key: const Key('search-box'),
                  borderRadius: BorderRadius.circular(8),
                  onTap: () => _open(box),
                  child: Container(
                    // The box without the room round it; a thumb's magnifier is
                    // a whole target.
                    width: compact
                        ? (thumb ? thumbTarget : compactWidth - 8)
                        : width - 8,
                    constraints: BoxConstraints(
                      minHeight: thumb ? thumbTarget : 28,
                    ),
                    padding: EdgeInsets.symmetric(horizontal: compact ? 0 : 10),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
                      border: compact
                          ? null
                          : Border.all(color: scheme.outlineVariant),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.search,
                          size: 18,
                          color: scheme.onSurfaceVariant,
                        ),
                        if (!compact) ...[
                          const SizedBox(width: 8),
                          Flexible(
                            child: Text(
                              label,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.labelMedium?.copyWith(
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                          ),
                          if (keys != null &&
                              KeyboardPresence.shared.attached) ...[
                            const SizedBox(width: 8),
                            Text(
                              describeActivator(keys),
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
