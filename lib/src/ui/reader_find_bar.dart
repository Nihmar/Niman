/// The bar a reader's find opens above its pages (#1472, #1498): the text to
/// find, where the current hit is among the hits, the way to the next and the
/// previous, the list of every hit where the reader has one, and closing it.
/// A PDF's and a book's share it, so the two search alike.
library;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:niman/src/ui/strings.dart';

/// What the bar shows of a search, and what it asks of it.
///
/// A search has more hits than it counts when it stopped at a limit:
/// [truncated] says so, and the bar writes the count with a `+`.
abstract interface class ReaderFindSource implements Listenable {
  /// How many hits there are so far.
  int get count;

  /// The hit being shown, from 1; 0 while none is.
  int get current;

  /// Whether the search stopped at its limit, with more hits to come.
  bool get truncated;

  /// Whether the document is still being searched.
  bool get searching;

  /// The text searched; empty while there is none.
  String get query;

  /// Searches for [text]; an empty text clears the hits.
  void find(String text);

  /// Goes to the next hit, wrapping to the first.
  void next();

  /// Goes to the previous hit, wrapping to the last.
  void previous();
}

/// A request that a find bar's field take the keyboard: the reader's way to
/// say that the writer asked for the bar, as it opens and again each time the
/// writer asks while it is open.
///
/// A request made before the bar exists waits for it, so the reader does not
/// need to know whether the bar is built yet. A bar the reader opens for
/// another reason — a hit of the library search (#1510) — is opened with no
/// request, and leaves the keyboard where it was.
final class ReaderFindFocus extends ChangeNotifier {
  bool _pending = false;

  /// Asks for the field to take the keyboard, with its text selected.
  void raise() {
    _pending = true;
    notifyListeners();
  }

  /// Whether a request is waiting; taking it answers it.
  bool _take() {
    final waiting = _pending;
    _pending = false;
    return waiting;
  }
}

/// Something else a reader does with what it finds, as the bar's button for
/// it: pressable, or greyed when `run` is null, with what it does or why it
/// cannot in `tooltip`.
typedef ReaderFindAction = ({
  Key key,
  IconData icon,
  String tooltip,
  VoidCallback? run,
});

/// The button of a [ReaderFindAction].
final class ReaderFindActionButton extends StatelessWidget {
  /// The button of [action].
  const new(this.action, {super.key});

  /// What it does.
  final ReaderFindAction action;

  @override
  Widget build(BuildContext context) => IconButton(
    key: action.key,
    tooltip: action.tooltip,
    icon: Icon(action.icon),
    visualDensity: VisualDensity.compact,
    onPressed: action.run,
  );
}

/// The find bar of a reader, over [source]; [onClose] puts it away, and
/// [onList], where there is one, opens the list of every hit.
///
/// The field says what the source searches for, also when the reader was sent
/// to another word (#1510): a hit of the library search opens the book on its
/// words. The keyboard is raised only when [focus] asks for it: `autofocus`
/// leaves it where it is while the book holds it, and does nothing for a bar
/// that is open already.
final class ReaderFindBar extends StatefulWidget {
  /// The bar for [source].
  const new({
    required this.source,
    required this.onClose,
    required this.focus,
    this.onList,
    this.action,
    super.key,
  });

  /// From how wide a bar has room for [action].
  static const double roomForAction = 480;

  /// The search it shows and drives.
  final ReaderFindSource source;

  /// Called when the bar is closed.
  final VoidCallback onClose;

  /// Opens the list of every hit; null where the reader has none.
  final VoidCallback? onList;

  /// What else the reader does with the words, where the bar is
  /// [roomForAction] wide; null where there is nothing.
  final ReaderFindAction? action;

  /// Where the reader asks for the field to take the keyboard.
  final ReaderFindFocus focus;

  @override
  State<ReaderFindBar> createState() => _ReaderFindBarState();
}

final class _ReaderFindBarState extends State<ReaderFindBar> {
  late final TextEditingController _text = TextEditingController(
    text: widget.source.query,
  );
  final FocusNode _node = FocusNode(debugLabel: 'reader find');

