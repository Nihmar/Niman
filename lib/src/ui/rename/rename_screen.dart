/// Renames many files by rules, or by an example: what each becomes is shown
/// as the rules are made, and nothing is renamed until it is asked.
library;

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:niman/src/db/rename_dao.dart';
import 'package:niman/src/rename/rename_plan.dart';
import 'package:niman/src/rename/rename_recipe.dart';
import 'package:niman/src/ui/device_shape.dart';
import 'package:niman/src/ui/menu_choice_button.dart';
import 'package:niman/src/ui/rename/rename_editing.dart';
import 'package:niman/src/ui/rename/rename_example_panel.dart';
import 'package:niman/src/ui/rename/rename_recipe_bar.dart';
import 'package:niman/src/ui/rename/rename_rows.dart';
import 'package:niman/src/ui/rename/rename_rule_list.dart';
import 'package:niman/src/ui/strings.dart';

/// Changes the recipes kept, and answers them.
typedef EditRecipes = Future<List<RenameRecipe>> Function(
  List<RenameRecipe> Function(List<RenameRecipe> recipes) change,
);

/// Asks how [files] are to be renamed and renames them through [work]: a page
/// on a phone, a dialog anywhere else. True when some have a new name.
Future<bool> showRenameScreen(
  BuildContext context, {
  required RenameFiles files,
  required RenameWork work,
  required bool linksFollow,
  required List<RenameRecipe> recipes,
  required EditRecipes editRecipes,
}) async {
  final editing = RenameEditing(files, work, linksFollow: linksFollow);
  RenameScreen screen({required bool dialog}) => RenameScreen(
    editing: editing,
    recipes: recipes,
    editRecipes: editRecipes,
    dialog: dialog,
  );
  if (isPhone(context)) {
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        fullscreenDialog: true,
        builder: (_) => screen(dialog: false),
      ),
    );
  } else {
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => Dialog(
        insetPadding: const EdgeInsets.all(24),
        clipBehavior: Clip.antiAlias,
        child: screen(dialog: true),
      ),
    );
  }
  return editing.canUndo;
}

/// The page, or what is in the dialog.
final class RenameScreen extends StatefulWidget {
  /// Shows [editing], which it disposes of.
  const new({
    required this.editing,
    required this.recipes,
    required this.editRecipes,
    required this.dialog,
    super.key,
  });

  /// The rename.
  final RenameEditing editing;

  /// The recipes kept in the library.
  final List<RenameRecipe> recipes;

  /// Changes them.
  final EditRecipes editRecipes;

  /// Whether it is in a dialog.
  final bool dialog;

  @override
  State<RenameScreen> createState() => _RenameScreenState();
}

final class _RenameScreenState extends State<RenameScreen> {
  RenameEditing get _editing => widget.editing;

  /// The width from which the rules are beside the names.
  static const double _beside = 720;

  @override
  void dispose() {
    _editing.dispose();
    super.dispose();
  }

