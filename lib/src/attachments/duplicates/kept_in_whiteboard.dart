/// The file kept in the place of its copies (#1582), on a whiteboard (#1612).
library;

import 'package:niman/src/attachments/duplicates/kept_instead.dart';
import 'package:niman/src/links/resolver.dart';
import 'package:niman/src/whiteboard/whiteboard_document.dart';
import 'package:niman/src/whiteboard/whiteboard_rewrite.dart';
import 'package:niman/src/whiteboard/whiteboard_targets.dart';

/// What [KeptInstead] does for the text of a note, for a whiteboard: the path
/// of a card or of a group's background becomes the path of the file kept, and
/// the links of a text card are written as a note's are.
final class KeptInWhiteboard {
  /// The file [_instead] keeps, for the whiteboards of the library at the
  /// absolute path [_root], whose index still has the copies.
  const new(this._instead, {required this._resolver, required this._root});

  final KeptInstead _instead;
  final LinkResolver _resolver;
  final String _root;

  /// [text], the whiteboard at [from], naming the file kept instead of the
  /// copies, and the copies it named; null when it cannot be made to.
  ///
  /// The text comes back as it is when it names none.
  Future<({String text, Set<String> named})?> rewrite(
    String text, {
    required String from,
  }) async {
    final WhiteboardDocument whiteboard;
    try {
      whiteboard = WhiteboardDocument.parse(text);
    } on WhiteboardParseException {
      return null;
    }
    final named = <String>{};
    final changes = <String, Map<String, Object?>>{};
    final files = await _copiesOf(whiteboard, from);
    for (final node in whiteboard.nodes) {
      if (files[whiteboardFileOf(node)] case final copy?) {
        named.add(copy);
        changes[node.id] = {node.isFile ? 'file' : 'background': _instead.kept};
      }
      if (!node.isText) continue;
      final written = node.text ?? '';
      final next = await _instead.rewrite(written, from: from);
      if (next == null) return null;
      named.addAll(next.named);
      if (next.text != written) changes[node.id] = {'text': next.text};
    }
    if (named.isEmpty) return (text: text, named: named);
    final next = withWhiteboardFields(text, changes);
    // Not taken on trust, as a note's links are not: a card whose id is there
    // twice, for one, is left as it is.
    if (next == null || await _namesCopy(next, from)) return null;
    return (text: next, named: named);
  }

  Future<bool> _namesCopy(String text, String from) async {
    final whiteboard = WhiteboardDocument.parse(text);
    if ((await _copiesOf(whiteboard, from)).isNotEmpty) return true;
    for (final node in whiteboard.nodes) {
      if (!node.isText) continue;
      final named = await _instead.namedIn(node.text ?? '', from: from);
      if (named.isNotEmpty) return true;
    }
    return false;
  }

  /// The copy each path of [whiteboard] names, by the path as it is written.
  Future<Map<String, String>> _copiesOf(
    WhiteboardDocument whiteboard,
    String from,
  ) async {
    final files = await resolveCanvasFiles(
      {for (final node in whiteboard.nodes) ?whiteboardFileOf(node)},
      _resolver,
      root: _root,
      whiteboardPath: from,
    );
    return {
      for (final MapEntry(key: written, value: path) in files.entries)
        if (_instead.copies.contains(path)) written: path,
    };
  }
}
