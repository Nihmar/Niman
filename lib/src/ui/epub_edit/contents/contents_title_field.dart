import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:niman/src/ui/epub_edit/contents/contents_draft.dart';
import 'package:niman/src/ui/strings.dart';

/// The title of an entry being typed, where it stands: Enter ends it, and so
/// does going elsewhere; Esc takes it back.
final class ContentsTitleField extends StatefulWidget {
  /// Changes [title], which [draft] says is being typed.
  const new({required this.draft, required this.title, super.key});

  /// The list.
  final ContentsDraft draft;

  /// The title as it is.
  final String title;

  @override
  State<ContentsTitleField> createState() => _ContentsTitleFieldState();
}

final class _ContentsTitleFieldState extends State<ContentsTitleField> {
  late final TextEditingController _text = TextEditingController.fromValue(
    TextEditingValue(
      text: widget.title,
      selection: TextSelection(
        baseOffset: 0,
        extentOffset: widget.title.length,
      ),
    ),
  );
  final FocusNode _focus = FocusNode(debugLabel: 'contents title');

  @override
  void initState() {
    super.initState();
    _focus
      ..addListener(_left)
      ..requestFocus();
  }

  bool _had = false;

  void _left() {
    if (_focus.hasFocus) {
      _had = true;
    } else if (_had && mounted) {
      widget.draft.endRename();
    }
  }

  @override
  void dispose() {
    _focus
      ..removeListener(_left)
      ..dispose();
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => CallbackShortcuts(
    bindings: {
      const SingleActivator(LogicalKeyboardKey.escape):
          widget.draft.cancelRename,
    },
    child: TextField(
      controller: _text,
      focusNode: _focus,
      style: Theme.of(context).textTheme.bodyMedium,
      decoration: InputDecoration(
        isDense: true,
        border: const OutlineInputBorder(),
        contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
        hintText: AppStrings.outlineNoTitle,
      ),
      textInputAction: TextInputAction.done,
      onChanged: widget.draft.typed,
      onSubmitted: (_) => widget.draft.endRename(),
    ),
  );
}