  bool get _running => _editing.stage == RenameStage.running;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: _editing,
    // Not left while files are renamed: what is done could not be undone.
    builder: (context, _) => PopScope<Object?>(
      canPop: !_running,
      child: widget.dialog ? _inDialog(context) : _onPage(context),
    ),
  );

  Widget get _close => IconButton(
    key: const Key('rename-close'),
    tooltip: AppStrings.windowCloseTooltip,
    icon: const Icon(Icons.close),
    onPressed: _running ? null : () => Navigator.of(context).maybePop(),
  );

  String get _count => AppStrings.treeMarkedCount(_editing.files.length);

  Widget _onPage(BuildContext context) => Scaffold(
    appBar: AppBar(
      leading: _close,
      titleSpacing: 0,
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(AppStrings.renameRulesTitle),
          ),
          Text(_count, style: Theme.of(context).textTheme.bodySmall),
        ],
      ),
    ),
    body: SafeArea(child: _body(context)),
  );

  Widget _inDialog(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final theme = Theme.of(context);
    return SizedBox(
      key: const Key('rename-dialog'),
      width: math.min(1240, size.width - 48),
      height: math.min(860, size.height - 48),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 8, 16, 4),
            child: Row(
              children: [
                _close,
                const SizedBox(width: 4),
                Expanded(
                  child: Semantics(
                    header: true,
                    child: Text(
                      AppStrings.renameRulesTitle,
                      style: theme.textTheme.titleLarge,
                    ),
                  ),
                ),
                Text(_count, style: theme.textTheme.bodyMedium),
              ],
            ),
          ),
          const Divider(height: 1),
          Expanded(child: _body(context)),
        ],
      ),
    );
  }

  Widget _body(BuildContext context) => LayoutBuilder(
    builder: (context, room) {
      final beside = room.maxWidth >= _beside;
      final rows = RenameRows(editing: _editing, stacked: !beside);
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (beside)
            Expanded(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(flex: 2, child: _rules(folded: false)),
                  const VerticalDivider(width: 1),
                  Expanded(flex: 3, child: rows),
                ],
              ),
            )
          else ...[
            Expanded(flex: 9, child: rows),
            const Divider(height: 1),
            Expanded(flex: 11, child: _rules(folded: true)),
          ],
          const Divider(height: 1),
          _footer(context),
        ],
      );
    },
  );

  Widget _rules({required bool folded}) => _held(
    held: _editing.stage != RenameStage.choosing,
    child: Opacity(
      opacity: _editing.stage == RenameStage.choosing ? 1 : 0.5,
      child: SingleChildScrollView(
        key: const Key('rename-rules'),
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 12,
          children: [
            SegmentedButton<bool>(
              key: const Key('rename-by'),
              showSelectedIcon: false,
              segments: [
                ButtonSegment(
                  value: false,
                  label: Text(AppStrings.renameRulesRules),
                ),
                ButtonSegment(
                  value: true,
                  label: Text(AppStrings.renameRulesExample),
                ),
              ],
              selected: {_editing.byExample},
              onSelectionChanged: (by) => _editing.byExample = by.single,
            ),
            if (_editing.byExample)
              RenameExamplePanel(editing: _editing)
            else ...[
              Text(
                AppStrings.renameRulesHint,
                style: Theme.of(context).textTheme.bodySmall,
              ),
              RenameRecipeBar(
                editing: _editing,
                recipes: widget.recipes,
                editRecipes: widget.editRecipes,
              ),
              RenameRuleList(editing: _editing, folded: folded),
              if (_editing.tooSlow)
                Text(
                  AppStrings.renameRulesTooSlow,
                  key: const Key('rename-too-slow'),
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
            ],
            MenuChoiceButton<RenameTwins>(
              key: const Key('rename-twins'),
              value: _editing.twins,
              decoration: InputDecoration(
                labelText: AppStrings.renameRulesTwins,
              ),
              options: [
                (RenameTwins.number, AppStrings.renameRulesTwinsNumber),
                (RenameTwins.leave, AppStrings.renameRulesTwinsLeave),
              ],
              itemKey: (it) => Key('rename-twins-${it.name}'),
              onChanged: (twins) => _editing.twins = twins,
            ),
          ],
        ),
      ),
    ),
  );

  /// Not to be changed, by pointer or by keyboard, while [held].
  Widget _held({required bool held, required Widget child}) => ExcludeFocus(
    excluding: held,
    child: AbsorbPointer(absorbing: held, child: child),
  );

  /// How it stands, in a line.
  String get _said {
    final (:renamed, :failed) = _editing.result;
    return switch (_editing.stage) {
      RenameStage.running =>
        '${_editing.progress.done} / ${_editing.progress.total}',
      RenameStage.done => [
        AppStrings.renameRulesDone(renamed),
        if (failed > 0) '${AppStrings.shellActionFailed}: $failed',
      ].join('\n'),
      RenameStage.choosing when _editing.undone => AppStrings.renameRulesUndone,
      RenameStage.choosing when _editing.changing == 0 =>
        AppStrings.renameRulesNothing,
      RenameStage.choosing => AppStrings.renameRulesLinksFollow(_editing.links),
    };
  }

  Widget _footer(BuildContext context) {
    final total = _editing.progress.total;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 12, 10),
      child: Row(
        spacing: 12,
        children: [
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 6,
              children: [
                Semantics(
                  liveRegion: !_running,
                  child: Text(_said, key: const Key('rename-said')),
                ),
                if (_running)
                  LinearProgressIndicator(
                    value: total == 0 ? null : _editing.progress.done / total,
                  ),
              ],
            ),
          ),
          ...switch (_editing.stage) {
            RenameStage.running => [
              TextButton(
                key: const Key('rename-stop'),
                onPressed: _editing.stopping ? null : _editing.stop,
                child: Text(AppStrings.convertStop),
              ),
            ],
            RenameStage.done => [
              TextButton(
                key: const Key('rename-undo'),
                onPressed: _editing.canUndo
                    ? () => unawaited(_editing.undo())
                    : null,
                child: Text(AppStrings.renameRulesUndoAll),
              ),
              FilledButton(
                key: const Key('rename-done'),
                onPressed: () => Navigator.of(context).maybePop(),
                child: Text(AppStrings.windowCloseTooltip),
              ),
            ],
            RenameStage.choosing => [
              FilledButton(
                key: const Key('rename-apply'),
                onPressed: _editing.canApply
                    ? () => unawaited(_editing.apply())
                    : null,
                child: Text(
                  '${AppStrings.actionRename} · ${_editing.changing}',
                ),
              ),
            ],
          },
        ],
      ),
    );
  }
}
