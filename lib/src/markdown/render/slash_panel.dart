import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:niman/src/editor/context_menu_items.dart';
import 'package:niman/src/markdown/render/suggest_panel_parts.dart';
import 'package:niman/src/markdown/render/wikilink_panel.dart';

/// How many rows are in sight at once; the rest scroll. Fewer on a touch
/// screen, whose rows are taller and whose keyboard is up.
int _inSight(double rowHeight) => rowHeight > wikilinkPanelRowHeight ? 5 : 8;

/// The panel's height with [rows] rows, for the flip above the caret.
double slashPanelHeight(
  int rows, {
  required double rowHeight,
  required bool keys,
}) => math.min(rows, _inSight(rowHeight)) * rowHeight + (keys ? 27 : 0);

/// The rows of the `/` menu (#1465): each insert with its icon and its name.
final class SlashPanel extends StatefulWidget {
  /// Draws [items] with [selected] highlighted, filtered to [query].
  const new({
    required this.items,
    required this.selected,
    required this.query,
    required this.onPick,
    required this.rowHeight,
    required this.keys,
    super.key,
  });

  /// The rows, best match first.
  final List<ContextMenuAction> items;

  /// The row Enter takes.
  final int selected;

  /// What was typed after the `/`, for the bold run.
  final String query;

  /// Runs the row at the given index.
  final ValueChanged<int> onPick;

  /// The height of one row.
  final double rowHeight;

  /// Whether the footer names the keys.
  final bool keys;

  @override
  State<SlashPanel> createState() => _SlashPanelState();
}

final class _SlashPanelState extends State<SlashPanel> {
  final ScrollController _scroll = ScrollController();

  @override
  void didUpdateWidget(SlashPanel old) {
    super.didUpdateWidget(old);
    if (old.selected == widget.selected && old.items == widget.items) return;
    WidgetsBinding.instance.addPostFrameCallback((_) => _reveal());
  }

  /// Scrolls the selected row into sight, no further than it takes.
  void _reveal() {
    if (!mounted || !_scroll.hasClients) return;
    final position = _scroll.position;
    final top = widget.selected * widget.rowHeight;
    final lowest = top + widget.rowHeight - position.viewportDimension;
    final to = math.min(math.max(position.pixels, lowest), top);
    _scroll.jumpTo(
      to.clamp(position.minScrollExtent, position.maxScrollExtent),
    );
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final height = slashPanelHeight(
      widget.items.length,
      rowHeight: widget.rowHeight,
      keys: false,
    );
    return SuggestPanelFrame(
      key: const Key('slash-panel'),
      children: [
        SizedBox(
          height: height,
          child: Scrollbar(
            controller: _scroll,
            child: ListView.builder(
              controller: _scroll,
              padding: EdgeInsets.zero,
              itemExtent: widget.rowHeight,
              itemCount: widget.items.length,
              itemBuilder: (context, i) {
                final item = widget.items[i];
                return Semantics(
                  button: true,
                  selected: i == widget.selected,
                  child: SuggestPanelRow(
                    key: Key('slash-${item.id.replaceFirst('menu-', '')}'),
                    height: widget.rowHeight,
                    selected: i == widget.selected,
                    onTap: () => widget.onPick(i),
                    child: Row(
                      children: [
                        Icon(
                          item.icon,
                          size: 16,
                          color: scheme.onSurfaceVariant,
                        ),
                        const SizedBox(width: 9),
                        Expanded(
                          child: Text.rich(
                            suggestMatchSpan(
                              item.label,
                              widget.query,
                              TextStyle(
                                fontSize: 12.5,
                                color: scheme.onSurface,
                              ),
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ),
        if (widget.keys) const SuggestPanelFooter(),
      ],
    );
  }
}
