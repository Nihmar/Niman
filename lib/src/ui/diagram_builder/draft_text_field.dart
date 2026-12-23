import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// A text field over a value that can change under it (#1415): a row
/// dragged to another place, or deleted above, shows another value in the
/// same field, and what the person is typing is never overwritten, since it
/// is the value already.
final class DraftTextField extends StatefulWidget {
  /// A field for [label] showing [value], reporting each edit to
  /// [onChanged].
  const new({
    required this.value,
    required this.onChanged,
    required this.label,
    this.onFocus,
    this.autofocus = false,
    this.keyboardType,
    this.errorText,
    this.hint,
    this.inputFormatters,
    this.fieldKey,
    this.onSubmitted,
    this.onTapOutside,
    this.says,
    super.key,
  });

  /// What the field shows.
  final String value;

  /// Called with the text after each edit.
  final ValueChanged<String> onChanged;

  /// The field's name.
  final String label;

  /// Called when the field takes the focus.
  final VoidCallback? onFocus;

  /// Whether it takes the focus when it first shows.
  final bool autofocus;

  /// The keyboard to ask for.
  final TextInputType? keyboardType;

  /// What is wrong with the text, or null.
  final String? errorText;

  /// What the field shows, faint, while it is empty, or null.
  final String? hint;

  /// Limits on what can be typed.
  final List<TextInputFormatter>? inputFormatters;

  /// The key of the text field itself, for a test.
  final Key? fieldKey;

  /// Called on Enter; without it Enter goes to the next field.
  final VoidCallback? onSubmitted;

  /// Called on a tap anywhere else.
  final VoidCallback? onTapOutside;

  /// Whether a text typed says the value already, though it is not the same
  /// text (`05` for 5), and is left as it is; by default only the same one.
  final bool Function(String text)? says;

  @override
  State<DraftTextField> createState() => _DraftTextFieldState();
}

final class _DraftTextFieldState extends State<DraftTextField> {
  late final TextEditingController _controller = TextEditingController(
    text: widget.value,
  );
  late final FocusNode _focus = FocusNode()..addListener(_onFocus);

  void _onFocus() {
    if (_focus.hasFocus) widget.onFocus?.call();
  }

  @override
  void initState() {
    super.initState();
    // Asked for, not left to `autofocus`: that one yields to whatever
    // already holds the focus, and the row added before did.
    if (widget.autofocus) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _focus.requestFocus();
      });
    }
  }

  @override
  void didUpdateWidget(DraftTextField oldWidget) {
    super.didUpdateWidget(oldWidget);
    final typed = _controller.text;
    if (typed != widget.value && !(widget.says?.call(typed) ?? false)) {
      _controller.value = TextEditingValue(
        text: widget.value,
        selection: TextSelection.collapsed(offset: widget.value.length),
      );
    }
  }

  @override
  void dispose() {
    _focus.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => TextField(
    key: widget.fieldKey,
    controller: _controller,
    focusNode: _focus,
    keyboardType: widget.keyboardType,
    inputFormatters: widget.inputFormatters,
    textInputAction: widget.onSubmitted == null
        ? TextInputAction.next
        : TextInputAction.done,
    onSubmitted: widget.onSubmitted == null
        ? null
        : (_) => widget.onSubmitted!(),
    onTapOutside: widget.onTapOutside == null
        ? null
        : (_) => widget.onTapOutside!(),
    onChanged: widget.onChanged,
    decoration: InputDecoration(
      labelText: widget.label,
      errorText: widget.errorText,
      hintText: widget.hint,
      isDense: true,
      border: const OutlineInputBorder(),
    ),
  );
}
