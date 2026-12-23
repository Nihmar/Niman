/// Laying a sequence diagram out (#530): participant columns, message rows,
/// notes and the frames a block draws.
///
/// The columns come first. Two neighbours start a fixed gap apart, and every
/// message, message to itself and note beside a lifeline widens the gaps it
/// spans until its text fits — widening only ever grows a gap, so one pass
/// leaves every one of them room. Then the items are laid down a row at a
/// time, a block's frame drawn round what it holds. Last, everything moves
/// right far enough that nothing — a note left of the first lifeline, a
/// frame's padding — reaches past the margin. Linear in the diagram, bar
/// the widening, which is a message's span of columns: the read view lays
/// a diagram out in build.
///
/// What is active is followed as the rows go down, so an arrow stops at the
/// bar it meets; a participants' box goes round its columns once they are
/// placed.
library;

import 'dart:math' as math;

import 'package:flutter/painting.dart';
import 'package:niman/src/diagrams/diagram_metrics.dart';
import 'package:niman/src/diagrams/diagram_style.dart';
import 'package:niman/src/diagrams/sequence_activations.dart';
import 'package:niman/src/diagrams/sequence_geometry.dart';
import 'package:niman/src/diagrams/sequence_model.dart';
import 'package:niman/src/diagrams/sequence_text.dart';

const double _margin = 12;
const double _participantGap = 40;
const double _padX = 12;
const double _padY = 7;
const double _headMaxWidth = 150;
const double _messageMaxWidth = 220;
const double _noteMaxWidth = 180;
const double _textPad = 12;
const double _noteOffset = 10;
const double _topGap = 24;
const double _rowGap = 18;
const double _noteGap = 12;
const double _framePad = 10;
const double _blockGap = 10;
const double _loopWidth = 34;
const double _loopHeight = 22;
const double _shadePad = 8;
const double _boxPad = 10;

/// The room a person is drawn in, over the name.
const double actorFigureHeight = 38;

/// What a run of items reaches across, and where it ends down the page.
typedef _Extent = ({double bottom, double left, double right});

/// Lays [diagram] out with [style].
SequenceLayout layoutSequence(SequenceDiagram diagram, DiagramStyle style) =>
    _SequenceLayouter(diagram, style).run();

final class _SequenceLayouter {
  new(this.diagram, this.style);

  final SequenceDiagram diagram;
  final DiagramStyle style;
  final Map<String, int> _index = {};
  final List<LaidOutMessage> _messages = [];
  final List<LaidOutNote> _notes = [];
  final List<LaidOutFrame> _frames = [];
  final List<LaidOutShade> _shades = [];
  final SequenceActivations _activations = SequenceActivations();
  final List<double> _widths = [];
  final List<double> _gaps = [];
  final List<double> _centers = [];

  /// The next message's number, how much each adds, and whether it shows.
  int _number = 1;
  int _numberStep = 1;
  bool _numbered = false;

  /// Where the last message's arrow is: what an `activate` starts from.
  double _lastArrow = 0;

  double get _line => style.fontSize * style.lineHeight;

