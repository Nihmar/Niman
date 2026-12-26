import 'package:flutter/material.dart';
import 'package:niman/src/ui/diagram_builder/builder_heading.dart';
import 'package:niman/src/ui/menu_choice_button.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:niman/src/ui/views/editor/view_editing.dart';
import 'package:niman/src/ui/views/editor/view_hint.dart';

/// What a `view` block shows of each note, in order.
final class ViewEditorFields extends StatelessWidget {
  /// The fields of the block [editing].
  const new({required this.editing, super.key});

  /// The block.
  final ViewEditing editing;

  @override
  Widget build(BuildContext context) {
    final fields = editing.block.fields;
    final has = {for (final field in fields) field.toLowerCase()};
    final others = [
      for (final it in {
        ...editing.choices.computed,
        ...editing.choices.properties(editing.find.kinds),
      })
        // The line has commas between.
        if (!has.contains(it.toLowerCase()) && !it.contains(',')) it,
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        BuilderHeading(text: AppStrings.viewSees),
        ReorderableListView.builder(
          key: const Key('view-fields'),
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          buildDefaultDragHandles: false,
          itemCount: fields.length,
          onReorderItem: (from, to) {
            final next = [...fields];
            next.insert(to, next.removeAt(from));
            editing.showFields(next);
          },
          itemBuilder: (context, at) => ListTile(
            key: Key('view-field-${fields[at]}'),
            dense: true,
            leading: ReorderableDragStartListener(
              index: at,
              child: const Icon(Icons.drag_indicator),
            ),
            title: Text(editing.named.label(fields[at])),
            trailing: IconButton(
              key: Key('view-field-remove-${fields[at]}'),
              icon: const Icon(Icons.close),
              tooltip: AppStrings.catalogRemove,
              // With none it would show the title again.
              onPressed: fields.length == 1
                  ? null
                  : () => editing.showFields([...fields]..removeAt(at)),
            ),
          ),
        ),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: MenuChoiceButton<String>(
              key: const Key('view-field-add'),
              value: '',
              menuMaxHeight: 360,
              options: [for (final it in others) (it, editing.named.label(it))],
              itemKey: (it) => Key('view-field-add-$it'),
              onChanged: (it) => editing.showFields([...fields, it]),
              child: Text(AppStrings.frontmatterAddField),
            ),
          ),
        ),
        ViewHint(AppStrings.viewSeesHint),
      ],
    );
  }
}
