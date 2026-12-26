import 'package:flutter/material.dart';
import 'package:niman/src/ui/diagram_builder/builder_heading.dart';
import 'package:niman/src/ui/diagram_builder/draft_text_field.dart';
import 'package:niman/src/ui/menu_choice_button.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:niman/src/ui/views/editor/view_editing.dart';
import 'package:niman/src/ui/views/editor/view_hint.dart';
import 'package:niman/src/ui/views/editor/view_words.dart';
import 'package:niman/src/views/view_find.dart';

/// Which notes a `view` block is of: their kinds, the conditions on their
/// properties, and what else to search for.
final class ViewEditorFind extends StatelessWidget {
  /// What the block [editing] looks for.
  const new({required this.editing, super.key});

  /// The block.
  final ViewEditing editing;

  ViewFind get _find => editing.find;

  /// The properties the search has a word for.
  List<String> get _keys => [
    for (final key in editing.choices.properties(_find.kinds))
      if (RegExp(r'^[A-Za-z][A-Za-z0-9_.-]*$').hasMatch(key)) key.toLowerCase(),
  ];

  void _kind(String type, {required bool on}) => editing.look(
    _find.copyWith(
      kinds: [
        for (final kind in _find.kinds)
          if (kind.toLowerCase() != type.toLowerCase()) kind,
        if (on) type,
      ],
    ),
  );

  void _put(int at, ViewCondition? condition, {bool typing = false}) =>
      editing.look(
        _find.copyWith(
          conditions: [
            for (final (index, it) in _find.conditions.indexed)
              if (index != at) it else ?condition,
          ],
        ),
        typing: typing ? 'condition-$at' : null,
      );

  @override
  Widget build(BuildContext context) {
    final keys = _keys;
    final kinds = [
      ...editing.choices.kinds,
      for (final kind in _find.kinds)
        if (!editing.choices.kinds.any(
          (it) => it.$1.toLowerCase() == kind.toLowerCase(),
        ))
          (kind, kind),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        BuilderHeading(text: AppStrings.viewWhich),
        if (kinds.isNotEmpty) ...[
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final (type, name) in kinds)
                  FilterChip(
                    key: Key('view-kind-$type'),
                    label: Text(name),
                    selected: _find.kinds.any(
                      (it) => it.toLowerCase() == type.toLowerCase(),
                    ),
                    onSelected: (on) => _kind(type, on: on),
                  ),
              ],
            ),
          ),
          ViewHint(AppStrings.viewWhichHint),
        ],
        for (final (at, condition) in _find.conditions.indexed)
          _condition(at, condition, keys),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: TextButton.icon(
              key: const Key('view-condition-add'),
              icon: const Icon(Icons.add, size: 18),
              label: Text(AppStrings.viewAddCondition),
              onPressed: keys.isEmpty
                  ? null
                  : () => editing.look(
                      _find.copyWith(
                        conditions: [
                          ..._find.conditions,
                          (key: keys.first, test: ViewTest.has, value: ''),
                        ],
                      ),
                    ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
          child: DraftTextField(
            fieldKey: const Key('view-rest'),
            value: _find.rest,
            label: AppStrings.viewRest,
            onChanged: (text) =>
                editing.look(_find.copyWith(rest: text), typing: 'rest'),
          ),
        ),
        ViewHint(AppStrings.viewRestHint),
      ],
    );
  }

  Widget _condition(int at, ViewCondition condition, List<String> keys) {
    final (:key, :test, :value) = condition;
    final named = editing.named;
    final choices = named.choicesOf(key);
    return Padding(
      key: Key('view-condition-$at'),
      padding: const EdgeInsetsDirectional.fromSTEB(16, 4, 4, 4),
      child: Row(
        children: [
          Expanded(
            child: Wrap(
              spacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                MenuChoiceButton<String>(
                  key: Key('view-condition-$at-key'),
                  value: key,
                  menuMaxHeight: 360,
                  options: [
                    for (final it in {...keys, key}) (it, named.label(it)),
                  ],
                  itemKey: (it) => Key('view-condition-key-$it'),
                  onChanged: (it) => _put(at, (key: it, test: test, value: '')),
                ),
                MenuChoiceButton<ViewTest>(
                  key: Key('view-condition-$at-test'),
                  value: test,
                  options: [
                    for (final it in ViewTest.values) (it, viewTestName(it)),
                  ],
                  itemKey: (it) => Key('view-condition-test-${it.name}'),
                  onChanged: (it) => _put(at, (
                    key: key,
                    test: it,
                    value: it.compares ? value : '',
                  )),
                ),
                if (test.compares && choices.isNotEmpty)
                  MenuChoiceButton<String>(
                    key: Key('view-condition-$at-value'),
                    value:
                        choices
                            .where(
                              (it) => it.toLowerCase() == value.toLowerCase(),
                            )
                            .firstOrNull ??
                        value,
                    options: [
                      for (final it in choices) (it, it),
                      if (value.isNotEmpty &&
                          !choices.any(
                            (it) => it.toLowerCase() == value.toLowerCase(),
                          ))
                        (value, value),
                    ],
                    itemKey: (it) => Key('view-condition-value-$it'),
                    onChanged: (it) =>
                        _put(at, (key: key, test: test, value: it)),
                    child: value.isEmpty ? const Text('…') : null,
                  )
                else if (test.compares)
                  SizedBox(
                    width: 180,
                    child: DraftTextField(
                      fieldKey: Key('view-condition-$at-value'),
                      value: value,
                      label: AppStrings.frontmatterValueLabel,
                      onChanged: (it) => _put(at, (
                        key: key,
                        test: test,
                        value: it,
                      ), typing: true),
                    ),
                  ),
              ],
            ),
          ),
          IconButton(
            key: Key('view-condition-$at-remove'),
            icon: const Icon(Icons.close),
            tooltip: AppStrings.catalogRemove,
            onPressed: () => _put(at, null),
          ),
        ],
      ),
    );
  }
}