  SequenceLayout run() {
    if (diagram.participants.isEmpty) {
      return const SequenceLayout(
        size: Size.zero,
        participants: [],
        messages: [],
        notes: [],
        frames: [],
      );
    }
    final labels = [
      for (final participant in diagram.participants)
        wrapLabel(participant.label, _headMaxWidth, style.fontSize),
    ];
    var headHeight = 0.0;
    for (var i = 0; i < labels.length; i++) {
      _index[diagram.participants[i].id] = i;
      _widths.add(
        math.max(widestLine(labels[i], style.fontSize) + 2 * _padX, 60),
      );
      headHeight = math.max(
        headHeight,
        labels[i].length * _line +
            2 * _padY +
            (diagram.participants[i].isActor ? actorFigureHeight : 0),
      );
    }
    for (var i = 0; i + 1 < _widths.length; i++) {
      _gaps.add((_widths[i] + _widths[i + 1]) / 2 + _participantGap);
    }
    _widen(diagram.items);
    _widenBoxes();
    var x = 0.0;
    for (var i = 0; i < _widths.length; i++) {
      _centers.add(x);
      if (i < _gaps.length) x += _gaps[i];
    }

    final boxed = diagram.participants.any((p) => p.box != null);
    final titled = diagram.boxes.any((box) => box.title.isNotEmpty);
    final headTop =
        _margin + (boxed ? _boxPad : 0) + (boxed && titled ? _line + 4 : 0);
    final top = headTop + headHeight + _topGap;
    _lastArrow = headTop + headHeight + _topGap / 2;
    final body = _lay(diagram.items, top);
    final footTop = body.bottom + _topGap / 2;
    _activations.closeAll(math.max(_lastArrow, body.bottom - _rowGap / 2));
    final h = footTop + headHeight + (boxed ? _boxPad : 0) + _margin;
    final participants = [
      for (var i = 0; i < labels.length; i++)
        LaidOutParticipant(
          participant: diagram.participants[i],
          head: _column(i, headTop, headHeight),
          foot: _column(i, footTop, headHeight),
          lines: labels[i],
        ),
    ];
    return _placed(participants, _boxes(participants, h - _margin), h);
  }

  /// Participant [i]'s box, its top at [y].
  Rect _column(int i, double y, double height) =>
      Rect.fromLTWH(_centers[i] - _widths[i] / 2, y, _widths[i], height);

  /// The layout, moved right so its leftmost part sits on the margin.
  SequenceLayout _placed(
    List<LaidOutParticipant> participants,
    List<LaidOutBox> boxes,
    double h,
  ) {
    var left = double.infinity;
    var right = double.negativeInfinity;
    void reach(Rect rect) {
      left = math.min(left, rect.left);
      right = math.max(right, rect.right);
    }

    for (final participant in participants) {
      reach(participant.head);
    }
    for (final message in _messages) {
      reach(message.textBox);
      if (message.loop != null) reach(message.loop!);
      if (message.numberBox != null) reach(message.numberBox!);
    }
    for (final note in _notes) {
      reach(note.rect);
    }
    for (final frame in _frames) {
      reach(frame.rect);
    }
    for (final shade in _shades) {
      reach(shade.rect);
    }
    for (final box in boxes) {
      reach(box.rect);
    }
    final dx = _margin - left;
    return SequenceLayout(
      size: Size(right - left + 2 * _margin, h),
      participants: [for (final p in participants) p.moved(dx)],
      messages: [for (final m in _messages) m.moved(dx)],
      notes: [for (final n in _notes) n.moved(dx)],
      // Frames are found inner first; the outer ones are painted first.
      frames: [for (final f in _frames.reversed) f.moved(dx)],
      boxes: [for (final box in boxes) box.moved(dx)],
      shades: [for (final s in _shades.reversed) s.moved(dx)],
      activations: [for (final bar in _activations.bars) bar.translate(dx, 0)],
    );
  }

  // -- boxes round participants --------------------------------------------

  /// The first and the last column of box [box], or null when nobody is in
  /// it.
  (int, int)? _columnsOf(int box) {
    final held = [
      for (final (i, p) in diagram.participants.indexed)
        if (p.box == box) i,
    ];
    return held.isEmpty ? null : (held.first, held.last);
  }

  double _titleWidth(SequenceBox box) =>
      DiagramMetrics.textWidth(box.title, style.fontSize) + 2 * _padX;

