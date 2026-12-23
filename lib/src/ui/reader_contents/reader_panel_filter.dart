/// The filter over a list of the reader's panel — the contents, the bookmarks
/// — and the keys it has: its arrows move over the rows, Enter goes to the one
/// they are on, and Esc clears it, then leaves.
library;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:niman/src/core/name_sort_key.dart';

/// What the filter leaves of a list, and the row the keys are on. It is told
/// of the list by [relist], and tells of the rows it leaves.
final class ReaderPanelFilter extends ChangeNotifier {
  /// The filter of a list whose rows say [textOf], of which [isEnabled] have
  /// somewhere to go, and where [current] is being read.
  new({
    required this.textOf,
    required this.isEnabled,
    required this.current,
    required this.onPick,
    required this.onLeave,
  });

  /// What the filter looks for a row in.
  final String Function(int index) textOf;

  /// Whether a row can be gone to.
  final bool Function(int index) isEnabled;

  /// The row being read; -1 with none.
  final int Function() current;

  /// Enter, on a row.
  final ValueChanged<int> onPick;

  /// Esc, with no filter to clear.
  final VoidCallback onLeave;

  /// The filter's text.
  final TextEditingController text = TextEditingController();

  /// The filter's focus.
  final FocusNode focus = FocusNode(debugLabel: 'contents filter');

  /// The row the keys are on; null while they are on none.
  final ValueNotifier<int?> cursor = ValueNotifier<int?>(null);

  List<int> _all = const [];

  /// The rows left, by their index in the list.
  List<int> get rows => _rows;
  List<int> _rows = const [];

  /// How many rows the list has.
  int get length => _all.length;

  /// Whether the list is filtered.
  bool get isActive => _query.isNotEmpty;

  /// The texts as the filter compares them, read once it is used.
  List<String>? _folded;

  /// The filter as it was last applied.
  String _query = '';

  /// The list has [count] rows now. It is another file's, whose filter was of
  /// the one before, unless they are to [keep] it.
  void relist(int count, {bool keep = false}) {
    if (!keep) {
      text.clear();
      _query = '';
    }
    _folded = null;
    _all = List.generate(count, (index) => index, growable: false);
    _rows = _matching();
    cursor.value = keep && _query.isNotEmpty ? _enabledFrom(0, 1) : null;
  }

  /// The rows the filter leaves: those with it in their text, whatever their
  /// case and their accents.
  List<int> _matching() {
    if (_query.isEmpty) return _all;
    final texts = _folded ??= [
      for (final index in _all) foldName(textOf(index)),
    ];
    return [
      for (final index in _all)
        if (texts[index].contains(_query)) index,
    ];
  }

  void _filtered(String text) {
    final query = foldName(text).trim();
    if (query == _query) return;
    _query = query;
    _rows = _matching();
    notifyListeners();
    // Enter goes to the first found, until the arrows say another.
    cursor.value = query.isEmpty ? null : _enabledFrom(0, 1);
  }

  /// The first row listed, from the one at [from] on by [step], there is a
  /// place to go to; null when there is none.
  int? _enabledFrom(int from, int step) {
    for (var row = from; row >= 0 && row < _rows.length; row += step) {
      if (isEnabled(_rows[row])) return _rows[row];
    }
    return null;
  }

  /// An arrow: from the row the keys are on, else from the one read.
  void _move(int step) {
    final on = _rows.indexOf(cursor.value ?? current());
    final next = _enabledFrom(on == -1 ? 0 : on + step, step);
    if (next != null) cursor.value = next;
  }

  void _enter() {
    final on = cursor.value;
    if (on != null) onPick(on);
  }

  void _escape() {
    if (text.text.isEmpty) return onLeave();
    text.clear();
    _filtered('');
  }

  late final Map<ShortcutActivator, VoidCallback> _keys = {
    const SingleActivator(LogicalKeyboardKey.arrowDown): () => _move(1),
    const SingleActivator(LogicalKeyboardKey.arrowUp): () => _move(-1),
    const SingleActivator(LogicalKeyboardKey.escape): _escape,
  };

  /// The keys are the input method's while it composes a word: the arrows
  /// choose among its candidates, Esc cancels it.
  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    final composing = text.value.composing;
    if (composing.isValid && !composing.isCollapsed) {
      return KeyEventResult.ignored;
    }
    for (final MapEntry(key: activator, value: run) in _keys.entries) {
      if (!activator.accepts(event, HardwareKeyboard.instance)) continue;
      run();
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  @override
  void dispose() {
    text.dispose();
    focus.dispose();
    cursor.dispose();
    super.dispose();
  }
}

/// [child], a list with its filter over it, whose keys are [filter]'s.
final class ReaderPanelFilterKeys extends StatelessWidget {
  /// Gives [child] the keys of [filter].
  const new({required this.filter, required this.child, super.key});

  /// The filter.
  final ReaderPanelFilter filter;

  /// The filter's field, and the list.
  final Widget child;

  @override
  Widget build(BuildContext context) => Focus(
    canRequestFocus: false,
    skipTraversal: true,
    onKeyEvent: filter._onKey,
    child: child,
  );
}

/// The field of [filter]: what it is for, [hint], and at its end the [count],
/// where the head has no room for it.
final class ReaderPanelFilterField extends StatelessWidget {
  /// The field, keyed [fieldKey].
  const new({
    required this.filter,
    required this.fieldKey,
    required this.hint,
    this.count,
    super.key,
  });

  /// The filter.
  final ReaderPanelFilter filter;

  /// The key of the text field.
  final Key fieldKey;

  /// What it says while it is empty.
  final String hint;

  /// How far the reading is in the list.
  final Widget? count;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final count = this.count;
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
      child: TextField(
        key: fieldKey,
        controller: filter.text,
        focusNode: filter.focus,
        textInputAction: TextInputAction.go,
        decoration: InputDecoration(
          hintText: hint,
          hintMaxLines: 1,
          prefixIcon: const Icon(Icons.search),
          suffixIcon: count == null
              ? null
              : Padding(
                  padding: const EdgeInsetsDirectional.only(start: 8, end: 12),
                  child: DefaultTextStyle(
                    style: theme.textTheme.labelSmall!.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                    child: count,
                  ),
                ),
          suffixIconConstraints: const BoxConstraints(),
          isDense: true,
          border: const OutlineInputBorder(),
        ),
        onChanged: filter._filtered,
        // Not the field's own way to finish, which lets go of the
        // keyboard: the next arrow is for the list.
        onEditingComplete: filter._enter,
      ),
    );
  }
}
