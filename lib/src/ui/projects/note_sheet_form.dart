/// The sheet of a project's note (#1591): the fields its type declares, by
/// their labels, then the properties the type says nothing of, then the scenes
/// it is in.
///
/// It is drawn from the note's own head and writes through [SheetActions], so
/// the same form serves the note open in its editor and its card on a
/// whiteboard.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:niman/src/frontmatter/edit.dart';
import 'package:niman/src/frontmatter/parser.dart';
import 'package:niman/src/frontmatter/typed_fields.dart';
import 'package:niman/src/frontmatter/typed_note.dart';
import 'package:niman/src/projects/project_field.dart';
import 'package:niman/src/projects/sheet_values.dart';
import 'package:niman/src/ui/frontmatter_field_dialog.dart';
import 'package:niman/src/ui/projects/sheet_actions.dart';
import 'package:niman/src/ui/projects/sheet_field_row.dart';
import 'package:niman/src/ui/projects/sheet_row.dart';
import 'package:niman/src/ui/strings.dart';

/// The rows of a sheet, one under the other.
final class NoteSheetForm extends StatelessWidget {
  /// The sheet of the note whose head is [head], with the [fields] of its kind.
  const new({
    required this.head,
    required this.fields,
    required this.actions,
    this.scenes = const [],
    this.bookOf,
    this.onOpenScene,
    this.pictureHeight = 200,
    super.key,
  });

  /// The note's frontmatter, its fences included.
  final String head;

  /// The fields its kind has, in their order.
  final List<ProjectField> fields;

  /// What an edit does.
  final SheetActions actions;

  /// The scenes the note is in.
  final List<TypedNote> scenes;

  /// The book the scene at a path is in, where it is said: a note of a series
  /// is in the scenes of all its books (#1602).
  final String? Function(String path)? bookOf;

  /// Opens one of [scenes].
  final ValueChanged<String>? onOpenScene;

  /// How tall a picture may be.
  final double pictureHeight;

  @override
  Widget build(BuildContext context) {
    final values = readSheetValues(head) ?? const <String, SheetValue>{};
    final declared = {for (final field in fields) field.key.toLowerCase()};
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final field in fields)
          SheetFieldRow(
            field: field,
            value: values[field.key.toLowerCase()],
            actions: actions,
            pictureHeight: pictureHeight,
          ),
        const SizedBox(height: 14),
        _title(context, AppStrings.frontmatterTitle),
        for (final MapEntry(:key, :value) in values.entries)
          // The kind heads the sheet: it is not one of its lines.
          if (!declared.contains(key) && key != 'type') _other(context, value),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: TextButton.icon(
            key: const Key('sheet-add'),
            icon: const Icon(Icons.add, size: 18),
            label: Text(AppStrings.frontmatterAddField),
            onPressed: () => unawaited(_add(context, values)),
          ),
        ),
        if (scenes.isNotEmpty) ..._scenes(context),
      ],
    );
  }

  Widget _title(BuildContext context, String text) {
    final theme = Theme.of(context);
    return Text(
      text,
      style: theme.textTheme.labelMedium?.copyWith(
        color: theme.colorScheme.onSurfaceVariant,
      ),
    );
  }

  /// A property the type does not declare: called by its key, and edited as the
  /// panel of any other note edits one.
  Widget _other(BuildContext context, SheetValue value) {
    final text = value.plain ? value.texts.join(', ') : value.written;
    final theme = Theme.of(context);
    final shown = Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Text(
        text.isEmpty ? sheetNothing : text,
        style: theme.textTheme.bodyMedium,
      ),
    );
    return SheetRow(
      key: Key('sheet-other-${value.key}'),
      label: value.key,
      actions: [
        SheetRowButton(
          key: Key('sheet-remove-${value.key}'),
          icon: Icons.close,
          tooltip: AppStrings.frontmatterRemoveField,
          onPressed: () => actions.onRemove(value.key),
        ),
      ],
      child: value.plain
          ? InkWell(onTap: () => unawaited(_edit(context, value)), child: shown)
          : shown,
    );
  }

  Future<void> _edit(BuildContext context, SheetValue value) async {
    final block = frontmatterBlock(head);
    if (block == null) return;
    final field = frontmatterFieldsIn(block.text).fields
        .where((field) => field.key == value.key)
        .firstOrNull;
    final type = field?.type ?? FrontmatterFieldType.text;
    final shown = field == null
        ? const <String>[]
        : type == FrontmatterFieldType.list
        ? field.items
        : field.values;
    final edited = await showFrontmatterFieldDialog(
      context,
      fieldKey: value.key,
      type: type,
      values: shown,
    );
    if (edited == null) return;
    // Saved as it was shown: nothing is written.
    final yaml = _yamlOf(edited.type, edited.values);
    if (edited.type == type && yaml == _yamlOf(type, shown)) return;
    actions.onSet(value.key, yaml);
  }

  Future<void> _add(
    BuildContext context,
    Map<String, SheetValue> values,
  ) async {
    final added = await showFrontmatterFieldDialog(
      context,
      // One the note has a value for is edited in its own row.
      unavailable: (key) => frontmatterKeyHolds(head, key),
    );
    if (added == null) return;
    actions.onSet(added.key, _yamlOf(added.type, added.values));
  }

  static String _yamlOf(FrontmatterFieldType type, List<String> values) =>
      type == FrontmatterFieldType.list
      ? frontmatterListYaml(values)
      : frontmatterFieldYaml(type, values);

  List<Widget> _scenes(BuildContext context) {
    final theme = Theme.of(context);
    return [
      const SizedBox(height: 14),
      _title(context, '${AppStrings.novelScenes} (${scenes.length})'),
      for (final scene in scenes)
        InkWell(
          key: Key('sheet-scene-${scene.path}'),
          onTap: () => onOpenScene?.call(scene.path),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 9),
            child: Row(
              children: [
                Expanded(child: Text(scene.name)),
                const SizedBox(width: 10),
                if ([?bookOf?.call(scene.path), ?scene.first('when')]
                    case final about when about.isNotEmpty)
                  Flexible(
                    child: Text(
                      about.join(' · '),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
    ];
  }
}