  @override
  void initState() {
    super.initState();
    widget.source.addListener(_follow);
    widget.focus.addListener(_raise);
    _raise();
  }

  @override
  void didUpdateWidget(ReaderFindBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.focus, widget.focus)) {
      oldWidget.focus.removeListener(_raise);
      widget.focus.addListener(_raise);
      _raise();
    }
    if (identical(oldWidget.source, widget.source)) return;
    oldWidget.source.removeListener(_follow);
    widget.source.addListener(_follow);
    _follow();
  }

  /// Writes what is searched, when it is not what was typed here.
  void _follow() {
    final query = widget.source.query;
    if (_text.text != query) _text.text = query;
  }

  /// Takes the keyboard, with the text selected, when it is asked for. A
  /// field that is not in the tree yet takes it as it is put there.
  void _raise() {
    if (!widget.focus._take()) return;
    _text.selection = TextSelection(
      baseOffset: 0,
      extentOffset: _text.text.length,
    );
    _node.requestFocus();
  }

  @override
  void dispose() {
    widget.source.removeListener(_follow);
    widget.focus.removeListener(_raise);
    _node.dispose();
    _text.dispose();
    super.dispose();
  }

  String _status(ReaderFindSource source) {
    if (source.query.isEmpty) return '';
    if (source.count == 0) {
      return source.searching ? '...' : AppStrings.searchNoMatches;
    }
    final more = source.truncated ? '+' : '';
    final busy = source.searching ? '...' : '';
    return '${source.current} / ${source.count}$more$busy';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final source = widget.source;
    return Material(
      color: theme.colorScheme.surfaceContainer,
      child: LayoutBuilder(
        builder: (context, box) => Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          child: ListenableBuilder(
            listenable: source,
            builder: (context, _) => _row(
              theme,
              source,
              action: box.maxWidth >= ReaderFindBar.roomForAction
                  ? widget.action
                  : null,
            ),
          ),
        ),
      ),
    );
  }

  Widget _row(
    ThemeData theme,
    ReaderFindSource source, {
    required ReaderFindAction? action,
  }) => Row(
    children: [
      Expanded(
        child: CallbackShortcuts(
          bindings: {
            const SingleActivator(LogicalKeyboardKey.escape): widget.onClose,
          },
          child: TextField(
            key: const Key('reader-find-field'),
            controller: _text,
            focusNode: _node,
            textInputAction: TextInputAction.search,
            decoration: InputDecoration(
              hintText: AppStrings.editorFindHint,
              isDense: true,
              border: InputBorder.none,
            ),
            onChanged: source.find,
            onSubmitted: (_) => source.next(),
          ),
        ),
      ),
      Text(
        _status(source),
        key: const Key('reader-find-status'),
        style: theme.textTheme.labelSmall?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
        ),
      ),
      if (action != null) ReaderFindActionButton(action),
      if (widget.onList case final list?)
        IconButton(
          key: const Key('reader-find-list'),
          tooltip: AppStrings.readerFindListTooltip,
          icon: const Icon(Icons.list),
          visualDensity: VisualDensity.compact,
          onPressed: source.count == 0 ? null : list,
        ),
      IconButton(
        key: const Key('reader-find-previous'),
        tooltip: AppStrings.editorFindPreviousTooltip,
        icon: const Icon(Icons.keyboard_arrow_up),
        visualDensity: VisualDensity.compact,
        onPressed: source.count == 0 ? null : source.previous,
      ),
      IconButton(
        key: const Key('reader-find-next'),
        tooltip: AppStrings.editorFindNextTooltip,
        icon: const Icon(Icons.keyboard_arrow_down),
        visualDensity: VisualDensity.compact,
        onPressed: source.count == 0 ? null : source.next,
      ),
      IconButton(
        key: const Key('reader-find-close'),
        tooltip: AppStrings.editorFindCloseTooltip,
        icon: const Icon(Icons.close),
        visualDensity: VisualDensity.compact,
        onPressed: widget.onClose,
      ),
    ],
  );
}
