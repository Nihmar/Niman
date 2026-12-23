import 'package:flutter/material.dart';
import 'package:niman/src/ui/diagram_builder/selection_action.dart';
import 'package:niman/src/ui/pointer_menu.dart';

/// What can be done to the selected part, over the drawing (#1583): beside
/// the part on the desktop, along the bottom of the page on a phone.
final class SelectionBar extends StatelessWidget {
  /// A bar of [actions]; [wide] lays them out along the whole width, each
  /// under its picture.
  const new({required this.actions, this.wide = false, super.key});

  /// What it offers, in order.
  final List<SelectionAction> actions;

  /// Whether it is a phone's.
  final bool wide;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    if (wide) {
      return Material(
        key: const Key('selection-bar'),
        color: scheme.surfaceContainerHigh,
        child: SafeArea(
          top: false,
          child: Row(
            children: [
              for (final action in actions)
                Expanded(child: _BarButton(action: action, stacked: true)),
            ],
          ),
        ),
      );
    }
    return Material(
      key: const Key('selection-bar'),
      color: scheme.surfaceContainerHigh,
      elevation: 3,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: BorderSide(color: scheme.outlineVariant),
      ),
      clipBehavior: Clip.antiAlias,
      child: Wrap(
        children: [
          for (final action in actions)
            _BarButton(action: action, stacked: false),
        ],
      ),
    );
  }
}

/// One action of the bar: a button, or the button of its menu.
final class _BarButton extends StatelessWidget {
  const new({required this.action, required this.stacked});

  final SelectionAction action;

  /// Whether the picture stands over the words.
  final bool stacked;

  @override
  Widget build(BuildContext context) {
    final key = Key('selection-${action.name}');
    if (action.choices.isEmpty) {
      return Semantics(
        button: true,
        enabled: action.onPressed != null,
        child: InkWell(
          key: key,
          onTap: action.onPressed,
          child: _face(context, on: action.onPressed != null),
        ),
      );
    }
    final value = action.value;
    return PopupMenuButton<SelectionChoice>(
      key: key,
      enabled: value != null,
      tooltip: value == null ? action.label : '${action.label}: $value',
      onSelected: (choice) => choice.onChosen(),
      itemBuilder: (context) => [
        for (final choice in action.choices)
          menuItem<SelectionChoice>(
            context,
            value: choice,
            child: Semantics(
              selected: choice.label == value,
              child: Row(
                children: [
                  if (choice.icon case final icon?) ...[
                    icon,
                    const SizedBox(width: 12),
                  ],
                  Flexible(child: Text(choice.label)),
                ],
              ),
            ),
          ),
      ],
      child: _face(context, on: value != null),
    );
  }

  Widget _face(BuildContext context, {required bool on}) {
    final scheme = Theme.of(context).colorScheme;
    final color = on
        ? scheme.onSurface
        : scheme.onSurface.withValues(alpha: 0.38);
    final icon = Opacity(
      opacity: on ? 1 : 0.38,
      child: IconTheme.merge(
        data: IconThemeData(size: 20, color: scheme.onSurface),
        child: SizedBox(
          height: 24,
          child: Center(widthFactor: 1, child: action.icon),
        ),
      ),
    );
    final text = Text(
      action.label,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: Theme.of(context).textTheme.labelLarge?.copyWith(color: color),
    );
    return stacked
        ? Padding(
            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [icon, const SizedBox(height: 4), text],
            ),
          )
        : Padding(
            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                icon,
                const SizedBox(width: 8),
                Flexible(child: text),
              ],
            ),
          );
  }
}
