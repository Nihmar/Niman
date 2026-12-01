import 'package:niman/src/markdown/block.dart';
import 'package:niman/src/markdown/edit/bracket_match.dart';
import 'package:niman/src/markdown/edit/selection_model.dart';
import 'package:niman/src/markdown/source_buffer.dart';

/// The pair of brackets the source view boxes (#1405): the one next to the
/// caret and the one it pairs with, or the bracket alone when nothing
/// balances it.
///
/// Found when the caret moves or the note changes — once, not per line or
/// per frame — and only for a collapsed caret. The search is bounded
/// ([matchBracket]) and keeps to the block the caret is in.
final class SourceBrackets {
  /// The pair of the caret of [_selection] over [_buffer].
  new({
    required this._buffer,
    required this._selection,
    required this._blockOf,
    required this._inCode,
    required this._live,
  });

  /// The note the view draws.
  final SourceBuffer Function() _buffer;

  /// The caret.
  final SelectionModel Function() _selection;

  /// The block holding a line, or null while it is not known.
  final Block? Function(int line) _blockOf;

  /// Whether the character at a local offset of a line is code.
  final bool Function(int line, int local) _inCode;

  /// Whether the note is drawn as `live`.
  final bool Function() _live;

  BracketMatch? _match;
  int _revision = -1;
  int _extent = -1;
  bool _collapsed = false;
  bool _stale = true;

  /// Forgets what was found: the colours it depends on were read again.
  void invalidate() => _stale = true;

  /// The pair now, found again only when the caret or the note moved.
  BracketMatch? get match {
    final buffer = _buffer();
    final selection = _selection();
    if (!_stale &&
        _revision == buffer.revision &&
        _extent == selection.extent &&
        _collapsed == selection.isCollapsed) {
      return _match;
    }
    _stale = false;
    _revision = buffer.revision;
    _extent = selection.extent;
    _collapsed = selection.isCollapsed;
    return _match = selection.isCollapsed ? _find(buffer, selection) : null;
  }

  /// Finds the pair again, and says whether it is another than before: the
  /// caret that moved among brackets redraws the note, one that moved among
  /// words does not.
  bool refresh() {
    final before = _match;
    return before != match;
  }

  /// Where the caret goes to reach the bracket's partner — after a closer,
  /// before an opener — or null when there is none.
  int? get jumpTarget {
    final found = match;
    final partner = found?.partner;
    if (found == null || partner == null) return null;
    return partner > found.at ? partner + 1 : partner;
  }

  /// The brackets boxed in `[start, end)` of the note, as offsets local to
  /// `start`, each with whether it has its pair.
  List<(int, bool)> within(int start, int end) {
    final found = match;
    if (found == null) return const <(int, bool)>[];
    final partner = found.partner;
    return <(int, bool)>[
      if (found.at >= start && found.at < end)
        (found.at - start, partner != null),
      if (partner != null && partner >= start && partner < end)
        (partner - start, true),
    ];
  }

  BracketMatch? _find(SourceBuffer buffer, SelectionModel selection) {
    final caret = selection.extent.clamp(0, buffer.length);
    final line = buffer.lineOf(caret);
    final block = _blockOf(line);
    // A table `live` draws as a grid shows no source to box.
    if (block != null && block.kind == BlockKind.table && _live()) return null;
    final lower = block == null ? 0 : buffer.offsetOfLine(block.startLine);
    final upper = block == null || block.endLine >= buffer.lineCount
        ? buffer.length
        : buffer.offsetOfLine(block.endLine);
    return matchBracket(
      buffer,
      caret,
      lower: lower,
      upper: upper,
      inCode: (offset) {
        final at = buffer.lineOf(offset);
        return _inCode(at, offset - buffer.offsetOfLine(at));
      },
    );
  }
}
