import 'dart:async';

import 'package:flutter/material.dart';
import 'package:niman/src/rename/rename_recipe.dart';
import 'package:niman/src/ui/menu_choice_button.dart';
import 'package:niman/src/ui/name_dialog.dart';
import 'package:niman/src/ui/rename/rename_editing.dart';
import 'package:niman/src/ui/rename/rename_screen.dart';
import 'package:niman/src/ui/rename/rename_words.dart';
import 'package:niman/src/ui/strings.dart';

/// The recipe the rules start from, and the two things done with the rules as
/// they are: kept as a recipe, and taken from the recipes.
final class RenameRecipeBar extends StatefulWidget {
  /// The recipes of [editing]: the app's own, then [recipes].
  const new({
    required this.editing,
    required this.recipes,
    required this.editRecipes,
    super.key,
  });

  /// The rename.
  final RenameEditing editing;

  /// The recipes kept, as they were when the screen opened.
  final List<RenameRecipe> recipes;

  /// Changes them.
  final EditRecipes editRecipes;

  @override
  State<RenameRecipeBar> createState() => _RenameRecipeBarState();
}

final class _RenameRecipeBarState extends State<RenameRecipeBar> {
  late List<RenameRecipe> _recipes = widget.recipes;

  Future<void> _save() async {
    final chosen = widget.editing.recipe;
    final name = await showNameDialog(
      context,
      title: AppStrings.renameRulesRecipeSave,
      initial: chosen is RenameRecipe ? chosen.name : '',
    );
    if (name == null || name.trim().isEmpty || !mounted) return;
    final recipe = widget.editing.asRecipe(name.trim());
    await _change(
      (recipes) => [
        for (final other in recipes)
          if (other.name != recipe.name) other,
        recipe,
      ],
    );
  }

  Future<void> _delete(RenameRecipe recipe) async {
    widget.editing.forgetRecipe();
    await _change(
      (recipes) => [
        for (final other in recipes)
          if (other.name != recipe.name) other,
      ],
    );
  }

  Future<void> _change(
    List<RenameRecipe> Function(List<RenameRecipe> recipes) change,
  ) async {
    final recipes = await widget.editRecipes(change);
    if (mounted) setState(() => _recipes = recipes);
  }

  void _choose(Object? recipe) => switch (recipe) {
    final BuiltInRecipe recipe => widget.editing.useBuiltIn(recipe),
    final RenameRecipe recipe => widget.editing.useRecipe(recipe),
    _ => null,
  };

  @override
  Widget build(BuildContext context) {
    final chosen = widget.editing.recipe;
    return Row(
      spacing: 4,
      children: [
        Expanded(
          child: MenuChoiceButton<Object?>(
            key: const Key('rename-recipe'),
            value: chosen,
            decoration: InputDecoration(
              labelText: AppStrings.renameRulesRecipe,
            ),
            menuMaxHeight: 360,
            options: [
              if (chosen == null) (null, '—'),
              for (final recipe in BuiltInRecipe.values)
                (recipe, builtInRecipeName(recipe)),
              for (final recipe in _recipes)
                if (recipe.isKnown) (recipe, recipe.name),
            ],
            itemKey: (it) => Key(
              'rename-recipe-${switch (it) {
                final BuiltInRecipe it => it.name,
                final RenameRecipe it => 'own-${it.name}',
                _ => 'none',
              }}',
            ),
            onChanged: _choose,
          ),
        ),
        IconButton(
          key: const Key('rename-recipe-save'),
          tooltip: AppStrings.renameRulesRecipeSave,
          icon: const Icon(Icons.bookmark_add_outlined),
          onPressed: widget.editing.rules.isEmpty
              ? null
              : () => unawaited(_save()),
        ),
        IconButton(
          key: const Key('rename-recipe-delete'),
          tooltip: AppStrings.renameRulesRecipeDelete,
          icon: const Icon(Icons.delete_outline),
          onPressed: chosen is RenameRecipe
              ? () => unawaited(_delete(chosen))
              : null,
        ),
      ],
    );
  }
}
