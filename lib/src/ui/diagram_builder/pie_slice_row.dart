import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:niman/src/diagrams/builder/slice_draft.dart';
import 'package:niman/src/diagrams/builder/slice_value.dart';
import 'package:niman/src/ui/diagram_builder/draft_text_field.dart';
import 'package:niman/src/ui/diagram_builder/row_action.dart';
import 'package:niman/src/ui/diagram_builder/row_drag_handle.dart';
import 'package:niman/src/ui/diagram_builder/row_frame.dart';
import 'package:niman/src/ui/diagram_builder/row_menu.dart';
import 'package:niman/src/ui/diagram_builder/row_moves.dart';
import 'package:niman/src/ui/strings.dart';

/// One slice of a pie (#1415): its colour as drawn, its label, its value
/// with a minus and a plus, and a menu.
///
/// On a narrow screen the value goes under the label, so that neither is
/// squeezed; the row grows with the text.
final class PieSliceRow extends StatelessWidget {
  /// The row for the slice at [index].
  const new({
    required this.index,
    required this.slice,
    required this.color,
    required this.onSelect,
    required this.onLabel,
    required this.onValue,
    required this.onTypedValue,
    required this.onDelete,
    required this.moves,
    this.selected = false,
    this.autofocus = false,
    super.key,
  });

  /// Where the slice stands in the list.
  final int index;

  /// The slice.
  final SliceDraft slice;

  /// The colour the pie draws it in.
  final Color color;

  /// Whether it is the selected one.
  final bool selected;

  /// Called when the row is chosen.
  final VoidCallback onSelect;

  /// Called with the label after an edit.
  final ValueChanged<String> onLabel;

  /// Called with the value after a step up or down.
  final ValueChanged<double> onValue;

  /// Called with the value as it is typed.
  final ValueChanged<double> onTypedValue;

  /// What moves it from its menu.
  final RowMoves Function() moves;

  /// Called to delete the slice.
  final VoidCallback onDelete;

  /// Whether the label takes the focus when the row shows.
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    final label = Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: DraftTextField(
        fieldKey: Key('slice-label-$index'),
        value: slice.label,
        label: AppStrings.diagramBuilderLabel,
        autofocus: autofocus,
        onFocus: onSelect,
        onChanged: onLabel,
      ),
    );
    final stepper = _ValueStepper(
      index: index,
      value: slice.value,
      onChanged: onValue,
      onTyped: onTypedValue,
    );
    final menu = RowMenu(
      actions: const [RowAction.delete],
      moves: moves,
      onAction: (_) => onDelete(),
    );
    final swatch = Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6),
      child: ExcludeSemantics(
        child: DecoratedBox(
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          child: const SizedBox.square(dimension: 18),
        ),
      ),
    );
    return RowFrame(
      selected: selected,
      onTap: onSelect,
      child: LayoutBuilder(
        builder: (context, box) {
          final wide = box.maxWidth >= 520;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  RowDragHandle(index: index),
                  swatch,
                  Expanded(child: label),
                  if (wide) ...[const SizedBox(width: 8), stepper],
                  menu,
                ],
              ),
              if (!wide)
                Align(
                  alignment: Alignment.centerRight,
                  child: Padding(
                    padding: const EdgeInsets.only(right: 8, bottom: 4),
                    child: stepper,
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

/// A value with a minus and a plus either side and the number typed in
/// between.
final class _ValueStepper extends StatefulWidget {
  const new({
    required this.index,
    required this.value,
    required this.onChanged,
    required this.onTyped,
  });

  final int index;
  final double value;
  final ValueChanged<double> onChanged;
  final ValueChanged<double> onTyped;

  @override
  State<_ValueStepper> createState() => _ValueStepperState();
}

final class _ValueStepperState extends State<_ValueStepper> {
  late final TextEditingController _controller = TextEditingController(
    text: formatSliceValue(widget.value),
  );

  double get _typed => parseSliceValue(_controller.text) ?? 0;

  @override
  void didUpdateWidget(_ValueStepper oldWidget) {
    super.didUpdateWidget(oldWidget);
    // What is typed already says the value: only another row's value, or a
    // step, changes the text.
    if (_typed != widget.value) {
      _controller.text = formatSliceValue(widget.value);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _typedIn(String text) {
    widget.onTyped(parseSliceValue(text) ?? 0);
    setState(() {});
  }

  void _step(double by) => widget.onChanged(widget.value + by);

  @override
  Widget build(BuildContext context) {
    final invalid = _typed <= 0;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          key: Key('slice-down-${widget.index}'),
          tooltip: AppStrings.diagramBuilderValueDown,
          icon: const Icon(Icons.remove),
          onPressed: widget.value > 1 ? () => _step(-1) : null,
        ),
        SizedBox(
          width: 88,
          child: TextField(
            key: Key('slice-value-${widget.index}'),
            controller: _controller,
            textAlign: TextAlign.center,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp('[0-9.,]')),
            ],
            onChanged: _typedIn,
            decoration: InputDecoration(
              labelText: AppStrings.diagramBuilderValue,
              isDense: true,
              border: OutlineInputBorder(
                borderSide: BorderSide(
                  color: invalid
                      ? Theme.of(context).colorScheme.error
                      : Theme.of(context).colorScheme.outline,
                ),
              ),
            ),
          ),
        ),
        IconButton(
          key: Key('slice-up-${widget.index}'),
          tooltip: AppStrings.diagramBuilderValueUp,
          icon: const Icon(Icons.add),
          onPressed: () => _step(1),
        ),
      ],
    );
  }
}
