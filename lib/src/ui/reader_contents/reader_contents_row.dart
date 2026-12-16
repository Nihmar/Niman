/// One entry of a reader's contents, as the list shows it, and how high it
/// is.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:niman/src/ui/pointer_density.dart';
import 'package:niman/src/ui/reader_contents/reader_contents.dart';

/// The room a row takes: worked out rather than found by laying it out, so
/// that the list can open at its thousandth row without building the others.
///
/// A title is measured as the current entry's is drawn, the widest it gets:
/// a row does not change height as the reading reaches it, and the rows
/// under it do not move.
final class ReaderContentsMetrics {
  /// The rows of [entries], [width] across, in the text of [context].
  new(BuildContext context, this.entries, this.width)
    : bold = MediaQuery.boldTextOf(context),
      title = Theme.of(context).textTheme.bodyMedium ?? const TextStyle(),
      at = Theme.of(context).textTheme.labelSmall ?? const TextStyle(),
      scaler = MediaQuery.textScalerOf(context),
      direction = Directionality.of(context),
      least = pointerDense(Theme.of(context)) ? 32 : thumbTarget;

  /// The room either side of a row's text.
  static const double inset = 12;

  /// The room between a title and where it begins.
  static const double gap = 8;

  /// What each level is moved in by, and the levels that are.
  static const double indent = 14;
  static const int _levels = 5;

  static const double _above = 6;

  /// The entries measured.
  final List<ReaderContentsEntry> entries;

  /// How wide a row is.
  final double width;

  /// Whether the platform asks for every text in bold.
  final bool bold;

  /// The face of a title.
  final TextStyle title;

  /// The face of where an entry begins.
  final TextStyle at;

  /// The text's scale.
  final TextScaler scaler;

  /// The way the text runs.
  final TextDirection direction;

  /// The least a row is high: a thumb's target, or a pointer's.
  final double least;

  final Map<(int, bool), double> _heights = {};

  /// Whether every row is as high as [other] measures it.
  bool sameAs(ReaderContentsMetrics other) =>
      identical(entries, other.entries) &&
      width == other.width &&
      bold == other.bold &&
      title == other.title &&
      at == other.at &&
      scaler == other.scaler &&
      direction == other.direction &&
      least == other.least;

  /// How far in an entry [depth] deep starts.
  static double indentOf(int depth) => indent * math.min(depth, _levels);

  /// The height of the entry at [index], at its depth when [nested].
  double heightOf(int index, {required bool nested}) =>
      _heights[(index, nested)] ??= _measure(entries[index], nested: nested);

  double _measure(ReaderContentsEntry entry, {required bool nested}) {
    final beside = entry.at.isEmpty
        ? 0.0
        : gap + _size(entry.at, at, double.infinity).width;
    final room =
        width - 2 * inset - beside - (nested ? indentOf(entry.depth) : 0);
    final text = _size(
      entry.title,
      title.copyWith(fontWeight: FontWeight.w600),
      math.max(0, room),
    );
    return math.max(least, (text.height + 2 * _above).ceilToDouble());
  }

  Size _size(String text, TextStyle style, double room) {
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: bold ? style.copyWith(fontWeight: FontWeight.bold) : style,
      ),
      textScaler: scaler,
      textDirection: direction,
      maxLines: 2,
      ellipsis: '…',
    )..layout(maxWidth: room);
    final size = painter.size;
    painter.dispose();
    return size;
  }
}

/// A row: the entry's title, at its depth when [nested], and where it
/// begins; filled, with the accent at its edge, while it is the entry being
/// read, ringed while the keys are on it.
final class ReaderContentsRow extends StatefulWidget {
  /// The row of the entry at [index] of [metrics].
  const new({
    required this.metrics,
    required this.index,
    required this.nested,
    required this.current,
    required this.cursor,
    required this.built,
    required this.onPick,
    super.key,
  });

  /// The entries, and their measures.
  final ReaderContentsMetrics metrics;

  /// The entry's index.
  final int index;

  /// Whether it is moved in to its depth: not in a filtered list, where
  /// what it sits under is not shown.
  final bool nested;

  /// The entry being read.
  final ValueListenable<int> current;

  /// The entry the keys are on.
  final ValueListenable<int?> cursor;

  /// The rows on screen, or about to be, by their entry: this one enters
  /// itself while it is there.
  final Map<int, BuildContext> built;

  /// Goes to the entry.
  final ValueChanged<int> onPick;

  @override
  State<ReaderContentsRow> createState() => _ReaderContentsRowState();
}

final class _ReaderContentsRowState extends State<ReaderContentsRow> {
  @override
  void initState() {
    super.initState();
    widget.built[widget.index] = context;
  }

  @override
  void dispose() {
    // Not the row that took its place in a list laid out anew.
    if (identical(widget.built[widget.index], context)) {
      widget.built.remove(widget.index);
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final entry = widget.metrics.entries[widget.index];
    return SizedBox(
      height: widget.metrics.heightOf(widget.index, nested: widget.nested),
      child: ListenableBuilder(
        listenable: Listenable.merge([widget.current, widget.cursor]),
        builder: (context, _) => _row(
          context,
          entry,
          current: widget.current.value == widget.index,
          cursor: widget.cursor.value == widget.index,
        ),
      ),
    );
  }

  Widget _row(
    BuildContext context,
    ReaderContentsEntry entry, {
    required bool current,
    required bool cursor,
  }) {
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      selected: current,
      button: true,
      enabled: entry.enabled,
      child: Tooltip(
        message: entry.title,
        excludeFromSemantics: true,
        waitDuration: const Duration(milliseconds: 700),
        child: Material(
          color: current ? scheme.secondaryContainer : Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(6),
            side: cursor
                ? BorderSide(color: scheme.primary, width: 1.5)
                : BorderSide.none,
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            // The keyboard is the filter's, whose arrows move over the rows.
            canRequestFocus: false,
            onTap: entry.enabled ? () => widget.onPick(widget.index) : null,
            child: DecoratedBox(
              decoration: BoxDecoration(
                border: current
                    ? BorderDirectional(
                        start: BorderSide(color: scheme.primary, width: 3),
                      )
                    : null,
              ),
              child: _text(scheme, entry, current: current),
            ),
          ),
        ),
      ),
    );
  }

  Widget _text(
    ColorScheme scheme,
    ReaderContentsEntry entry, {
    required bool current,
  }) {
    final metrics = widget.metrics;
    final plain = current ? scheme.onSecondaryContainer : scheme.onSurface;
    final ink = entry.enabled ? plain : scheme.onSurface.withValues(alpha: .38);
    return Padding(
      padding: EdgeInsetsDirectional.only(
        start:
            ReaderContentsMetrics.inset +
            (widget.nested ? ReaderContentsMetrics.indentOf(entry.depth) : 0),
        end: ReaderContentsMetrics.inset,
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              entry.title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: metrics.title.copyWith(
                color: ink,
                fontWeight: current ? FontWeight.w600 : null,
              ),
            ),
          ),
          if (entry.at.isNotEmpty) ...[
            const SizedBox(width: ReaderContentsMetrics.gap),
            Text(
              entry.at,
              style: metrics.at.copyWith(
                color: current ? ink : scheme.onSurfaceVariant,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
