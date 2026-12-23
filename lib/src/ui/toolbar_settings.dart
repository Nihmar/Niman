import 'dart:async';

import 'package:flutter/material.dart';
import 'package:niman/src/editor/toolbar_item.dart';
import 'package:niman/src/editor/toolbar_layout.dart';
import 'package:niman/src/library/session.dart';
import 'package:niman/src/ui/diagram_builder/row_drag_handle.dart';
import 'package:niman/src/ui/settings_area.dart';
import 'package:niman/src/ui/settings_restore_row.dart';
import 'package:niman/src/ui/strings.dart';

/// The editor-toolbar settings (T-TB-05): the buttons as a reorderable
/// list, each with an eye that shows or hides it.
///
/// Every change is written immediately — there is no save button — and
/// the session is notified, so an open editor picks the new toolbar up
/// without being reopened.
final class ToolbarSettingsScreen extends StatefulWidget {
  /// Creates the screen over [controller]'s stored layout.
  const new({required this.controller, super.key});

  /// The session holding the setting.
  final LibrarySession controller;

  @override
  State<ToolbarSettingsScreen> createState() => _ToolbarSettingsScreenState();
}

final class _ToolbarSettingsScreenState extends State<ToolbarSettingsScreen> {
  ToolbarLayout _layout = ToolbarLayout.defaults;
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  Future<void> _load() async {
    final stored = await widget.controller.librarySettings.editorToolbar;
    if (!mounted) return;
    setState(() {
      _layout = ToolbarLayout.parse(stored);
      _loaded = true;
    });
  }

  Future<void> _save(ToolbarLayout layout) async {
    setState(() => _layout = layout);
    await widget.controller.librarySettings.setEditorToolbar(layout.encode());
    widget.controller.notify();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SettingsAreaShell(
      title: AppStrings.toolbarSettingsTitle,
      controller: widget.controller,
      library: true,
      body: !_loaded
          ? const Center(child: CircularProgressIndicator())
          : ReorderableListView.builder(
              // Each row has its own handle: the list's would lie over it.
              buildDefaultDragHandles: false,
              header: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SettingsRestoreRow(
                    key: const Key('toolbar-reset'),
                    title: AppStrings.toolbarResetOrder,
                    onTap: () => unawaited(_save(ToolbarLayout.defaults)),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
                    child: Text(
                      AppStrings.toolbarSettingsHint,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ],
              ),
              itemCount: _layout.order.length,
              onReorderItem: (oldIndex, newIndex) =>
                  unawaited(_save(_layout.reorderedItem(oldIndex, newIndex))),
              itemBuilder: (context, index) =>
                  _row(theme, _layout.order[index], index),
            ),
    );
  }

  Widget _row(ThemeData theme, ToolbarItem item, int index) {
    final visible = _layout.isVisible(item);
    // A hidden button stays in place, dimmed: the eye is a state, not a
    // removal, so putting it back does not mean finding its slot again.
    final color = visible
        ? theme.colorScheme.onSurface
        : theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.6);
    final row = ListTile(
      // The controls are as high as the row: they need no more around them.
      minVerticalPadding: 4,
      leading: Icon(item.icon, color: color),
      title: _NameAndControls(
        name: Text(item.label, style: TextStyle(color: color)),
        controls: [
          IconButton(
            key: Key('toolbar-visibility-${item.id}'),
            tooltip: visible
                ? AppStrings.toolbarHideButton
                : AppStrings.toolbarShowButton,
            icon: Icon(
              visible
                  ? Icons.visibility_outlined
                  : Icons.visibility_off_outlined,
              color: color,
            ),
            onPressed: () =>
                unawaited(_save(_layout.withVisible(item, visible: !visible))),
          ),
          RowDragHandle(index: index, width: 48),
        ],
      ),
    );
    final key = ValueKey(item.id);
    return switch (theme.platform) {
      // A long press anywhere on the row drags it too, as the platform's
      // lists do; a pointer has the handle.
      TargetPlatform.android || TargetPlatform.iOS || TargetPlatform.fuchsia =>
        ReorderableDelayedDragStartListener(key: key, index: index, child: row),
      _ => KeyedSubtree(key: key, child: row),
    };
  }
}

/// A row's [name] with its [controls] at the end of the line, or under it
/// where they would leave the name less than its longest word.
final class _NameAndControls extends StatelessWidget {
  const new({required this.name, required this.controls});

  final Text name;

  /// Each as wide as a touch target.
  final List<Widget> controls;

  @override
  Widget build(BuildContext context) {
    final painter = TextPainter(
      text: TextSpan(
        text: name.data,
        style: DefaultTextStyle.of(context).style.merge(name.style),
      ),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
    )..layout();
    final longestWord = painter.minIntrinsicWidth;
    painter.dispose();
    final controlsWidth = kMinInteractiveDimension * controls.length;
    final end = Row(mainAxisSize: MainAxisSize.min, children: controls);
    return LayoutBuilder(
      builder: (context, constraints) =>
          longestWord + controlsWidth <= constraints.maxWidth
          ? Row(
              children: [
                Expanded(child: name),
                end,
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                name,
                Align(alignment: AlignmentDirectional.centerEnd, child: end),
              ],
            ),
    );
  }
}
