/// How a whiteboard's file is laid out (#1608): the indentation, the line
/// ending and the spaces a new card or arrow is written with, read from the
/// file itself.
library;

import 'package:niman/src/whiteboard/json_entries.dart';
import 'package:niman/src/whiteboard/json_raw.dart';
import 'package:niman/src/whiteboard/json_spans.dart';

/// The layout of one file.
final class WhiteboardStyle {
  /// The layout of [text], whose object is [root]. What the file does not say
  /// is as Obsidian writes it: a tab for each level, one card a line, no
  /// spaces in it.
  factory of(String text, JsonSpannedObject root) {
    final open = root.members.isEmpty
        ? (text.contains('\r\n') ? '\r\n\t' : '\n\t')
        : text.substring(root.start + 1, root.members.first.keyStart);
    final at = open.lastIndexOf('\n');
    final arrays = [
      for (final key in const ['nodes', 'edges'])
        if (root.member(key)?.value case final JsonSpannedArray array
            when array.items.isNotEmpty)
          array,
    ];
    return WhiteboardStyle._(
      text,
      rootOpen: open,
      rootClose: root.members.isEmpty ? open.substring(0, at + 1) : null,
      indent: at < 0 ? null : open.substring(at + 1),
      colon: root.members.isEmpty ? ':' : _colonOf(text, root.members.last),
      filled: arrays,
    );
  }

  const new _(
    this._text, {
    required this._rootOpen,
    required this._rootClose,
    required this._indent,
    required this._colon,
    required this._filled,
  });

  final String _text;
  final String _rootOpen;
  final String? _rootClose;

  /// The indentation of the file's own members, or null when it is written
  /// on one line.
  final String? _indent;

  final String _colon;

  /// The arrays that hold something.
  final List<JsonSpannedArray> _filled;

  /// How the file's own members are laid out.
  JsonGaps rootGaps(JsonSpannedObject root) => _gapsOf(
    root.start,
    root.end,
    memberSpans(root),
    fallback: (
      open: _rootOpen,
      between: ',$_rootOpen',
      close: _rootClose ?? '',
    ),
  );

  /// How the items of [array] are laid out; null is an array the file does
  /// not have, laid out as the other one is.
  JsonGaps arrayGaps(JsonSpannedArray? array) {
    final like = array != null && array.items.isNotEmpty
        ? array
        : _filled.firstOrNull;
    if (like != null) {
      return _gapsOf(like.start, like.end, itemSpans(like));
    }
    final indent = _indent;
    if (indent == null) return (open: '', between: ',$_space', close: '');
    final open = '$_rootOpen$indent';
    return (open: open, between: ',$open', close: _rootOpen);
  }

  /// `"key": value`, for a member added to the file's own object.
  String rootMember(String key, String value) =>
      '${encodeJson(key)}$_colon$value';

  /// An object of [fields] as an item of [array], written as the item before
  /// it is.
  String item(Map<String, Object?> fields, JsonSpannedArray? array) {
    final like = _exampleFor(array);
    final colon = like == null ? _colon : _colonOf(_text, like.members.last);
    final space = colon.endsWith(' ') ? ' ' : '';
    var open = '';
    var close = '';
    var between = ',$space';
    if (like != null) {
      final members = like.members;
      open = _text.substring(like.start + 1, members.first.keyStart);
      close = _text.substring(members.last.value.end, like.end - 1);
      if (open.contains('\n')) {
        between = ',$open';
      } else if (members.length > 1) {
        final gap = _text.substring(members[0].value.end, members[1].keyStart);
        if (!gap.contains('\n')) between = gap;
      }
    }
    final written = [
      for (final MapEntry(:key, :value) in fields.entries)
        '${encodeJson(key)}$colon${encodeJson(value)}',
    ];
    return '{$open${written.join(between)}$close}';
  }

  String get _space => _colon.endsWith(' ') ? ' ' : '';

  JsonSpannedObject? _exampleFor(JsonSpannedArray? array) {
    for (final from in [
      if (array != null && array.items.isNotEmpty) array,
      ..._filled,
    ]) {
      if (from.items.last case final JsonSpannedObject object
          when object.members.isNotEmpty) {
        return object;
      }
    }
    return null;
  }

  JsonGaps _gapsOf(
    int start,
    int end,
    List<({int start, int end})> spans, {
    JsonGaps? fallback,
  }) {
    if (spans.isEmpty) return fallback!;
    final open = _text.substring(start + 1, spans.first.start);
    final String between;
    if (spans.length > 1) {
      between = _text.substring(spans[spans.length - 2].end, spans.last.start);
    } else {
      between = open.contains('\n') ? ',$open' : ',$_space';
    }
    return (
      open: open,
      between: between,
      close: _text.substring(spans.last.end, end - 1),
    );
  }

  static String _colonOf(String text, JsonMember member) =>
      text.substring(member.keyEnd, member.value.start);
}

/// Where the members of [object] are, key and value.
List<({int start, int end})> memberSpans(JsonSpannedObject object) => [
  for (final member in object.members)
    (start: member.keyStart, end: member.value.end),
];

/// Where the items of [array] are.
List<({int start, int end})> itemSpans(JsonSpannedArray array) => [
  for (final item in array.items) (start: item.start, end: item.end),
];
