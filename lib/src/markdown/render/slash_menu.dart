import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:niman/src/editor/context_menu_items.dart';
import 'package:niman/src/editor/slash_menu_items.dart';
import 'package:niman/src/markdown/edit/selection_model.dart';
import 'package:niman/src/markdown/render/slash_panel.dart';
import 'package:niman/src/markdown/render/suggest_panel_parts.dart';
import 'package:niman/src/markdown/source_buffer.dart';

/// The `/` menu of the source view (#1465): a `/` typed at the start of an
/// empty line lists what can be inserted, the words after it filter the list,
/// and the row chosen takes the place of what was typed.
///
/// The view owns it and tells it when the caret moved or the text changed
/// ([refresh]), as it tells the wikilink suggester. It writes nothing but the
/// removal of the `/…`: each row is an action of the context menu, run on the
/// empty line that leaves.
final class SlashMenuController extends ChangeNotifier {
  /// A menu over the view's [_buffer] and [_selection].
  new({
    required this._buffer,
    required this._selection,
    required this._items,
    required this._isProse,
    required this._replace,
    required this._caretRect,
    required this._noteBox,
    required this._caretMoves,
  });

  /// The note the view draws.
  final SourceBuffer Function() _buffer;

  /// The caret.
  final SelectionModel Function() _selection;

  /// The editor's context menu, or null for a surface without one.
  final ContextMenuPart? Function() _items;

  /// Whether a line is the note's text: not code, maths or frontmatter, and
  /// read already.
  final bool Function(int line) _isProse;

  /// Replaces a range of the note, as one undoable edit.
  final void Function(int start, int end, String text, SelectionModel caret)
  _replace;

  /// The caret's rectangle in global coordinates.
  final Rect? Function() _caretRect;

  /// The note's own box.
  final RenderBox? Function() _noteBox;

  /// What moves the caret on screen.
  final Listenable Function() _caretMoves;

  /// The overlay the panel is drawn in.
  final OverlayPortalController overlay = OverlayPortalController();

  /// Everything the open menu can list, read when it opened; null while it is
  /// closed.
  List<ContextMenuAction>? _all;

  List<ContextMenuAction> _rows = const [];
  String _query = '';
  int _selected = 0;

  /// The line, by its offset, whose menu Escape closed: it stays closed until
  /// the `/` goes.
  int? _dismissed;

  bool _disposed = false;

  /// Whether the panel is up.
  bool get isShown => _all != null;

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }

  /// The `/…` the caret ends, or null: a line that is nothing else.
  ({int start, String query})? _typed() {
    final selection = _selection();
    if (!selection.isCollapsed) return null;
    final buffer = _buffer();
    final caret = selection.extent.clamp(0, buffer.length);
    final line = buffer.lineOf(caret);
    final start = buffer.offsetOfLine(line);
    final length = buffer.lineLengthAt(line);
    // The length first: the caret's line may be a whole book.
    if (length == 0 || length > _longest || caret != start + length) {
      return null;
    }
    final text = buffer.lineAt(line);
    if (!text.startsWith('/') || text.startsWith('/ ')) return null;
    if (!_isProse(line)) return null;
    return (start: start, query: text.substring(1));
  }

  /// Longer than any row's name in any language.
  static const int _longest = 60;

  /// Opens, filters or closes the panel for where the caret is now. Only an
  /// edit — [typed] — opens it.
  void refresh({bool typed = false}) {
    if (_disposed) return;
    final typing = _typed();
    if (typing == null) {
      _dismissed = null;
      close();
      return;
    }
    if (_dismissed == typing.start || (!typed && !isShown)) return;
    final all = _all ?? slashMenuItems(_items() ?? const []);
    final rows = matchSlashItems(all, typing.query);
    // A path, or a word that is no insert: nothing in the writer's way.
    if (rows.isEmpty) {
      close();
      return;
    }
    if (_all == null || typing.query != _query) _selected = 0;
    _all = all;
    _rows = rows;
    _query = typing.query;
    notifyListeners();
    overlay.show();
  }

  /// Closes the panel.
  void close() {
    if (_all == null) return;
    _all = null;
    notifyListeners();
    overlay.hide();
  }

  /// Drops the panel from a `didUpdateWidget`, inside the build, where the
  /// portal cannot be hidden: it is once the frame is over.
  void dropInUpdate() {
    if (_all == null) return;
    _all = null;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_disposed && _all == null) overlay.hide();
    });
  }

  /// The keys the panel owns while it is open: Escape closes it, Up and Down
  /// move, Enter and Tab insert. Null for a key it does not take.
  KeyEventResult? handleKey(LogicalKeyboardKey key, {required bool modified}) {
    if (!isShown || modified) return null;
    if (key == LogicalKeyboardKey.escape) {
      _dismissed = _typed()?.start;
      close();
    } else if (key == LogicalKeyboardKey.arrowUp) {
      _move(-1);
    } else if (key == LogicalKeyboardKey.arrowDown) {
      _move(1);
    } else if (key == LogicalKeyboardKey.tab ||
        key == LogicalKeyboardKey.enter ||
        key == LogicalKeyboardKey.numpadEnter) {
      _run(_selected);
    } else {
      return null;
    }
    return KeyEventResult.handled;
  }

  /// Around the list: the last row is one step above the first.
  void _move(int by) {
    _selected = (_selected + by) % _rows.length;
    notifyListeners();
  }

  /// Takes the `/…` off the line and runs the row at [index] on it.
  void _run(int index) {
    final typing = _typed();
    final action = _rows.elementAtOrNull(index);
    close();
    if (typing == null || action == null) return;
    _replace(
      typing.start,
      typing.start + 1 + typing.query.length,
      '',
      SelectionModel.at(typing.start),
    );
    action.onPressed?.call();
  }

  /// The panel where the caret is.
  Widget buildOverlay(BuildContext context) {
    if (!isShown) return const SizedBox.shrink();
    return SuggestPanelAtCaret(
      caretMoves: _caretMoves(),
      caretRect: _caretRect,
      noteBox: _noteBox,
      heightOf: (rowHeight, {required keys}) =>
          slashPanelHeight(_rows.length, rowHeight: rowHeight, keys: keys),
      builder: (rowHeight, {required keys}) => SlashPanel(
        items: _rows,
        selected: _selected,
        query: _query,
        onPick: _run,
        rowHeight: rowHeight,
        keys: keys,
      ),
    );
  }
}