  /// Widens the gaps a box's title needs over its participants.
  void _widenBoxes() {
    for (final (i, box) in diagram.boxes.indexed) {
      final held = _columnsOf(i);
      if (held == null || box.title.isEmpty) continue;
      final (first, last) = held;
      if (first < last) {
        _span(
          first,
          last,
          _titleWidth(box) - (_widths[first] + _widths[last]) / 2 - 2 * _boxPad,
        );
        continue;
      }
      // One participant: the box itself is as wide as its title.
      final over = (_titleWidth(box) - _widths[first]) / 2 - _boxPad;
      if (over <= 0) continue;
      if (first > 0) _gaps[first - 1] += over;
      if (first < _gaps.length) _gaps[first] += over;
    }
  }

  List<LaidOutBox> _boxes(List<LaidOutParticipant> placed, double bottom) => [
    for (final (i, box) in diagram.boxes.indexed)
      if (_columnsOf(i) case (final first, final last))
        _boxRound(box, placed[first].head, placed[last].foot, bottom),
  ];

  LaidOutBox _boxRound(SequenceBox box, Rect head, Rect foot, double bottom) {
    var rect = Rect.fromLTRB(
      head.left - _boxPad,
      _margin,
      foot.right + _boxPad,
      bottom,
    );
    final short = _titleWidth(box) - rect.width;
    // One participant narrower than the title: the box is as wide as that.
    if (box.title.isNotEmpty && short > 0) {
      rect = Rect.fromLTRB(
        rect.left - short / 2,
        rect.top,
        rect.right + short / 2,
        rect.bottom,
      );
    }
    return LaidOutBox(
      box: box,
      rect: rect,
      titleBox: Rect.fromLTWH(rect.left, rect.top + 4, rect.width, _line),
    );
  }

  // -- columns -------------------------------------------------------------

  /// Widens the gaps [items] need to fit their text.
  void _widen(List<SequenceItem> items) {
    for (final item in items) {
      switch (item) {
        case SequenceMessage(:final from, :final to, :final text):
          final i = _index[from]!;
          final j = _index[to]!;
          final width = widestLine(
            wrapLabel(text, _messageMaxWidth, style.fontSize),
            style.fontSize,
          );
          if (i == j) {
            final need = _loopWidth + 6 + width + _textPad;
            if (i + 1 < _widths.length) {
              _span(i, i + 1, need + _widths[i + 1] / 2);
            }
          } else {
            _span(math.min(i, j), math.max(i, j), width + 2 * _textPad);
          }
        case SequenceNote(:final placement, :final participants, :final text):
          final i = _index[participants.first]!;
          final need =
              widestLine(
                wrapLabel(text, _noteMaxWidth, style.fontSize),
                style.fontSize,
              ) +
              2 * _padX +
              2 * _noteOffset;
          if (placement == SequenceNotePlacement.rightOf &&
              i + 1 < _widths.length) {
            _span(i, i + 1, need);
          } else if (placement == SequenceNotePlacement.leftOf && i > 0) {
            _span(i - 1, i, need);
          }
        case SequenceBlock(:final sections):
          for (final section in sections) {
            _widen(section.items);
          }
        case SequenceShade(:final items):
          _widen(items);
        case SequenceActivation() || SequenceNumbering():
          break;
      }
    }
  }

  /// Widens the gaps between columns [i] and [j] evenly until their
  /// centres are at least [need] apart.
  void _span(int i, int j, double need) {
    var have = 0.0;
    for (var k = i; k < j; k++) {
      have += _gaps[k];
    }
    if (have >= need) return;
    final share = (need - have) / (j - i);
    for (var k = i; k < j; k++) {
      _gaps[k] += share;
    }
  }

  // -- rows ----------------------------------------------------------------

  /// Lays [items] down from [y]; what they reach across and where they end.
  _Extent _lay(List<SequenceItem> items, double y) {
    var bottom = y;
    var left = double.infinity;
    var right = double.negativeInfinity;
    for (final item in items) {
      final placed = switch (item) {
        SequenceMessage() => _message(item, bottom),
        SequenceNote() => _note(item, bottom),
        SequenceBlock() => _block(item, bottom),
        SequenceShade() => _shade(item, bottom),
        SequenceActivation() => _activation(item, bottom),
        SequenceNumbering() => _numbering(item, bottom),
      };
      bottom = placed.bottom;
      left = math.min(left, placed.left);
      right = math.max(right, placed.right);
    }
    return (bottom: bottom, left: left, right: right);
  }

