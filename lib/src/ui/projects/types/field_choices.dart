import 'package:flutter/material.dart';
import 'package:niman/src/ui/strings.dart';

/// The values a field is chosen from, one in each row, in the order their
/// columns and their counts have (#1601).
final class FieldChoices extends StatefulWidget {
  /// Starts from [values]; [onChanged] takes them after each change, the empty
  /// ones left out.
  const new({required this.values, required this.onChanged, super.key});

  /// The values there are.
  final List<String> values;

  /// Takes the values.
  final ValueChanged<List<String>> onChanged;

  @override
  State<FieldChoices> createState() => _FieldChoicesState();
}

typedef _Row = ({TextEditingController text, FocusNode focus});

final class _FieldChoicesState extends State<FieldChoices> {
  late final List<_Row> _rows = [
    for (final value in widget.values.isEmpty ? [''] : widget.values)
      _rowOf(value),
  ];

  _Row _rowOf(String value) =>
      (text: TextEditingController(text: value), focus: FocusNode());

  void _drop(_Row row) {
    row.text.dispose();
    row.focus.dispose();
  }

  @override
  void dispose() {
    _rows.forEach(_drop);
    super.dispose();
  }

  void _say() => widget.onChanged([
    for (final row in _rows)
      if (row.text.text.trim() case final value when value.isNotEmpty) value,
  ]);

  void _add(int at) {
    final row = _rowOf('');
    setState(() => _rows.insert(at, row));
    row.focus.requestFocus();
  }

  void _remove(int at) {
    final row = _rows[at];
    setState(() => _rows.removeAt(at));
    // Its field is still on screen until the frame is drawn.
    WidgetsBinding.instance.addPostFrameCallback((_) => _drop(row));
    _say();
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text(
        AppStrings.fieldChoices,
        style: Theme.of(context).textTheme.labelLarge,
      ),
      ReorderableListView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        buildDefaultDragHandles: false,
        itemCount: _rows.length,
        onReorderItem: (from, to) {
          setState(() => _rows.insert(to, _rows.removeAt(from)));
          _say();
        },
        itemBuilder: (context, at) => Row(
          key: ObjectKey(_rows[at].text),
          children: [
            ReorderableDragStartListener(
              index: at,
              child: const Padding(
                padding: EdgeInsets.all(8),
                child: Icon(Icons.drag_indicator),
              ),
            ),
            Expanded(
              child: TextField(
                key: Key('field-choice-$at'),
                controller: _rows[at].text,
                focusNode: _rows[at].focus,
                decoration: const InputDecoration(isDense: true),
                onChanged: (_) => _say(),
                onSubmitted: (_) => _add(at + 1),
              ),
            ),
            IconButton(
              key: Key('field-choice-remove-$at'),
              icon: const Icon(Icons.close, size: 20),
              tooltip: AppStrings.catalogRemove,
              onPressed: _rows.length == 1 ? null : () => _remove(at),
            ),
          ],
        ),
      ),
      Align(
        alignment: AlignmentDirectional.centerStart,
        child: TextButton.icon(
          key: const Key('field-choice-add'),
          icon: const Icon(Icons.add),
          label: Text(AppStrings.fieldChoiceAdd),
          onPressed: () => _add(_rows.length),
        ),
      ),
    ],
  );
}
