/// How wide a stream's pages are, in the comic's look sheet: by themselves,
/// a width of the reader's, or the whole window.
library;

import 'package:flutter/material.dart';
import 'package:niman/src/comic/comic_width.dart';
import 'package:niman/src/ui/comic_segments.dart';
import 'package:niman/src/ui/strings.dart';

/// The three widths, and the slider that sets the reader's.
final class ComicWidthControl extends StatefulWidget {
  /// Shows [width], where the comics' own column is [automatic] wide, or the
  /// whole window when null. A null [onWidth] greys it: the pages are turned,
  /// and each is whole in the window.
  const new({
    required this.width,
    required this.automatic,
    required this.onAdjust,
    required this.onWidth,
    super.key,
  });

  /// The width shown.
  final ComicWidth width;

  /// How wide the comics' own column is.
  final double? automatic;

  /// The slider moved: the width to show, kept when it is let go.
  final ValueChanged<ComicWidth> onAdjust;

  /// A width was picked.
  final ValueChanged<ComicWidth>? onWidth;

  @override
  State<ComicWidthControl> createState() => _ComicWidthControlState();
}

final class _ComicWidthControlState extends State<ComicWidthControl> {
  /// The reader's width last shown, which the middle button goes back to.
  ComicWidth? _custom;

  /// Where the slider stands.
  double get _pixels => switch (widget.width.kind) {
    ComicWidthKind.automatic => widget.automatic ?? maxComicWidth,
    ComicWidthKind.custom => widget.width.pixels!,
    ComicWidthKind.window => maxComicWidth,
  }.clamp(minComicWidth, maxComicWidth);

  String get _value => switch (widget.width.kind) {
    ComicWidthKind.automatic when widget.automatic != null =>
      AppStrings.comicWidthValue(widget.automatic!),
    ComicWidthKind.custom => AppStrings.comicWidthValue(widget.width.pixels!),
    _ => AppStrings.comicWidthWindow,
  };

  void _pick(ComicWidthKind kind) => widget.onWidth?.call(switch (kind) {
    ComicWidthKind.automatic => ComicWidth.automatic,
    ComicWidthKind.custom => _custom ?? ComicWidth.custom(_pixels),
    ComicWidthKind.window => ComicWidth.window,
  });

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onWidth != null;
    if (widget.width.kind == ComicWidthKind.custom) _custom = widget.width;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ComicSegments<ComicWidthKind>(
          key: const Key('comic-look-width'),
          title: AppStrings.comicWidthTitle,
          // Beside the title, not the slider, whose length it would change
          // under the thumb.
          detail: _value,
          value: widget.width.kind,
          options: [
            (ComicWidthKind.automatic, AppStrings.comicWidthAutomatic),
            (ComicWidthKind.custom, AppStrings.comicWidthCustom),
            (ComicWidthKind.window, AppStrings.comicWidthWindow),
          ],
          onChanged: enabled ? _pick : null,
        ),
        Slider(
          key: const Key('comic-look-width-slider'),
          value: _pixels,
          min: minComicWidth,
          max: maxComicWidth,
          divisions: (maxComicWidth - minComicWidth) ~/ comicWidthStep,
          semanticFormatterCallback: AppStrings.comicWidthValue,
          onChanged: enabled
              ? (pixels) => widget.onAdjust(ComicWidth.custom(pixels))
              : null,
          onChangeEnd: (pixels) =>
              widget.onWidth?.call(ComicWidth.custom(pixels)),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Text(
            AppStrings.comicWidthHint,
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ),
      ],
    );
  }
}
