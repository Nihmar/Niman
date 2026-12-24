import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:niman/src/editor/toolbar_item.dart';
import 'package:niman/src/ui/action_sheet.dart';
import 'package:niman/src/ui/format_panel_button.dart';
import 'package:niman/src/ui/format_panel_grid.dart';
import 'package:niman/src/ui/format_panel_tabs.dart';
import 'package:niman/src/ui/format_popover_state.dart';
import 'package:niman/src/ui/strings.dart';

/// The desktop's format panel (#1413): a button at the end of the dense
/// toolbar row and, while it is open, a popover under it holding the same
/// three tabs the phone's panel has, in dense form.
///
/// There is no keyboard to give way, so nothing about the editor changes
/// while it is open. Its controls take no focus, so the editor keeps its
/// caret and selection and a press runs on them; a click away from the
/// popover or Esc closes it.
final class FormatPanelPopover extends StatefulWidget {
  /// The popover of [state], pressing through [actions] and [menus] and lit
  /// by [active].
  const new({
    required this.state,
    required this.actions,
    required this.menus,
    required this.active,
    super.key,
  });

  /// Whether the popover is open, and its tab.
  final FormatPopoverState state;

  /// What each control does.
  final Map<ToolbarItem, VoidCallback> actions;

  /// The controls that open a menu, handed the item's place.
  final Map<ToolbarItem, ValueChanged<Rect?>> menus;

  /// The formats on at the caret.
  final Set<ToolbarItem> active;

  @override
  State<FormatPanelPopover> createState() => _FormatPanelPopoverState();
}

final class _FormatPanelPopoverState extends State<FormatPanelPopover>
    with WidgetsBindingObserver {
  /// The popover's width: the design's, less what a narrow window cannot give.
  static const double _width = 380;

  /// The room kept between the popover and the window's edge, and between it
  /// and the button.
  static const double _margin = 8;
  static const double _gap = 6;

  final OverlayPortalController _portal = OverlayPortalController();

  /// What the button and the popover are together: a click on either is not
  /// a click away.
  final Object _group = Object();

  bool _showing = false;

  @override
  void initState() {
    super.initState();
    widget.state.attach();
    widget.state.addListener(_sync);
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    FocusManager.instance.removeEarlyKeyEventHandler(_onKey);
    widget.state.removeListener(_sync);
    widget.state.detach();
    super.dispose();
  }

  /// A window that moves under the popover leaves it where it was.
  @override
  void didChangeMetrics() => widget.state.close();

  void _sync() {
    if (!mounted) return;
    final open = widget.state.isOpen;
    if (open != _showing) {
      _showing = open;
      if (open) {
        _portal.show();
        FocusManager.instance.addEarlyKeyEventHandler(_onKey);
      } else {
        _portal.hide();
        FocusManager.instance.removeEarlyKeyEventHandler(_onKey);
      }
    }
    setState(() {});
  }

  /// Esc closes the popover and does nothing else: it is heard before the
  /// editor, which holds the keyboard, and before the rows marked in the tree.
  KeyEventResult _onKey(KeyEvent event) {
    if (event is! KeyDownEvent ||
        event.logicalKey != LogicalKeyboardKey.escape) {
      return KeyEventResult.ignored;
    }
    widget.state.close();
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    return OverlayPortal(
      controller: _portal,
      overlayChildBuilder: _popover,
      child: TapRegion(
        groupId: _group,
        child: FormatPanelButton(
          open: state.isOpen,
          dense: true,
          onPressed: state.toggle,
        ),
      ),
    );
  }

  /// The popover, under the button and right-aligned with it, kept inside the
  /// window.
  Widget _popover(BuildContext overlayContext) {
    final overlay = Overlay.of(overlayContext).context.findRenderObject();
    final anchor = menuAnchorOf(context);
    if (overlay is! RenderBox || anchor == null) return const SizedBox.shrink();
    final end = overlay.globalToLocal(anchor.bottomRight);
    final width = _width.clamp(0, overlay.size.width - 2 * _margin).toDouble();
    final left = (end.dx - width).clamp(
      _margin,
      overlay.size.width - width - _margin,
    );
    final state = widget.state;
    final theme = Theme.of(context);
    return Positioned(
      left: left,
      top: end.dy + _gap,
      width: width,
      child: TapRegion(
        groupId: _group,
        onTapOutside: (_) => state.close(),
        child: ExcludeFocus(
          child: Semantics(
            container: true,
            label: AppStrings.formatPanelOpen,
            child: Material(
              key: const Key('format-popover'),
              elevation: 6,
              color: theme.colorScheme.surfaceContainerHigh,
              borderRadius: BorderRadius.circular(14),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(10, 10, 10, 12),
                child: ListenableBuilder(
                  listenable: state,
                  builder: (context, _) => Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      FormatPanelTabs(
                        current: state.tab,
                        onSelected: state.select,
                        dense: true,
                      ),
                      const SizedBox(height: 10),
                      FormatPanelGrid(
                        tab: state.tab,
                        actions: widget.actions,
                        menus: widget.menus,
                        active: widget.active,
                        dense: true,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