  /// Nothing drawn at [y]: an item that only changes what follows.
  _Extent _nothing(double y) =>
      (bottom: y, left: double.infinity, right: double.negativeInfinity);

  _Extent _activation(SequenceActivation item, double y) {
    final column = _index[item.participant];
    if (column == null) return _nothing(y);
    if (item.active) {
      _activations.open(column, _centers[column], _lastArrow);
    } else {
      _activations.close(column, _lastArrow);
    }
    return _nothing(y);
  }

  /// As Mermaid counts: every message takes a number, seen or not, and an
  /// `autonumber` without one goes on from there.
  _Extent _numbering(SequenceNumbering item, double y) {
    _number = item.start ?? _number;
    _numberStep = item.step ?? _numberStep;
    _numbered = item.visible;
    return _nothing(y);
  }

  /// The badge of the next message's number, at its tail, and the count
  /// moved on; null while the numbers do not show.
  ({String number, Rect box})? _takeNumber(Offset tail) {
    final number = '$_number';
    _number += _numberStep;
    if (!_numbered) return null;
    final height = style.fontSize * 1.15;
    final width = DiagramMetrics.textWidth(number, style.fontSize * 0.8) + 6;
    return (
      number: number,
      box: Rect.fromCenter(
        center: tail,
        width: math.max(height, width),
        height: height,
      ),
    );
  }

  _Extent _shade(SequenceShade shade, double y) {
    final placed = _lay(shade.items, y + _shadePad);
    final empty = placed.left > placed.right;
    final rect = Rect.fromLTRB(
      (empty ? _centers.first : placed.left) - _shadePad,
      y,
      (empty ? _centers.first : placed.right) + _shadePad,
      placed.bottom,
    );
    _shades.add(LaidOutShade(shade: shade, rect: rect));
    return (
      bottom: rect.bottom + _blockGap,
      left: rect.left,
      right: rect.right,
    );
  }

  _Extent _message(SequenceMessage message, double y) {
    final lines = message.text.isEmpty
        ? const <String>[]
        : wrapLabel(message.text, _messageMaxWidth, style.fontSize);
    final textHeight = lines.length * _line;
    final width = widestLine(lines, style.fontSize);
    final sender = _index[message.from]!;
    final receiver = _index[message.to]!;
    if (sender == receiver) {
      final from = _activations.edge(sender, _centers[sender], right: true);
      final height = math.max(_loopHeight, textHeight);
      final numbered = _takeNumber(Offset(from, y));
      if (message.activates) {
        _activations.open(receiver, _centers[receiver], y + _loopHeight);
      }
      if (message.deactivates) _activations.close(sender, y + _loopHeight);
      _lastArrow = y + _loopHeight;
      final loop = Rect.fromLTWH(from, y, _loopWidth, _loopHeight);
      final box = Rect.fromLTWH(
        loop.right + 6,
        loop.center.dy - textHeight / 2,
        width,
        textHeight,
      );
      _messages.add(
        LaidOutMessage(
          message: message,
          y: y,
          fromX: from,
          toX: from,
          textBox: box,
          text: lines,
          loop: loop,
          number: numbered?.number,
          numberBox: numbered?.box,
        ),
      );
      return (bottom: y + height + _rowGap, left: from, right: box.right);
    }
    final arrowY = y + textHeight + 4;
    if (message.activates) {
      _activations.open(receiver, _centers[receiver], arrowY);
    }
    final rightward = _centers[receiver] > _centers[sender];
    final from = _activations.edge(sender, _centers[sender], right: rightward);
    final to = _activations.edge(
      receiver,
      _centers[receiver],
      right: !rightward,
    );
    if (message.deactivates) _activations.close(sender, arrowY);
    _lastArrow = arrowY;
    final numbered = _takeNumber(Offset(from, arrowY));
    final box = Rect.fromCenter(
      center: Offset((from + to) / 2, y + textHeight / 2),
      width: width,
      height: textHeight,
    );
    _messages.add(
      LaidOutMessage(
        message: message,
        y: arrowY,
        fromX: from,
        toX: to,
        textBox: box,
        text: lines,
        number: numbered?.number,
        numberBox: numbered?.box,
      ),
    );
    final badge = numbered?.box ?? Rect.fromLTRB(from, arrowY, from, arrowY);
    return (
      bottom: arrowY + _rowGap,
      left: math.min(math.min(badge.left, to), box.left),
      right: math.max(math.max(badge.right, to), box.right),
    );
  }

