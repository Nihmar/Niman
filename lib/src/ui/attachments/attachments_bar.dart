import 'package:flutter/material.dart';
import 'package:niman/src/attachments/attachment_order.dart';
import 'package:niman/src/core/settings/library_settings.dart';
import 'package:niman/src/ui/menu_choice_item.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:niman/src/ui/tree_view_toggle.dart';

/// The order of the attachment manager, in a menu (#1580).
final class AttachmentsSortButton extends StatelessWidget {
  /// The menu over [order]; [named] says the order beside the icon.
  const new({
    required this.order,
    required this.onOrder,
    this.named = false,
    super.key,
  });

  /// The order in force.
  final AttachmentOrder order;

  /// Applies the order chosen; null while the list has its own.
  final ValueChanged<AttachmentOrder>? onOrder;

  /// Whether the order is written on the button: where there is room.
  final bool named;

  static String _label(AttachmentOrder order) => switch (order) {
    AttachmentOrder.size => AppStrings.sortSize,
    AttachmentOrder.modified => AppStrings.sortLastModified,
    AttachmentOrder.name => AppStrings.homeSearchName,
  };

  @override
  Widget build(BuildContext context) => PopupMenuButton<AttachmentOrder>(
    key: const Key('attachments-sort'),
    tooltip: AppStrings.todoSortTooltip,
    enabled: onOrder != null,
    onSelected: onOrder,
    icon: named ? null : const Icon(Icons.sort),
    itemBuilder: (context) => [
      for (final choice in AttachmentOrder.values)
        menuChoiceItem(
          context,
          key: Key('attachments-sort-${choice.name}'),
          value: choice,
          checked: choice == order,
          label: _label(choice),
        ),
    ],
    child: named
        ? Opacity(
            // Material's own for what is off.
            opacity: onOrder == null ? 0.38 : 1,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.sort, size: 18),
                  const SizedBox(width: 6),
                  Text(_label(order)),
                  const Icon(Icons.arrow_drop_down, size: 18),
                ],
              ),
            ),
          )
        : null,
  );
}

/// The list and the grid, as one button: the view it goes to. For the
/// app bar of a phone, which has no room for the pair.
final class AttachmentsViewButton extends StatelessWidget {
  /// The button that leaves [view].
  const new({required this.view, required this.onView, super.key});

  /// The view in force.
  final TreeView view;

  /// Applies the other one; null while the list has its own.
  final ValueChanged<TreeView>? onView;

  @override
  Widget build(BuildContext context) {
    final list = view == TreeView.list;
    return IconButton(
      key: const Key('attachments-view'),
      tooltip: list ? AppStrings.viewGrid : AppStrings.viewList,
      icon: Icon(list ? Icons.grid_view_outlined : Icons.view_list_outlined),
      onPressed: switch (onView) {
        final onView? => () => onView(list ? TreeView.grid : TreeView.list),
        null => null,
      },
    );
  }
}

/// The box a file's name is typed in.
final class AttachmentsNameField extends StatelessWidget {
  /// The box over [text]; [onClose] is what its button does beside clearing
  /// it, where the box comes and goes.
  const new({
    required this.text,
    required this.onChanged,
    this.onClose,
    super.key,
  });

  /// What is typed.
  final TextEditingController text;

  /// Told of every change.
  final ValueChanged<String> onChanged;

  /// Takes the box away.
  final VoidCallback? onClose;

  void _clear() {
    text.clear();
    onChanged('');
    onClose?.call();
  }

  @override
  Widget build(BuildContext context) => ValueListenableBuilder(
    valueListenable: text,
    builder: (context, value, _) => TextField(
      key: const Key('attachments-name'),
      controller: text,
      autofocus: onClose != null,
      textInputAction: TextInputAction.search,
      onChanged: onChanged,
      decoration: InputDecoration(
        isDense: true,
        prefixIcon: const Icon(Icons.search),
        hintText: AppStrings.trashFilterHint,
        suffixIcon: value.text.isEmpty && onClose == null
            ? null
            : IconButton(
                key: const Key('attachments-name-clear'),
                tooltip: AppStrings.actionClear,
                icon: const Icon(Icons.close),
                onPressed: _clear,
              ),
      ),
    ),
  );
}

/// The head of the manager in its window: the name to look for, the order, and
/// the list and the grid.
final class AttachmentsBar extends StatelessWidget {
  /// The bar.
  const new({
    required this.name,
    required this.order,
    required this.onOrder,
    required this.view,
    required this.onView,
    super.key,
  });

  /// The box of the name.
  final Widget name;

  /// The order in force.
  final AttachmentOrder order;

  /// Applies the order chosen; null while the list has its own.
  final ValueChanged<AttachmentOrder>? onOrder;

  /// The view in force.
  final TreeView view;

  /// Applies the view chosen; null while the list has its own.
  final ValueChanged<TreeView>? onView;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 10, 16, 6),
    child: Row(
      children: [
        Expanded(
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 360),
              child: name,
            ),
          ),
        ),
        const SizedBox(width: 12),
        AttachmentsSortButton(order: order, onOrder: onOrder, named: true),
        const SizedBox(width: 4),
        TreeViewToggle(view: view, onView: onView),
      ],
    ),
  );
}
