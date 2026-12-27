import 'package:flutter/material.dart';
import 'package:niman/src/rename/rename_plan.dart';
import 'package:niman/src/ui/rename/rename_editing.dart';
import 'package:niman/src/ui/strings.dart';

/// The files of a rename: the name each has and the one it gets, with the
/// words that are new told from the others.
final class RenameRows extends StatelessWidget {
  /// The files of [editing]; [stacked] puts the new name under the old one.
  const new({required this.editing, required this.stacked, super.key});

  /// The rename.
  final RenameEditing editing;

  /// Whether the two names are one over the other: a phone's width.
  final bool stacked;

  /// The room of a row's checkbox, which the heading leaves too.
  static const double _box = 48;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final rows = editing.rows;
    // The folder is said where there is more than one.
    final folders = {for (final file in editing.files) file.parent}.length > 1;
    final head = theme.textTheme.labelMedium?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!stacked)
          Padding(
            padding: EdgeInsetsDirectional.fromSTEB(
              _box,
              8,
              editing.byExample ? 8 + _box : 8,
              4,
            ),
            child: Row(
              spacing: 16,
              children: [
                Expanded(child: Text(AppStrings.epubReviewBefore, style: head)),
                Expanded(child: Text(AppStrings.epubReviewAfter, style: head)),
              ],
            ),
          ),
        Expanded(
          child: ListView.separated(
            key: const Key('rename-rows'),
            itemCount: rows.length,
            separatorBuilder: (_, _) => const Divider(height: 1),
            itemBuilder: (context, index) =>
                _row(theme, index, rows[index], folders: folders),
          ),
        ),
      ],
    );
  }

  Widget _row(
    ThemeData theme,
    int index,
    RenameRow row, {
    required bool folders,
  }) {
    final choosing = editing.stage == RenameStage.choosing;
    final muted = theme.colorScheme.onSurfaceVariant;
    final old = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          row.file.name,
          style:
              (stacked ? theme.textTheme.bodySmall : null)?.copyWith(
                color: muted,
              ) ??
              TextStyle(color: muted),
        ),
        if (folders)
          Text(
            row.file.parent.isEmpty ? '/' : row.file.parent,
            style: theme.textTheme.labelSmall?.copyWith(color: muted),
          ),
      ],
    );
    final now = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (editing.byExample && editing.examples.containsKey(index))
          _ExampleField(
            key: Key('rename-example-$index'),
            name: editing.examples[index]!,
            enabled: choosing,
            onChanged: (name) => editing.showExample(index, name),
          )
        else
          _name(theme, row),
        if (row.twin)
          Text(
            editing.twins == RenameTwins.number
                ? AppStrings.renameRulesTwinNumbered
                : AppStrings.renameRulesTwinLeft,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.tertiary,
            ),
          ),
      ],
    );
    return Padding(
      key: Key('rename-row-$index'),
      padding: const EdgeInsetsDirectional.only(end: 8, top: 4, bottom: 4),
      child: Row(
        children: [
          SizedBox(
            width: _box,
            child: Checkbox(
              key: Key('rename-take-$index'),
              semanticLabel: row.file.name,
              value: editing.takes(index),
              onChanged: choosing
                  ? (take) => editing.take(index, take: take ?? false)
                  : null,
            ),
          ),
          if (stacked)
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [old, now],
              ),
            )
          else ...[
            Expanded(child: old),
            const SizedBox(width: 16),
            Expanded(child: now),
          ],
          if (editing.byExample) _exampleButton(index, choosing: choosing),
        ],
      ),
    );
  }

  /// Makes the file an example, or no longer one.
  Widget _exampleButton(int index, {required bool choosing}) {
    final shown = editing.examples.containsKey(index);
    return IconButton(
      key: Key('rename-example-toggle-$index'),
      tooltip: shown
          ? AppStrings.diagramBuilderRemove
          : AppStrings.renameRulesExampleAnother,
      icon: Icon(shown ? Icons.close : Icons.edit_outlined),
      onPressed: !choosing || !editing.takes(index)
          ? null
          : () =>
                shown ? editing.dropExample(index) : editing.addExample(index),
    );
  }

  Widget _name(ThemeData theme, RenameRow row) {
    final (:start, :end) = row.changed;
    final name = row.name;
    return Text.rich(
      TextSpan(
        children: [
          TextSpan(text: name.substring(0, start)),
          TextSpan(
            text: name.substring(start, end),
            style: TextStyle(
              color: theme.colorScheme.primary,
              fontWeight: FontWeight.w600,
            ),
          ),
          TextSpan(text: name.substring(end)),
        ],
      ),
      style: row.changes
          ? null
          : TextStyle(color: theme.colorScheme.onSurfaceVariant),
    );
  }
}

/// The name a file is to have, written by hand.
final class _ExampleField extends StatelessWidget {
  const new({
    required this.name,
    required this.enabled,
    required this.onChanged,
    super.key,
  });

  final String name;
  final bool enabled;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) => Semantics(
    label: AppStrings.epubReviewAfter,
    child: TextFormField(
      initialValue: name,
      enabled: enabled,
      autocorrect: false,
      decoration: const InputDecoration(
        isDense: true,
        border: OutlineInputBorder(),
      ),
      onChanged: onChanged,
    ),
  );
}
