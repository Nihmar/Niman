import 'package:flutter/material.dart';

/// One round **+** handle, centred on [center] of the preview, with a 48 dp
/// target.
final class PlusHandle extends StatelessWidget {
  /// A handle named [label]; with [onDrag] it can also be dragged, which
  /// [hint] says.
  const new({
    required this.center,
    required this.label,
    required this.onPressed,
    this.hint,
    this.onDrag,
    this.onDrop,
    this.onDragCancel,
    super.key,
  });

  /// Where it stands, in the preview's own coordinates.
  final Offset center;

  /// What a screen reader calls it.
  final String label;

  /// What dragging it does, for the tooltip, or null.
  final String? hint;

  /// Called on a tap.
  final VoidCallback onPressed;

  /// Called with the pointer's place on the screen as it is dragged.
  final ValueChanged<Offset>? onDrag;

  /// Called where the pointer was last, when it lets go.
  final VoidCallback? onDrop;

  /// Called when the drag is taken away.
  final VoidCallback? onDragCancel;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final onDrag = this.onDrag;
    return Positioned(
      left: center.dx - 24,
      top: center.dy - 24,
      width: 48,
      height: 48,
      child: Semantics(
        button: true,
        label: label,
        excludeSemantics: true,
        onTap: onPressed,
        child: Tooltip(
          message: hint == null ? label : '$label\n$hint',
          // A long press is the start of a drag here, not a question.
          triggerMode: onDrag == null ? null : TooltipTriggerMode.manual,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onPressed,
            onPanStart: onDrag == null
                ? null
                : (details) => onDrag(details.globalPosition),
            onPanUpdate: onDrag == null
                ? null
                : (details) => onDrag(details.globalPosition),
            onPanEnd: onDrag == null ? null : (_) => onDrop?.call(),
            onPanCancel: onDrag == null ? null : onDragCancel,
            child: Center(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: scheme.primary,
                  shape: BoxShape.circle,
                  border: Border.all(color: scheme.surface, width: 2),
                ),
                child: SizedBox.square(
                  dimension: 32,
                  child: Icon(Icons.add, size: 20, color: scheme.onPrimary),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
