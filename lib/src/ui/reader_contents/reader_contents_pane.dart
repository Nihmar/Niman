/// Where a reader's contents are in its pane: a panel at the text's end,
/// beside it or over it.
library;

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:niman/src/ui/device_shape.dart';
import 'package:niman/src/ui/pointer_density.dart';
import 'package:niman/src/ui/reader_contents/reader_contents.dart';
import 'package:niman/src/ui/reader_contents/reader_contents_view.dart';

/// A reader's whole pane, its row included: it tells [contents] how wide it
/// is, and those inside whether the panel shows.
final class ReaderContentsScope extends StatelessWidget {
  /// The pane [child].
  const new({required this.contents, required this.child, super.key});

  /// The contents of the file read.
  final ReaderContents contents;

  /// The pane.
  final Widget child;

  /// Whether the contents show beside or over the text at [context]; false
  /// outside a reader.
  static bool shownOf(BuildContext context) {
    final at = context.dependOnInheritedWidgetOfExactType<_ContentsAt>();
    return at != null && (at.beside || at.over);
  }

  @override
  Widget build(BuildContext context) {
    final phone = isPhone(context);
    return LayoutBuilder(
      builder: (context, box) {
        contents.fit(box.maxWidth, phone: phone);
        return ListenableBuilder(
          listenable: contents,
          builder: (context, child) => _ContentsAt(
            contents: contents,
            beside: contents.beside,
            over: contents.over,
            child: child!,
          ),
          child: child,
        );
      },
    );
  }
}

/// Where the panel is, for what is in the pane.
final class _ContentsAt extends InheritedWidget {
  const new({
    required this.contents,
    required this.beside,
    required this.over,
    required super.child,
  });

  final ReaderContents contents;
  final bool beside;
  final bool over;

  @override
  bool updateShouldNotify(_ContentsAt oldWidget) =>
      !identical(contents, oldWidget.contents) ||
      beside != oldWidget.beside ||
      over != oldWidget.over;
}

/// The text of a reader, [child], with its contents where its
/// [ReaderContentsScope] has them.
final class ReaderContentsHost extends StatelessWidget {
  /// The text, and the panel of its contents.
  const new({required this.child, this.theme, this.foot = 0, super.key});

  /// The text.
  final Widget child;

  /// The panel's look; null for the pane's own.
  final ThemeData? theme;

  /// The height at the panel's bottom something else may cover.
  final double foot;

  /// The least of the text a panel over it leaves in sight.
  static const double _leftBare = 48;

  @override
  Widget build(BuildContext context) {
    final at = context.dependOnInheritedWidgetOfExactType<_ContentsAt>()!;
    // The text keeps its place in the tree wherever the panel is, and with
    // it its state.
    return Stack(
      fit: StackFit.expand,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(child: child),
            if (at.beside)
              SizedBox(
                width: ReaderContents.width,
                child: _panel(context, at.contents),
              ),
          ],
        ),
        if (at.over) ...[
          GestureDetector(
            key: const Key('reader-contents-scrim'),
            behavior: HitTestBehavior.opaque,
            onTap: at.contents.close,
            child: ColoredBox(
              color: Theme.of(context).colorScheme.scrim
                  .withValues(alpha: 0.28),
            ),
          ),
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: LayoutBuilder(
              builder: (context, box) => SizedBox(
                width: math.min(ReaderContents.width, box.maxWidth - _leftBare),
                child: _panel(context, at.contents, over: true),
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _panel(
    BuildContext context,
    ReaderContents contents, {
    bool over = false,
  }) {
    final look = theme ?? Theme.of(context);
    const corner = Radius.circular(10);
    return Theme(
      data: look,
      // The list scrolling is not the page scrolling.
      child: NotificationListener<ScrollNotification>(
        onNotification: (_) => true,
        child: Material(
          key: const Key('reader-contents'),
          color: look.colorScheme.surfaceContainerLow,
          elevation: over ? 8 : 0,
          clipBehavior: over ? Clip.antiAlias : Clip.none,
          shape: over
              ? const RoundedRectangleBorder(
                  borderRadius: BorderRadiusDirectional.horizontal(
                    start: corner,
                  ),
                )
              : BorderDirectional(
                  start: BorderSide(color: look.colorScheme.outlineVariant),
                ),
          child: ReaderContentsView(
            entries: contents.entries,
            current: contents.current,
            keyboard: contents.takeKeyboard() && pointerDense(look),
            onPick: contents.pick,
            onLeave: contents.leave,
            onClose: contents.close,
            foot: foot,
          ),
        ),
      ),
    );
  }
}
