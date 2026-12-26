import 'package:flutter/material.dart';
import 'package:niman/src/editor/format_on.dart';
import 'package:niman/src/ui/action_sheet.dart';
import 'package:niman/src/ui/pointer_menu.dart';

/// One button of the editor toolbar (T-UI-08).
final class EditorToolbarButton {
  /// Creates a toolbar button definition.
  const new({
    required this.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.onPressedAt,
    this.label,
    this.toggles = false,
    this.active = false,
    this.enabled = true,
    this.group,
  });

  /// The button's widget key (tests identify buttons by it).
  final Key key;

  /// The button's icon.
  final IconData icon;

  /// The button's long-press tooltip.
  final String tooltip;

  /// What a screen reader calls the button: its name without the keys the
  /// tooltip adds. Null reads the [tooltip].
  final String? label;

  /// Whether the button is an on/off one, and says so to a screen reader:
  /// pressed while [active]. A button that only runs — an indent, an
  /// insert — has no state to report (#1413).
  final bool toggles;

  /// The button's action.
  final VoidCallback onPressed;

  /// A button that opens a menu runs this instead of [onPressed], handed
  /// the place on screen it was pressed in — the button, or the overflow
  /// button holding it — for a pointer's menu to grow from (#780).
  final ValueChanged<Rect?>? onPressedAt;

  /// The button as a screen reader meets it: named, a button, and on or off
  /// where it toggles. [child] is drawn; what it holds is left out.
  Widget semantics({required Widget child, VoidCallback? onTap}) => Semantics(
    button: true,
    enabled: enabled,
    toggled: toggles ? active : null,
    label: label ?? tooltip,
    onTap: onTap,
    excludeSemantics: true,
    child: child,
  );

  /// Runs the button's action as pressed in [context]'s widget.
  void pressIn(BuildContext context) => switch (onPressedAt) {
    final at? => at(menuAnchorOf(context)),
    null => onPressed(),
  };

  /// Whether the format is on at the caret: the button stays pressed until
  /// it is toggled off, the way a word processor's toolbar behaves
  /// (T-WYS-06). The source editor leaves it false.
  final bool active;

  /// Whether the button can be pressed. One that cannot — Undo with nothing
  /// to undo — keeps its place, greyed, so nothing moves under a thumb
  /// already on it.
  final bool enabled;

  /// The button's kind; a dense toolbar draws a divider wherever two
  /// neighbours' kinds differ (#173). Null never divides.
  final Object? group;
}

/// The dense (desktop) toolbar's height: icon 18 px with 7 px padding above
/// and below.
///
/// Shared with the pinned section's heading, whose row matches it so the
/// two top bars line up across panes (user, 2026-09-09). Pinned here
/// (rather than derived) so a padding tweak cannot silently misalign them.
const double editorToolbarHeight = 32;

/// The touch toolbar's height, in every state — keyboard up or format panel
/// open (#1413): Material's 48 dp, a real target for a thumb. The icons stay
/// 20 px.
const double touchToolbarHeight = kMinInteractiveDimension;

/// The editor formatting toolbar (T-UI-08): a horizontally scrollable row
/// of buttons at the bottom (no scrollbar). The buttons are non-focusable
/// so tapping one never takes focus from the editor (the keyboard stays
/// up). Dumb: the owner supplies the buttons and applies the markdown
/// commands (editor/md_editing.dart) through the controller.
final class EditorToolbar extends StatelessWidget {
  /// Creates the toolbar; [buttons] scroll horizontally when they overflow.
  const new({
    required this.buttons,
    this.dense = false,
    this.fill,
    this.pinned,
    super.key,
  });

  /// The toolbar buttons, in display order.
  final List<EditorToolbarButton> buttons;

  /// What takes the room between the buttons and the pinned end, behind a
  /// divider: the format panel's tabs (#1413). It is given all the width the
  /// buttons leave — they take their own and no more, so the pinned end stands
  /// where it stood without a fill — and is never scrolled.
  final Widget? fill;

  /// What sits at the row's end, outside the part that scrolls, behind a
  /// divider: the format panel's button (#1413).
  final Widget? pinned;

  /// The desktop's toolbar (#173): smaller targets than a thumb needs,
  /// and a divider between kinds of button. The phone's stays full size
  /// — it rides the keyboard, under a finger.
  final bool dense;

  /// The row's height: [editorToolbarHeight], or a thumb's.
  double get _height => dense ? editorToolbarHeight : touchToolbarHeight;

  /// The icons' size.
  double get _iconSize => dense ? 18.0 : 20.0;

  /// The space around a button's pill: none on a dense bar, where the pill
  /// is the button; on a touch bar the button is the whole 48 dp row and the
  /// pill sits inside it.
  EdgeInsets get _margin => dense
      ? EdgeInsets.zero
      : const EdgeInsets.symmetric(horizontal: 2, vertical: 6);

  /// The padding between a button's pill and its icon.
  EdgeInsets get _pad => dense
      ? const EdgeInsets.symmetric(horizontal: 6, vertical: 7)
      : const EdgeInsets.symmetric(horizontal: 10, vertical: 8);

  /// The width one button takes: its margin, padding and icon.
  double get _itemWidth => _margin.horizontal + _pad.horizontal + _iconSize;

  /// The width a divider takes: a line and the margin on either side.
  static const double _dividerWidth = 1 + 5 * 2;

