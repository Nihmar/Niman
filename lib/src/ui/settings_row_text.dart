import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

/// The text of a settings row and the value beside it.
///
/// [value] goes at the end of [title]'s line when both are whole there on
/// one line, and under [note] when they are not: a long value or a large
/// text moves the value, and never narrows the title. It is measured, so it
/// holds for any text at any size. [trailing] keeps the end of the title's
/// line either way.
final class SettingsRowText
    extends SlottedMultiChildRenderObjectWidget<SettingsRowSlot, RenderBox> {
  /// Lays [title] out with what comes with it.
  const new({
    required this.title,
    this.value,
    this.note,
    this.trailing,
    super.key,
  });

  /// The row's name.
  final Widget title;

  /// The current value.
  final Widget? value;

  /// What is written under the title.
  final Widget? note;

  /// The end of the title's line: a chevron, a spinner.
  final Widget? trailing;

  @override
  Iterable<SettingsRowSlot> get slots => SettingsRowSlot.values;

  @override
  Widget? childForSlot(SettingsRowSlot slot) => switch (slot) {
    SettingsRowSlot.title => title,
    SettingsRowSlot.note => note,
    SettingsRowSlot.value => value,
    SettingsRowSlot.trailing => trailing,
  };

  @override
  RenderSettingsRowText createRenderObject(BuildContext context) =>
      RenderSettingsRowText(Directionality.of(context));

  @override
  void updateRenderObject(
    BuildContext context,
    RenderSettingsRowText renderObject,
  ) => renderObject.textDirection = Directionality.of(context);
}

/// The parts of a [SettingsRowText], in the order they are read.
enum SettingsRowSlot {
  /// The row's name.
  title,

  /// What is written under it.
  note,

  /// The current value.
  value,

  /// The end of the title's line.
  trailing,
}

/// The layout of [SettingsRowText].
final class RenderSettingsRowText extends RenderBox
    with SlottedContainerRenderObjectMixin<SettingsRowSlot, RenderBox> {
  /// A row's text, read in [_textDirection].
  new(this._textDirection);

  /// Between the title and the value beside it.
  static const double _besideGap = 16;

  /// Between the title's line and the note.
  static const double _noteGap = 2;

  /// Over a value that went under the text.
  static const double _underGap = 6;

  /// Before what ends the title's line.
  static const double _trailingGap = 4;

  TextDirection _textDirection;

  /// Which side the row starts from.
  TextDirection get textDirection => _textDirection;

  /// Mirrors the row.
  set textDirection(TextDirection value) {
    if (value == _textDirection) return;
    _textDirection = value;
    markNeedsLayout();
  }

  @override
  Iterable<RenderBox> get children => [
    for (final slot in SettingsRowSlot.values) ?childForSlot(slot),
  ];

  /// Measures the row in [constraints], laying the children out through
  /// [layoutChild], and puts them in their places when [place] is given.
  Size _layout(
    BoxConstraints constraints,
    ChildLayouter layoutChild, {
    void Function(RenderBox child, Offset offset)? place,
  }) {
    final width = constraints.maxWidth;
    final title = childForSlot(SettingsRowSlot.title)!;
    final note = childForSlot(SettingsRowSlot.note);
    final value = childForSlot(SettingsRowSlot.value);
    final trailing = childForSlot(SettingsRowSlot.trailing);

    final end = trailing == null
        ? Size.zero
        : layoutChild(trailing, BoxConstraints(maxWidth: width));
    final room = math.max<double>(
      0,
      width - (trailing == null ? 0 : end.width + _trailingGap),
    );
    // Rounded up: a text laid out at its own width must not wrap for a
    // fraction of a pixel.
    final valueWidth =
        value?.getDryLayout(const BoxConstraints()).width.ceilToDouble() ?? 0;
    final titleWidth = title
        .getMaxIntrinsicWidth(double.infinity)
        .ceilToDouble();
    final beside =
        value != null && titleWidth + _besideGap + valueWidth <= room;

    final titleSize = layoutChild(title, BoxConstraints(maxWidth: room));
    var line = math.max(titleSize.height, end.height);
    var valueSize = Size.zero;
    if (value != null) {
      valueSize = layoutChild(
        value,
        BoxConstraints(maxWidth: beside ? valueWidth : width),
      );
      if (beside) line = math.max(line, valueSize.height);
    }
    var height = line;
    void put(RenderBox child, Size size, double start, double top) =>
        place?.call(
          child,
          Offset(switch (_textDirection) {
            TextDirection.ltr => start,
            TextDirection.rtl => width - start - size.width,
          }, top),
        );
    put(title, titleSize, 0, (line - titleSize.height) / 2);
    if (trailing != null) {
      put(trailing, end, width - end.width, (line - end.height) / 2);
    }
    if (value != null && beside) {
      put(
        value,
        valueSize,
        room - valueSize.width,
        (line - valueSize.height) / 2,
      );
    }
    if (note != null) {
      final size = layoutChild(note, BoxConstraints(maxWidth: width));
      put(note, size, 0, height + _noteGap);
      height += _noteGap + size.height;
    }
    if (value != null && !beside) {
      put(value, valueSize, 0, height + _underGap);
      height += _underGap + valueSize.height;
    }
    return constraints.constrain(Size(width, height));
  }

  @override
  void performLayout() => size = _layout(
    constraints,
    ChildLayoutHelper.layoutChild,
    place: (child, offset) =>
        (child.parentData! as BoxParentData).offset = offset,
  );

  @override
  Size computeDryLayout(BoxConstraints constraints) =>
      _layout(constraints, ChildLayoutHelper.dryLayoutChild);

  @override
  void paint(PaintingContext context, Offset offset) {
    for (final child in children) {
      context.paintChild(
        child,
        offset + (child.parentData! as BoxParentData).offset,
      );
    }
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) {
    for (final child in children) {
      final hit = result.addWithPaintOffset(
        offset: (child.parentData! as BoxParentData).offset,
        position: position,
        hitTest: (result, at) => child.hitTest(result, position: at),
      );
      if (hit) return true;
    }
    return false;
  }
}
