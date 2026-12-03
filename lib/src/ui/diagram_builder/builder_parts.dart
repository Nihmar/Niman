import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:niman/src/ui/strings.dart';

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
    if (widget.value != _controller.text) {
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
    textInputAction: TextInputAction.next,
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

/// The handle a row is dragged by: 48 dp, named for a screen reader.
final class RowDragHandle extends StatelessWidget {
  /// The handle of the row at [index] of a reorderable list.
  const new({required this.index, super.key});

  /// The row's index.
  final int index;

  @override
  Widget build(BuildContext context) => ReorderableDragStartListener(
    index: index,
    child: Semantics(
      label: AppStrings.diagramBuilderDragHandle,
      child: Tooltip(
        message: AppStrings.diagramBuilderDragHandle,
        child: SizedBox(
          width: 40,
          height: 48,
          child: Icon(
            Icons.drag_indicator,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
      ),
    ),
  );
}

/// What a row's more menu offers.
enum RowAction {
  /// Open the row's editor.
  edit,

  /// Add a copy.
  duplicate,

  /// Take the row out.
  delete,
}

/// The more menu of a row: [actions], reported to [onAction].
final class RowMenu extends StatelessWidget {
  /// A menu of [actions].
  const new({required this.actions, required this.onAction, super.key});

  /// What it offers, in order.
  final List<RowAction> actions;

  /// Called with the action chosen.
  final ValueChanged<RowAction> onAction;

  static String _label(RowAction action) => switch (action) {
    RowAction.edit => AppStrings.diagramBuilderEdit,
    RowAction.duplicate => AppStrings.actionDuplicate,
    RowAction.delete => AppStrings.actionDelete,
  };

  static IconData _icon(RowAction action) => switch (action) {
    RowAction.edit => Icons.edit_outlined,
    RowAction.duplicate => Icons.content_copy_outlined,
    RowAction.delete => Icons.delete_outline,
  };

  @override
  Widget build(BuildContext context) => PopupMenuButton<RowAction>(
    tooltip: AppStrings.diagramBuilderMore,
    icon: const Icon(Icons.more_vert),
    onSelected: onAction,
    itemBuilder: (context) => [
      for (final action in actions)
        PopupMenuItem<RowAction>(
          value: action,
          child: Row(
            children: [
              Icon(_icon(action), size: 20),
              const SizedBox(width: 12),
              Flexible(child: Text(_label(action))),
            ],
          ),
        ),
    ],
  );
}

/// The card a row sits in: outlined, and in the primary colour when it is
/// the selected one.
final class RowFrame extends StatelessWidget {
  /// A card round [child].
  const new({
    required this.child,
    this.selected = false,
    this.onTap,
    super.key,
  });

  /// The row's content.
  final Widget child;

  /// Whether the row is the selected one.
  final bool selected;

  /// Called on a tap on the card.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 3),
      child: Material(
        color: selected
            ? scheme.primaryContainer.withValues(alpha: 0.35)
            : scheme.surfaceContainerLow,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(
            color: selected ? scheme.primary : scheme.outlineVariant,
            width: selected ? 2 : 1,
          ),
        ),
        child: InkWell(
          customBorder: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
            child: child,
          ),
        ),
      ),
    );
  }
}

/// The buttons that add to the list above them, wrapping when the text is
/// large.
final class BuilderActionBar extends StatelessWidget {
  /// A bar of [children], usually [AddButton]s.
  const new({required this.children, super.key});

  /// The buttons.
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Material(
    color: Theme.of(context).colorScheme.surface,
    elevation: 1,
    child: SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
        child: Wrap(spacing: 8, runSpacing: 8, children: children),
      ),
    ),
  );
}

/// One of the add buttons: an outline plus and a short noun.
final class AddButton extends StatelessWidget {
  /// A button that says [label] and calls [onPressed], or is off without.
  const new({
    required this.label,
    required this.onPressed,
    this.icon = Icons.add,
    super.key,
  });

  /// The noun it adds.
  final String label;

  /// What it does; null turns it off.
  final VoidCallback? onPressed;

  /// Its icon.
  final IconData icon;

  @override
  Widget build(BuildContext context) => FilledButton.tonalIcon(
    onPressed: onPressed,
    icon: Icon(icon),
    label: Text(label),
    style: FilledButton.styleFrom(minimumSize: const Size(0, 48)),
  );
}

/// A section's heading.
final class BuilderHeading extends StatelessWidget {
  /// A heading that says [text], with [trailing] at its end.
  const new({required this.text, this.trailing, super.key});

  /// The heading.
  final String text;

  /// What stands at its end, or null.
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
    child: Row(
      children: [
        Expanded(
          child: Semantics(
            header: true,
            child: Text(text, style: Theme.of(context).textTheme.titleSmall),
          ),
        ),
        ?trailing,
      ],
    ),
  );
}

/// What a form says when it has nothing to list.
final class BuilderEmpty extends StatelessWidget {
  /// A calm line saying [text].
  const new({required this.text, super.key});

  /// The line.
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(24),
    child: Text(
      text,
      textAlign: TextAlign.center,
      style: Theme.of(context).textTheme.bodyMedium
          ?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
    ),
  );
}

/// Asks [title] and [body], answering whether [confirm] was chosen.
Future<bool> confirmBuilderDialog(
  BuildContext context, {
  required String title,
  required String body,
  required String confirm,
}) async {
  final answer = await showDialog<bool>(
    context: context,
    builder: (dialog) => AlertDialog(
      title: Text(title),
      content: Text(body),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialog, false),
          child: Text(AppStrings.actionCancel),
        ),
        TextButton(
          key: const Key('builder-confirm'),
          onPressed: () => Navigator.pop(dialog, true),
          child: Text(confirm),
        ),
      ],
    ),
  );
  return answer ?? false;
}
