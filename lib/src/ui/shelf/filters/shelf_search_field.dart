import 'dart:async';

import 'package:flutter/material.dart';
import 'package:niman/src/ui/strings.dart';

/// The box the Shelf's books are searched in (#1523): what is typed reaches
/// [onChanged] after a short pause, at once on submit.
final class ShelfSearchField extends StatefulWidget {
  /// A box showing [text]; with [onClose] it ends in a close button that
  /// empties it, otherwise in a clear button while it has text.
  const new({
    required this.text,
    required this.onChanged,
    this.onClose,
    this.autofocus = false,
    super.key,
  });

  /// How long the typing pauses before it is reported.
  static const Duration pause = Duration(milliseconds: 200);

  /// The text the filters hold: an edit from outside shows here.
  final String text;

  /// Takes the text typed.
  final ValueChanged<String> onChanged;

  /// Closes the search; the box is a row of its own, not a field in a row.
  final VoidCallback? onClose;

  /// Whether the box takes the keyboard when it appears.
  final bool autofocus;

  @override
  State<ShelfSearchField> createState() => _ShelfSearchFieldState();
}

final class _ShelfSearchFieldState extends State<ShelfSearchField> {
  late final TextEditingController _controller = TextEditingController(
    text: widget.text,
  );
  Timer? _timer;
  late String _sent = widget.text;

  @override
  void didUpdateWidget(ShelfSearchField oldWidget) {
    super.didUpdateWidget(oldWidget);
    // What came back from what was typed is not an edit from outside: the
    // caret stays where the user has it.
    if (widget.text == _sent) return;
    if (widget.text == _controller.text) {
      _sent = widget.text;
      return;
    }
    _timer?.cancel();
    _sent = widget.text;
    _controller.value = TextEditingValue(
      text: widget.text,
      selection: TextSelection.collapsed(offset: widget.text.length),
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _send() {
    _timer?.cancel();
    if (_controller.text == _sent) return;
    _sent = _controller.text;
    widget.onChanged(_sent);
  }

  void _clear() {
    _controller.clear();
    _send();
  }

  @override
  Widget build(BuildContext context) => TextField(
    key: const Key('shelf-search'),
    controller: _controller,
    autofocus: widget.autofocus,
    textInputAction: TextInputAction.search,
    onChanged: (_) {
      _timer?.cancel();
      _timer = Timer(ShelfSearchField.pause, _send);
    },
    onSubmitted: (_) => _send(),
    decoration: InputDecoration(
      isDense: true,
      hintText: AppStrings.shelfSearchHint,
      prefixIcon: const Icon(Icons.search),
      suffixIcon: widget.onClose != null
          ? IconButton(
              key: const Key('shelf-search-close'),
              tooltip: AppStrings.actionClear,
              icon: const Icon(Icons.close),
              onPressed: () {
                _clear();
                widget.onClose!();
              },
            )
          : ListenableBuilder(
              listenable: _controller,
              builder: (context, _) => _controller.text.isEmpty
                  ? const SizedBox.shrink()
                  : IconButton(
                      key: const Key('shelf-search-clear'),
                      tooltip: AppStrings.actionClear,
                      icon: const Icon(Icons.close),
                      onPressed: _clear,
                    ),
            ),
      border: const OutlineInputBorder(),
    ),
  );
}
