import 'dart:async';

import 'package:flutter/material.dart';
import 'package:niman/src/library/session.dart';
import 'package:niman/src/ui/diagram_builder/builder_heading.dart';
import 'package:niman/src/ui/library_folder_tile.dart';
import 'package:niman/src/ui/menu_choice_button.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:niman/src/ui/todo_block_parts.dart';
import 'package:niman/src/ui/todo_block_text.dart';
import 'package:niman/src/ui/views/editor/view_editing.dart';
import 'package:niman/src/ui/views/editor/view_editor_fields.dart';
import 'package:niman/src/ui/views/editor/view_editor_find.dart';
import 'package:niman/src/ui/views/editor/view_hint.dart';
import 'package:niman/src/ui/views/editor/view_words.dart';
import 'package:niman/src/ui/views/view_block_view.dart' show viewShowIcon;
import 'package:niman/src/views/view_block.dart';

/// The questions a `view` block answers, one under the other.
final class ViewEditorForm extends StatelessWidget {
  /// The form of the block [editing], in the library of [session]. [wrong] are
  /// the lines of the block that could not be read.
  const new({
    required this.editing,
    required this.session,
    this.wrong = const [],
    super.key,
  });

  /// The block.
  final ViewEditing editing;

  /// The library, for its folders.
  final LibrarySession session;

  /// What the text of the block had wrong.
  final List<Widget> wrong;

  /// The lines of [block] that cannot be read, to be chosen again.
  static List<Widget> wrongIn(ViewBlock block) => [
    for (final error in block.errors)
      TodoBlockProblem(text: todoBlockErrorText(error), line: error.line),
  ];

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: editing,
    builder: (context, _) {
      final block = editing.block;
      final show = block.show;
      return SingleChildScrollView(
        key: const Key('view-editor-form'),
        padding: const EdgeInsets.only(bottom: 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ...wrong,
            BuilderHeading(text: AppStrings.viewHow),
            _shows([
              for (final it in ViewShow.values)
                if (!it.ofProject) it,
            ], show),
            if (editing.choices.inProject || show.ofProject) ...[
              BuilderHeading(text: AppStrings.viewParts),
              _shows([
                for (final it in ViewShow.values)
                  if (it.ofProject) it,
              ], show),
            ],
            ViewHint(viewShowHint(show), key: const Key('view-show-hint')),
            if (!show.ofProject) ViewEditorFind(editing: editing),
            _padded(_place(context, block)),
            if (!show.ofProject && show != ViewShow.counts)
              ViewEditorFields(editing: editing),
            if (!show.ofProject) ...[
              BuilderHeading(text: AppStrings.viewOrder),
              _padded(_group(block)),
              ViewHint(AppStrings.viewGroupHint),
              if (show != ViewShow.counts) _padded(_sort(block)),
            ],
            if (show == ViewShow.timeline || !show.ofProject)
              _padded(_limit(block)),
          ],
        ),
      );
    },
  );

  Widget _padded(Widget child) =>
      Padding(padding: const EdgeInsets.fromLTRB(16, 8, 16, 0), child: child);

  Widget _shows(List<ViewShow> shows, ViewShow now) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 16),
    child: Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final it in shows)
          ChoiceChip(
            key: Key('view-show-${it.name}'),
            avatar: Icon(viewShowIcon(it), size: 18),
            showCheckmark: false,
            label: Text(viewShowName(it)),
            selected: it == now,
            onSelected: (_) {
              if (it != now) editing.show(it);
            },
          ),
      ],
    ),
  );

  Widget _place(BuildContext context, ViewBlock block) {
    final written = block.place;
    final place = switch (written?.toLowerCase()) {
      null || 'project' => '',
      'library' => 'library',
      _ => written!,
    };
    const folder = '/';
    return MenuChoiceButton<String>(
      key: const Key('view-place'),
      value: place,
      decoration: InputDecoration(labelText: AppStrings.viewWhere),
      options: [
        if (editing.choices.inProject) ('', AppStrings.viewHere),
        // Outside a project a block looks in the whole library already.
        (editing.choices.inProject ? 'library' : '', AppStrings.viewEverywhere),
        if (!const {'', 'library'}.contains(place)) (place, place),
        (folder, '${AppStrings.searchFilterFolder}…'),
      ],
      itemKey: (it) => Key('view-place-$it'),
      onChanged: (it) {
        if (it != folder) return editing.set('in', it);
        unawaited(_pickFolder(context, place));
      },
    );
  }

  Future<void> _pickFolder(BuildContext context, String now) async {
    final picked = await pickLibraryFolder(
      context,
      session,
      current: now == 'library' ? '' : now,
      title: AppStrings.viewWhere,
    );
    if (picked != null) editing.set('in', picked.isEmpty ? 'library' : picked);
  }

  Widget _group(ViewBlock block) {
    final needed =
        block.show == ViewShow.columns || block.show == ViewShow.counts;
    return _property(
      key: 'view-group',
      label: AppStrings.manuscriptGroup,
      value: block.group,
      none: needed ? null : AppStrings.viewNoGroup,
      offered: editing.choices.properties(editing.find.kinds),
      onChanged: (name) => editing.set('group', name),
    );
  }

  Widget _sort(ViewBlock block) {
    final sort = block.sort;
    final down = sort?.startsWith('-') ?? false;
    final by = sort?.replaceFirst('-', '');
    return Row(
      children: [
        Expanded(
          child: _property(
            key: 'view-sort',
            label: AppStrings.shelfSort,
            value: by,
            none: AppStrings.viewNoSort,
            offered: [
              for (final it in editing.choices.computed)
                if (it != 'text') it,
              for (final it in editing.choices.properties(editing.find.kinds))
                // The line takes a property of one word.
                if (!it.contains(RegExp(r'[\s,:]'))) it,
            ],
            onChanged: (name) => editing.set(
              'sort',
              name == null ? null : '${down ? '-' : ''}$name',
            ),
          ),
        ),
        const SizedBox(width: 8),
        IconButton(
          key: const Key('view-sort-down'),
          icon: Icon(down ? Icons.south_outlined : Icons.north_outlined),
          tooltip: down ? AppStrings.sortDescending : AppStrings.sortAscending,
          onPressed: by == null
              ? null
              : () => editing.set('sort', down ? by : '-$by'),
        ),
      ],
    );
  }

  /// A property picked among [offered], or none where [none] says so.
  Widget _property({
    required String key,
    required String label,
    required String? value,
    required String? none,
    required List<String> offered,
    required ValueChanged<String?> onChanged,
  }) {
    final now = offered
        .where((it) => it.toLowerCase() == value?.toLowerCase())
        .firstOrNull;
    return MenuChoiceButton<String?>(
      key: Key(key),
      value: now ?? value,
      decoration: InputDecoration(labelText: label),
      menuMaxHeight: 360,
      options: [
        if (none != null) (null, none),
        if (value != null && now == null) (value, editing.named.label(value)),
        for (final it in offered) (it, editing.named.label(it)),
      ],
      itemKey: (it) => Key('$key-$it'),
      onChanged: onChanged,
    );
  }

  Widget _limit(ViewBlock block) => MenuChoiceButton<int>(
    key: const Key('view-limit'),
    value: block.limit,
    decoration: InputDecoration(labelText: AppStrings.viewMost),
    options: [
      for (final it in {
        1,
        3,
        5,
        8,
        12,
        20,
        50,
        100,
        500,
        block.limit,
      }.toList()..sort())
        (it, '$it'),
    ],
    itemKey: (it) => Key('view-limit-$it'),
    onChanged: (it) => editing.set('limit', it == 50 ? null : '$it'),
  );
}
