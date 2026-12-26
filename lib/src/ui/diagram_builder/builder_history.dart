import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:niman/src/ui/app_shortcuts.dart';
import 'package:niman/src/ui/strings.dart';

/// What can go back a step, and on again.
abstract interface class EditHistory implements Listenable {
  /// Whether there is an edit to undo.
  bool get canUndo;

  /// Whether there is an undone edit to put back.
  bool get canRedo;

  /// Puts back what was before the last step.
  void undo();

  /// Puts back the last step undone.
  void redo();
}

/// Undo and redo over the builder (#1583): the keys of a text field, taken
/// for the whole draft wherever the focus is.
///
/// A field's own undo knows only what was typed in it, and would leave the
/// draft's history behind; so its intents are answered here, and the keys
/// are caught before they become intents.
final class BuilderHistoryKeys extends StatelessWidget {
  /// The keys over [child], for [controller]'s history.
  const new({required this.controller, required this.child, super.key});

  /// What is being built.
  final EditHistory controller;

  /// The builder.
  final Widget child;

  @override
  Widget build(BuildContext context) => Actions(
    actions: {
      UndoTextIntent: CallbackAction<UndoTextIntent>(
        onInvoke: (_) => controller.undo(),
      ),
      RedoTextIntent: CallbackAction<RedoTextIntent>(
        onInvoke: (_) => controller.redo(),
      ),
    },
    child: CallbackShortcuts(
      bindings: {
        _keys(shift: false): controller.undo,
        _keys(shift: true): controller.redo,
        if (!platformModifierIsMeta)
          const SingleActivator(LogicalKeyboardKey.keyY, control: true):
              controller.redo,
      },
      child: child,
    ),
  );
}

/// The undo and redo buttons of the builder's top.
final class BuilderHistoryButtons extends StatelessWidget {
  /// The buttons of [controller]'s history.
  const new({required this.controller, super.key});

  /// What is being built.
  final EditHistory controller;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: controller,
    builder: (context, _) => Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          key: const Key('builder-undo'),
          tooltip: tooltipWithKeys(
            AppStrings.shortcutUndo,
            _keys(shift: false),
          ),
          icon: const Icon(Icons.undo),
          onPressed: controller.canUndo ? controller.undo : null,
        ),
        IconButton(
          key: const Key('builder-redo'),
          tooltip: tooltipWithKeys(AppStrings.shortcutRedo, _keys(shift: true)),
          icon: const Icon(Icons.redo),
          onPressed: controller.canRedo ? controller.redo : null,
        ),
      ],
    ),
  );
}

/// The keys that undo, or with [shift] redo, as this host presses them.
SingleActivator _keys({required bool shift}) => SingleActivator(
  LogicalKeyboardKey.keyZ,
  control: !platformModifierIsMeta,
  meta: platformModifierIsMeta,
  shift: shift,
);