  /// Whether a divider stands before [index].
  bool _divides(int index) =>
      dense &&
      index > 0 &&
      buttons[index].group != null &&
      buttons[index - 1].group != null &&
      buttons[index].group != buttons[index - 1].group;

  /// How many buttons fit in [width], room kept for the overflow button
  /// when the rest do not.
  int _fitCount(double width) {
    if (!dense) return buttons.length;
    var used = 0.0;
    for (var count = 0; count < buttons.length; count++) {
      final divider = count > 0 && _divides(count) ? _dividerWidth : 0.0;
      final remaining = buttons.length - count - 1;
      // Showing this button means, while others are left, also showing the
      // overflow button that holds them.
      final reserve = remaining > 0 ? _itemWidth : 0.0;
      if (used + divider + _itemWidth + reserve > width) return count;
      used += divider + _itemWidth;
    }
    return buttons.length;
  }

  @override
  Widget build(BuildContext context) {
    final body = LayoutBuilder(
      builder: (context, constraints) {
        final fit = _fitCount(constraints.maxWidth);
        if (fit == buttons.length) return _row(context);
        // A pointer's toolbar puts what does not fit behind an overflow
        // menu (#712), where a swipe would hide it; a phone keeps the
        // horizontal scroll.
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (fit > 0) Flexible(child: _row(context, take: fit)),
            _overflow(context, from: fit),
          ],
        );
      },
    );
    final fill = this.fill;
    final pinned = this.pinned;
    return SizedBox(
      height: _height,
      child: fill == null && pinned == null
          ? body
          : Row(
              children: [
                if (fill == null)
                  Expanded(child: body)
                else ...[
                  _row(context),
                  _divider(context),
                  Expanded(child: fill),
                ],
                if (pinned != null) ...[_divider(context), pinned],
              ],
            ),
    );
  }

  /// The line that sets a kind of button off from its neighbour.
  Widget _divider(BuildContext context) => Container(
    width: 1,
    height: 16,
    margin: const EdgeInsets.symmetric(horizontal: 5),
    color: Theme.of(context).dividerColor,
  );

  /// The buttons' row, all of them or the first [take].
  Widget _row(BuildContext context, {int? take}) {
    final theme = Theme.of(context);
    final shown = take == null ? buttons : buttons.take(take).toList();
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final (i, button) in shown.indexed) ...[
            if (dense &&
                i > 0 &&
                button.group != null &&
                shown[i - 1].group != null &&
                button.group != shown[i - 1].group)
              _divider(context),
            Tooltip(
              message: button.tooltip,
              child: Builder(
                builder: (context) => button.semantics(
                  onTap: button.enabled ? () => button.pressIn(context) : null,
                  child: InkWell(
                    key: button.key,
                    onTap: button.enabled
                        ? () => button.pressIn(context)
                        : null,
                    canRequestFocus: false,
                    child: Padding(
                      padding: _margin,
                      // The line is drawn inside the pill and takes no room:
                      // a format switched on moves nothing.
                      child: DecoratedBox(
                        decoration: button.active
                            ? BoxDecoration(
                                color: formatOnFill(theme.colorScheme),
                                border: Border.fromBorderSide(
                                  formatOnSide(theme.colorScheme),
                                ),
                                borderRadius: BorderRadius.circular(
                                  dense ? 6 : 10,
                                ),
                              )
                            : const BoxDecoration(),
                        child: Padding(
                          padding: _pad,
                          child: Icon(
                            button.icon,
                            size: _iconSize,
                            color: !button.enabled
                                ? theme.disabledColor
                                : button.active
                                ? theme.colorScheme.onSurface
                                : null,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  /// The trailing button holding [from] on: a menu of the buttons that
  /// did not fit, with their tooltips as labels.
  Widget _overflow(BuildContext context, {required int from}) {
    final theme = Theme.of(context);
    // The overflow button's own context: a menu one of its entries opens
    // grows from it, the button that was pressed.
    return Builder(builder: (anchor) => _overflowMenu(anchor, theme, from));
  }

  Widget _overflowMenu(BuildContext anchor, ThemeData theme, int from) {
    return MenuAnchor(
      key: const Key('editor-toolbar-overflow'),
      menuChildren: [
        for (final button in buttons.skip(from))
          Semantics(
            toggled: button.toggles ? button.active : null,
            child: MenuItemButton(
              key: button.key,
              onPressed: button.enabled ? () => button.pressIn(anchor) : null,
              // A format on at the caret reads as on here too (#788), as the
              // pressed button does in the row: the same tint, and a check
              // a menu row says "on" with.
              style: button.active
                  ? MenuItemButton.styleFrom(
                      backgroundColor: formatOnFill(theme.colorScheme),
                      foregroundColor: theme.colorScheme.onSurface,
                      iconColor: theme.colorScheme.onSurface,
                    )
                  : null,
              leadingIcon: Icon(button.icon, size: theme.menuIconSize),
              trailingIcon: button.active
                  ? Icon(Icons.check, size: theme.menuIconSize)
                  : null,
              child: Text(button.tooltip),
            ),
          ),
      ],
      builder: (context, controller, _) => Tooltip(
        message: MaterialLocalizations.of(context).showMenuTooltip,
        child: InkWell(
          onTap: () => controller.open(),
          canRequestFocus: false,
          child: Padding(
            padding: _margin,
            child: Container(
              padding: _pad,
              child: Icon(
                Icons.more_horiz,
                size: _iconSize,
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
