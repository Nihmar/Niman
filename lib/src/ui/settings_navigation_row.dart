/// The rows of Settings → Navigation: a section's title, a destination with
/// its handle and its menu, one whose feature is off, and the line of an empty
/// section.
library;

import 'package:flutter/material.dart';
import 'package:niman/src/ui/shell_navigation.dart';
import 'package:niman/src/ui/strings.dart';

/// The height of a row: a thumb's.
const double _rowHeight = 48;

/// The title of a section, with [count] at its end.
final class NavigationTitleRow extends StatelessWidget {
  /// The title reading [text]; [muted] over what cannot be moved.
  const new({required this.text, this.count, this.muted = false, super.key});

  /// The section's name.
  final String text;

  /// How much of the section is taken, or null.
  final String? count;

  /// Whether the title is drawn quietly.
  final bool muted;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final quiet = theme.colorScheme.onSurfaceVariant;
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(16, 14, 20, 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: Semantics(
              header: true,
              child: Text(
                text,
                style: theme.textTheme.titleSmall?.copyWith(
                  color: muted ? quiet : theme.colorScheme.primary,
                ),
              ),
            ),
          ),
          if (count case final count?)
            Text(
              count,
              style: theme.textTheme.bodyMedium?.copyWith(color: quiet),
            ),
        ],
      ),
    );
  }
}

/// The line of a section with nothing in it.
final class NavigationEmptyRow extends StatelessWidget {
  /// The line reading [text].
  const new({required this.text, super.key});

  /// What it says.
  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      constraints: const BoxConstraints(minHeight: _rowHeight),
      alignment: AlignmentDirectional.centerStart,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Text(
        text,
        style: theme.textTheme.bodyMedium?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }
}

/// A destination that can be moved: dragged by its handle, at [index] of the
/// list, or through its ⋮. One that is [locked] has a lock there instead.
final class NavigationPlaceRow extends StatelessWidget {
  /// The row of [destination]; [onMenu] opens its menu from the ⋮.
  const new({
    required this.destination,
    required this.index,
    required this.locked,
    required this.onMenu,
    super.key,
  });

  /// What the row moves.
  final ShellDestination destination;

  /// The row's place in the list, for the handle.
  final int index;

  /// Whether it cannot leave its section.
  final bool locked;

  /// Opens the menu; the context is the button's.
  final void Function(BuildContext button) onMenu;

  @override
  Widget build(BuildContext context) {
    final quiet = Theme.of(context).colorScheme.onSurfaceVariant;
    return _RowFrame(
      handle: ReorderableDragStartListener(
        index: index,
        child: MouseRegion(
          cursor: SystemMouseCursors.grab,
          // The list gives a screen reader its own moves for the row.
          child: ExcludeSemantics(
            child: SizedBox.square(
              dimension: _rowHeight,
              child: Icon(Icons.drag_handle, color: quiet),
            ),
          ),
        ),
      ),
      icon: Icon(destination.icon, color: quiet),
      end: locked
          ? Tooltip(
              message: AppStrings.navigationAlwaysShown,
              child: SizedBox.square(
                dimension: _rowHeight,
                child: Icon(Icons.lock_outline, size: 20, color: quiet),
              ),
            )
          : Builder(
              builder: (context) => IconButton(
                key: Key('navigation-menu-${destination.name}'),
                tooltip: AppStrings.audioMoreActions,
                constraints: const BoxConstraints.tightFor(
                  width: _rowHeight,
                  height: _rowHeight,
                ),
                icon: const Icon(Icons.more_vert),
                onPressed: () => onMenu(context),
              ),
            ),
      child: Text(
        destination.label,
        style: Theme.of(context).textTheme.bodyLarge,
      ),
    );
  }
}

/// A destination whose feature is off in the library: greyed, in no section,
/// with the way to the switch.
final class NavigationOffRow extends StatelessWidget {
  /// The row of [destination]; [openFeatures] goes to Settings → Features.
  const new({required this.destination, required this.openFeatures, super.key});

  /// What is off.
  final ShellDestination destination;

  /// Opens Features; null leaves the link as text.
  final VoidCallback? openFeatures;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final off = theme.disabledColor;
    return _RowFrame(
      handle: const SizedBox(width: _rowHeight),
      icon: Icon(destination.icon, color: off),
      end: const SizedBox(width: 4),
      // The link goes under the name where the two do not fit one line.
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text(
            destination.label,
            style: theme.textTheme.bodyLarge?.copyWith(color: off),
          ),
          TextButton(
            key: Key('navigation-features-${destination.name}'),
            onPressed: openFeatures,
            child: Text('${AppStrings.featuresTitle} ›'),
          ),
        ],
      ),
    );
  }
}

/// The shape every row has: the handle's place, the icon, what it says, and
/// what stands at its end.
final class _RowFrame extends StatelessWidget {
  const new({
    required this.handle,
    required this.icon,
    required this.child,
    required this.end,
  });

  final Widget handle;
  final Widget icon;
  final Widget child;
  final Widget end;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(minHeight: _rowHeight),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Row(
        children: [
          handle,
          const SizedBox(width: 2),
          icon,
          const SizedBox(width: 14),
          Expanded(child: child),
          end,
        ],
      ),
    ),
  );
}
