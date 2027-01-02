/// A form over the page: a sheet from the bottom edge under a thumb, a panel
/// beside the button that opened it where a pointer is.
///
/// A desktop never answers a click near the top of the window with a sheet
/// from the bottom (#712), and a dialog in the middle would cover the day the
/// form is about: the panel opens under its button, over a page that keeps
/// its colours. A click outside or Esc closes it.
library;

import 'package:flutter/material.dart';
import 'package:niman/src/ui/pointer_density.dart';
import 'package:niman/src/ui/theme/pointer_shapes.dart';

/// Builds the form for a sheet, or for a panel.
typedef FormPopoverBuilder = Widget Function(
  BuildContext context, {
  required bool sheet,
});

/// Shows [builder]'s form, and resolves with what it pops.
///
/// [anchor] is the button it opens from, in global coordinates
/// (`menuAnchorOf`); with none — a menu or a key opened it — the panel
/// stands in the middle of the window.
Future<T?> showFormPopover<T>(
  BuildContext context, {
  required FormPopoverBuilder builder,
  Rect? anchor,
}) {
  if (!pointerDense(Theme.of(context))) {
    return showModalBottomSheet<T>(
      context: context,
      isScrollControlled: true,
      // The sheet's head never goes under the status bar, and a keyboard
      // that leaves no room scrolls the form instead of pushing it off the
      // screen.
      useSafeArea: true,
      builder: (context) => Padding(
        padding: EdgeInsets.only(
          left: 12,
          right: 12,
          bottom: MediaQuery.viewInsetsOf(context).bottom + 12,
        ),
        child: SingleChildScrollView(child: builder(context, sheet: true)),
      ),
    );
  }
  final navigator = Navigator.of(context);
  final overlay = navigator.overlay!.context.findRenderObject()! as RenderBox;
  final at = anchor == null
      ? null
      : Rect.fromPoints(
          overlay.globalToLocal(anchor.topLeft),
          overlay.globalToLocal(anchor.bottomRight),
        );
  final themes = InheritedTheme.capture(from: context, to: navigator.context);
  return navigator.push(
    RawDialogRoute<T>(
      barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
      barrierColor: Colors.transparent,
      transitionDuration: const Duration(milliseconds: 120),
      transitionBuilder: (context, animation, _, child) =>
          FadeTransition(opacity: animation, child: child),
      pageBuilder: (context, _, _) => themes.wrap(
        CustomSingleChildLayout(
          delegate: _BesideAnchor(at, Directionality.of(context)),
          child: Builder(
            builder: (context) => Material(
              key: const Key('form-popover'),
              elevation: 8,
              color: Theme.of(context).colorScheme.surface,
              surfaceTintColor: Colors.transparent,
              shape: pointerPanelShape(Theme.of(context).colorScheme),
              clipBehavior: Clip.antiAlias,
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: builder(context, sheet: false),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

/// Under the anchor with the starts aligned, pushed back inside the window
/// where there is no room; in the middle without one.
final class _BesideAnchor extends SingleChildLayoutDelegate {
  const new(this.anchor, this.direction);

  final Rect? anchor;
  final TextDirection direction;

  static const double _width = 480;
  static const double _gap = 6;
  static const double _margin = 16;

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) {
    final room = constraints.deflate(const EdgeInsets.all(_margin));
    return BoxConstraints(
      minWidth: _width.clamp(0, room.maxWidth),
      maxWidth: _width.clamp(0, room.maxWidth),
      maxHeight: room.maxHeight,
    );
  }

  @override
  Offset getPositionForChild(Size size, Size child) {
    final anchor = this.anchor;
    if (anchor == null) return size.center(-child.center(Offset.zero));
    final x = direction == TextDirection.ltr
        ? anchor.left
        : anchor.right - child.width;
    return Offset(
      x.clamp(_margin, size.width - _margin - child.width),
      (anchor.bottom + _gap).clamp(
        _margin,
        size.height - _margin - child.height,
      ),
    );
  }

  @override
  bool shouldRelayout(_BesideAnchor old) =>
      anchor != old.anchor || direction != old.direction;
}
