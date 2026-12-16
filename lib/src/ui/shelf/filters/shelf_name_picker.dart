import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:niman/src/shelf/grid/shelf_name.dart';
import 'package:niman/src/ui/device_shape.dart';
import 'package:niman/src/ui/pointer_density.dart';
import 'package:niman/src/ui/shelf/filters/shelf_choice_row.dart';
import 'package:niman/src/ui/shelf/filters/shelf_controls.dart';
import 'package:niman/src/ui/strings.dart';

/// Opens the list of names to choose an author or a series from (#1523): a
/// dialog on a wide window, a sheet on a phone. [onPicked] is called with
/// the name chosen, or null for the row that takes the choice off; closing
/// the list calls nothing.
Future<void> showShelfNamePicker(
  BuildContext context, {
  required String title,
  required String anyLabel,
  required ShelfName? current,
  required ShelfNameLoader load,
  required ValueChanged<ShelfName?> onPicked,
}) {
  Widget picker(BuildContext context) => ShelfNamePicker(
    title: title,
    anyLabel: anyLabel,
    current: current,
    load: load,
    onPicked: (name) {
      Navigator.of(context).pop();
      onPicked(name);
    },
  );
  if (isWideShell(context)) {
    return showDialog<void>(
      context: context,
      builder: (context) => Dialog(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420, maxHeight: 520),
          child: picker(context),
        ),
      ),
    );
  }
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (context) => Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: picker(context),
    ),
  );
}

/// The names to choose from, found as the user types (#1523).
///
/// Each keystroke waits out a short pause and asks [load] again; an answer
/// that comes after a later question is dropped. The names are built as they
/// scroll into view, at most [limit] of them.
final class ShelfNamePicker extends StatefulWidget {
  /// The list of the names [load] finds, [current] checked.
  const new({
    required this.title,
    required this.anyLabel,
    required this.current,
    required this.load,
    required this.onPicked,
    super.key,
  });

  /// How long the typing pauses before the names are asked again.
  static const Duration pause = Duration(milliseconds: 200);

  /// The most names shown.
  static const int limit = 200;

  /// The list's heading.
  final String title;

  /// The first row, which takes the choice off.
  final String anyLabel;

  /// The name in force.
  final ShelfName? current;

  /// Finds the names that contain a text.
  final ShelfNameLoader load;

  /// Called with the name chosen, or null for none.
  final ValueChanged<ShelfName?> onPicked;

  @override
  State<ShelfNamePicker> createState() => _ShelfNamePickerState();
}

final class _ShelfNamePickerState extends State<ShelfNamePicker> {
  final TextEditingController _find = TextEditingController();
  late final FocusNode _focus = FocusNode(onKeyEvent: _onKey);
  Timer? _timer;
  int _asked = 0;
  List<ShelfName> _names = const [];
  bool _loading = true;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    unawaited(_ask(''));
  }

  @override
  void dispose() {
    _timer?.cancel();
    _focus.dispose();
    _find.dispose();
    super.dispose();
  }

  void _typed(String text) {
    _timer?.cancel();
    _timer = Timer(ShelfNamePicker.pause, () => _ask(text));
  }

  void _submitted(String text) {
    _timer?.cancel();
    unawaited(_ask(text));
  }

  Future<void> _ask(String matching) async {
    final mine = ++_asked;
    setState(() {
      _loading = true;
      _failed = false;
    });
    try {
      final names = await widget.load(matching.trim());
      if (!mounted || mine != _asked) return;
      setState(() {
        _names = names.take(ShelfNamePicker.limit).toList();
        _loading = false;
      });
    } on Object {
      if (!mounted || mine != _asked) return;
      setState(() {
        _failed = true;
        _loading = false;
      });
    }
  }

  // A single line takes the arrows for the caret: Down goes to the list.
  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (event is KeyUpEvent ||
        event.logicalKey != LogicalKeyboardKey.arrowDown) {
      return KeyEventResult.ignored;
    }
    FocusScope.of(context).nextFocus();
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: Text(widget.title, style: theme.textTheme.titleMedium),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: TextField(
            key: const Key('shelf-name-find'),
            controller: _find,
            focusNode: _focus,
            // A thumb's keyboard would cover half the list unasked.
            autofocus: pointerDense(theme),
            textInputAction: TextInputAction.search,
            onChanged: _typed,
            onSubmitted: _submitted,
            decoration: InputDecoration(
              isDense: true,
              hintText: AppStrings.shelfFindName,
              prefixIcon: const Icon(Icons.search),
              border: const OutlineInputBorder(),
            ),
          ),
        ),
        // The bar's room is kept while it is hidden.
        SizedBox(
          height: 4,
          child: _loading ? const LinearProgressIndicator() : null,
        ),
        Flexible(child: _body(theme)),
      ],
    );
  }

  Widget _body(ThemeData theme) {
    if (_failed) {
      return Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(AppStrings.shelfLoadFailed, textAlign: TextAlign.center),
            TextButton(
              key: const Key('shelf-name-retry'),
              onPressed: () => _ask(_find.text),
              child: Text(AppStrings.actionRetry),
            ),
          ],
        ),
      );
    }
    final current = widget.current;
    return ListView.builder(
      key: const Key('shelf-name-list'),
      shrinkWrap: true,
      itemCount: _names.length + 1,
      itemBuilder: (context, index) {
        if (index == 0) {
          return ShelfChoiceRow(
            key: const Key('shelf-name-any'),
            label: widget.anyLabel,
            checked: current == null,
            onTap: () => widget.onPicked(null),
          );
        }
        final name = _names[index - 1];
        return ShelfChoiceRow(
          key: Key('shelf-name-${name.key}'),
          label: name.name,
          count: name.books,
          checked: name == current,
          onTap: () => widget.onPicked(name),
        );
      },
    );
  }
}