  _Extent _note(SequenceNote note, double y) {
    final lines = wrapLabel(note.text, _noteMaxWidth, style.fontSize);
    final width = widestLine(lines, style.fontSize) + 2 * _padX;
    final height = lines.length * _line + 2 * _padY;
    final first = _centers[_index[note.participants.first]!];
    final last = _centers[_index[note.participants.last]!];
    final rect = switch (note.placement) {
      SequenceNotePlacement.leftOf => Rect.fromLTWH(
        first - _noteOffset - width,
        y,
        width,
        height,
      ),
      SequenceNotePlacement.rightOf => Rect.fromLTWH(
        first + _noteOffset,
        y,
        width,
        height,
      ),
      // Over one lifeline, or reaching past both of two.
      SequenceNotePlacement.over => Rect.fromCenter(
        center: Offset((first + last) / 2, y + height / 2),
        width: math.max(width, (last - first).abs() + 2 * _textPad),
        height: height,
      ),
    };
    _notes.add(LaidOutNote(note: note, rect: rect, lines: lines));
    return (bottom: rect.bottom + _noteGap, left: rect.left, right: rect.right);
  }

  _Extent _block(SequenceBlock block, double y) {
    final tabHeight = _line + 6;
    final title = block.kind.title;
    final first = block.sections.first.label;
    final label = first.isEmpty ? '' : '[$first]';
    var cursor = y + tabHeight + 8;
    var left = double.infinity;
    var right = double.negativeInfinity;
    // The widest text the frame's top and its separators carry.
    var text = DiagramMetrics.textWidth(label, style.fontSize);
    final separators = <({double y, String label})>[];
    for (var i = 0; i < block.sections.length; i++) {
      final section = block.sections[i];
      if (i > 0) {
        final caption = section.label.isEmpty ? '' : '[${section.label}]';
        separators.add((y: cursor, label: caption));
        text = math.max(
          text,
          DiagramMetrics.textWidth(caption, style.fontSize),
        );
        cursor += _line + 8;
      }
      final placed = _lay(section.items, cursor);
      cursor = placed.bottom;
      left = math.min(left, placed.left);
      right = math.max(right, placed.right);
    }
    if (left > right) {
      // An empty block: a frame round nothing, at the first column.
      left = _centers.first;
      right = _centers.first;
    }
    final tabWidth = math.max<double>(
      DiagramMetrics.textWidth(title, style.fontSize) + 2 * _padX,
      44,
    );
    left -= _framePad;
    right = math.max(right + _framePad, left + tabWidth + text + 2 * _padX);
    final rect = Rect.fromLTRB(left, y, right, cursor);
    _frames.add(
      LaidOutFrame(
        block: block,
        rect: rect,
        tab: Rect.fromLTWH(left, y, tabWidth, tabHeight),
        label: label,
        separators: separators,
      ),
    );
    return (bottom: rect.bottom + _blockGap, left: left, right: right);
  }
}
