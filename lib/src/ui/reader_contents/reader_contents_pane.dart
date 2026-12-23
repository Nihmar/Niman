/// Where a reader's panel is in its pane: at the text's end, beside it or
/// over it.
library;

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:niman/src/ui/device_shape.dart';
import 'package:niman/src/ui/reader_contents/reader_bookmarks.dart';
import 'package:niman/src/ui/reader_contents/reader_column.dart';
import 'package:niman/src/ui/reader_contents/reader_contents.dart';
import 'package:niman/src/ui/reader_contents/reader_panel_body.dart';

/// A reader's whole pane, its row included: it tells [contents] how wide it
/// is, and those inside whether the panel shows.
///
/// In a window whose right column a panel can take (`reader_column.dart`) it
/// claims the column for its file, and the panel it shows beside the text is
/// the column's island rather than a strip of the pane.
final class ReaderContentsScope extends StatefulWidget {
  /// The pane [child].
  const new({
    required this.contents,
    required this.child,
    this.theme,
    super.key,
  });

  /// The contents of the file read.
  final ReaderContents contents;

  /// The pane.
  final Widget child;

  /// The panel's look; null for the one around the text.
  final ThemeData? theme;

  /// Whether the panel shows beside or over the text at [context], whatever
  /// it holds; false outside a reader.
  static bool shownOf(BuildContext context) => partOf(context) != null;

  /// What the panel shows beside or over the text at [context]; null while
  /// it does not, and outside a reader.
  static ReaderPanelPart? partOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_ContentsAt>()?.part;

  /// The panel's look at [context]: what a pane drawn over a reader's shows
  /// its own contents in. Null outside a reader, or for the one around it.
  static ThemeData? themeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_ContentsAt>()?.theme;

  @override
  State<ReaderContentsScope> createState() => _ReaderContentsScopeState();
}

final class _ReaderContentsScopeState extends State<ReaderContentsScope> {
  ReaderColumn? _column;
  ReaderColumnClaim? _claim;

  @override
  void initState() {
    super.initState();
    _column = ReaderColumnScope.maybeOf(context);
  }

  @override
  void didUpdateWidget(ReaderContentsScope oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.contents, widget.contents)) _release();
  }

  @override
  void dispose() {
    _release();
    super.dispose();
  }

  void _release() {
    if (_claim case final claim?) _column?.release(claim);
    _claim = null;
  }

  /// Keeps the claim on the column up to date with the file, the device and
  /// the look, and says whether the panel beside the text is the column's to
  /// draw. A reader that has no claim, or is not the one on stage, draws its
  /// own panel.
  bool _hosted(BuildContext context, ThemeData look, {required bool phone}) {
    final column = _column;
    final path = ReaderColumnFile.maybeOf(context);
    if (column == null || path == null) return false;
    final claim = _claim;
    if (claim == null) {
      _claim = column.claim(
        widget.contents,
        path: path,
        phone: phone,
        look: look,
        toggle: () {
          if (mounted) unawaited(widget.contents.toggle(this.context));
        },
      );
    } else {
      column.update(claim, path: path, phone: phone, look: look);
    }
    return column.owns(_claim!);
  }

  @override
  Widget build(BuildContext context) {
    final phone = isPhone(context);
    final contents = widget.contents;
    final look = widget.theme ?? Theme.of(context);
    return LayoutBuilder(
      builder: (context, box) {
        final hosted = _hosted(context, look, phone: phone);
        contents.fit(
          hosted ? _column!.across : box.maxWidth,
          phone: phone,
          unasked: hosted && _column!.open,
        );
        return ListenableBuilder(
          listenable: contents,
          builder: (context, child) => _ContentsAt(
            contents: contents,
            beside: contents.beside,
            over: contents.over,
            part: contents.showing,
            entries: contents.entries,
            edit: contents.edit,
            bookmarks: contents.bookmarks,
            hosted: hosted,
            theme: widget.theme,
            child: child!,
          ),
          child: widget.child,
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
    required this.part,
    required this.entries,
    required this.edit,
    required this.bookmarks,
    required this.hosted,
    required this.theme,
    required super.child,
  });

  final ReaderContents contents;
  final bool beside;
  final bool over;
  final ReaderPanelPart? part;
  final List<ReaderContentsEntry> entries;
  final ReaderContentsEdit? edit;
  final ReaderBookmarks? bookmarks;
  final bool hosted;
  final ThemeData? theme;

  @override
  bool updateShouldNotify(_ContentsAt oldWidget) =>
      !identical(contents, oldWidget.contents) ||
      beside != oldWidget.beside ||
      over != oldWidget.over ||
      part != oldWidget.part ||
      !identical(entries, oldWidget.entries) ||
      edit.shown != oldWidget.edit.shown ||
      !identical(bookmarks, oldWidget.bookmarks) ||
      hosted != oldWidget.hosted ||
      theme != oldWidget.theme;
}

/// The text of a reader, [child], with its panel where its
/// [ReaderContentsScope] has them.
final class ReaderContentsHost extends StatelessWidget {
  /// The text, and the panel of its contents.
  const new({required this.child, this.foot = 0, super.key});

  /// The text.
  final Widget child;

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
            if (at.beside && !at.hosted)
              SizedBox(width: ReaderContents.width, child: _panel(context, at)),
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
                width: math.max(
                  0,
                  math.min(ReaderContents.width, box.maxWidth - _leftBare),
                ),
                child: _panel(context, at, over: true),
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _panel(BuildContext context, _ContentsAt at, {bool over = false}) =>
      ReaderPanelBody(
        contents: at.contents,
        look: at.theme ?? Theme.of(context),
        surface: over ? ReaderPanelSurface.over : ReaderPanelSurface.flat,
        foot: foot,
      );
}
