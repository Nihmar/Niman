/// A scene or a day on a timeline (#1596), as a card.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:niman/src/projects/timeline.dart';
import 'package:niman/src/ui/strings.dart';

/// The colours a timeline tells its cards by.
extension TimelineColors on ColorScheme {
  /// A scene told out of the order it happens in.
  Color get outOfOrder => tertiary;

  /// What happens and is not told.
  Color get happening => secondary;
}

/// One card.
final class TimelineCard extends StatelessWidget {
  /// The card of [name], with [about] over it.
  const new({
    required this.name,
    required this.about,
    required this.selected,
    required this.onTap,
    this.accent,
    this.event = false,
    this.hollow = false,
    super.key,
  });

  /// What it is called.
  final String name;

  /// Its day, or its number in the book.
  final String about;

  /// The colour of [about]; null for the ordinary one.
  final Color? accent;

  /// Whether it is no scene: it has no fill.
  final bool event;

  /// Whether it is drawn with no fill, as an event is, for what is only there.
  final bool hollow;

  /// Whether it is the one the panel shows.
  final bool selected;

  /// Picks it.
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Material(
      color: event || hollow && !selected
          ? scheme.surface
          : selected
          ? scheme.primaryContainer
          : scheme.surfaceContainerHigh,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
        side: BorderSide(
          color: selected
              ? scheme.primary
              : event
              ? scheme.happening
              : scheme.outlineVariant,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 5),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                about,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.labelSmall?.copyWith(
                  color:
                      accent ??
                      (event ? scheme.happening : scheme.onSurfaceVariant),
                ),
              ),
              const SizedBox(height: 2),
              Expanded(
                child: Text(
                  name,
                  overflow: TextOverflow.fade,
                  style: theme.textTheme.labelMedium,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// What a card of the kind of [item] says of it to who cannot see its colour.
String? timelineKindText(ProjectTimeline timeline, TimelineItem item) =>
    timeline.outOfOrder.contains(item.note.path) && item.happens
    ? AppStrings.timelineOutOfOrder
    : null;

/// Lets [child] be dragged as [item]: held first under a finger, which scrolls.
final class TimelineDraggable extends StatelessWidget {
  /// The card [child], [size] large under the pointer.
  const new({
    required this.item,
    required this.size,
    required this.child,
    super.key,
  });

  /// What is dragged.
  final TimelineItem item;

  /// How large its card is.
  final Size size;

  /// The card.
  final Widget child;

  static bool get _touch => switch (defaultTargetPlatform) {
    TargetPlatform.android ||
    TargetPlatform.iOS ||
    TargetPlatform.fuchsia => true,
    _ => false,
  };

  @override
  Widget build(BuildContext context) {
    final lifted = Opacity(
      opacity: 0.85,
      child: SizedBox.fromSize(
        size: size,
        child: TimelineCard(
          name: item.note.name,
          about: '',
          selected: true,
          onTap: () {},
        ),
      ),
    );
    // Held by its middle, so the pointer is where it goes.
    Offset middle(Object _, BuildContext _, Offset _) =>
        size.center(Offset.zero);
    final rest = Opacity(opacity: 0.35, child: child);
    return _touch
        ? LongPressDraggable<TimelineItem>(
            data: item,
            dragAnchorStrategy: middle,
            feedback: lifted,
            childWhenDragging: rest,
            child: child,
          )
        : _PointerDraggable(
            data: item,
            dragAnchorStrategy: middle,
            feedback: lifted,
            childWhenDragging: rest,
            child: child,
          );
  }
}

/// A [Draggable] a finger does not start: on a touch screen it scrolls.
final class _PointerDraggable extends Draggable<TimelineItem> {
  const new({
    required super.data,
    required super.dragAnchorStrategy,
    required super.feedback,
    required super.childWhenDragging,
    required super.child,
  });

  @override
  MultiDragGestureRecognizer createRecognizer(
    GestureMultiDragStartCallback onStart,
  ) => ImmediateMultiDragGestureRecognizer(
    supportedDevices: const {
      PointerDeviceKind.mouse,
      PointerDeviceKind.stylus,
      PointerDeviceKind.invertedStylus,
      PointerDeviceKind.trackpad,
    },
  )..onStart = onStart;
}
