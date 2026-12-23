/// The rows of a sequence that draw nothing of their own (#1584): who
/// becomes active or is no more, and the messages' numbers.
library;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:niman/src/diagrams/builder/draft_part.dart';
import 'package:niman/src/diagrams/builder/sequence_draft.dart';
import 'package:niman/src/diagrams/builder/sequence_item_draft.dart';
import 'package:niman/src/ui/diagram_builder/builder_controller.dart';
import 'package:niman/src/ui/diagram_builder/draft_text_field.dart';
import 'package:niman/src/ui/diagram_builder/participant_picker.dart';
import 'package:niman/src/ui/diagram_builder/sequence_row_frame.dart';
import 'package:niman/src/ui/menu_choice_button.dart';
import 'package:niman/src/ui/strings.dart';

InputDecoration _field(String label) => InputDecoration(
  labelText: label,
  isDense: true,
  border: const OutlineInputBorder(),
);

/// `activate` and `deactivate`: who, and which of the two.
final class SequenceActivationRow extends StatelessWidget {
  /// The row of [activation] at [index] of [controller]'s items.
  const new({
    required this.controller,
    required this.index,
    required this.activation,
    required this.onDelete,
    super.key,
  });

  /// What is being built.
  final DiagramBuilderController controller;

  /// Where the row stands in the list.
  final int index;

  /// The row.
  final ActivationDraft activation;

  /// Called to delete it.
  final VoidCallback onDelete;

  SequenceDraft get _sequence => controller.draft as SequenceDraft;

  void _set(String participant, {required bool active}) => controller.update(
    _sequence.updateItem(index, ActivationDraft(participant, active: active)),
  );

  @override
  Widget build(BuildContext context) => SequenceRowFrame(
    controller: controller,
    index: index,
    onDelete: onDelete,
    icon: const Icon(Icons.align_vertical_center),
    child: Column(
      children: [
        ParticipantPicker(
          fieldKey: Key('activation-who-$index'),
          label: AppStrings.diagramBuilderParticipant,
          participants: _sequence.participants,
          value: activation.participant,
          onChanged: (id) {
            if (id != null) _set(id, active: activation.active);
          },
        ),
        const SizedBox(height: 6),
        MenuChoiceButton<bool>(
          key: Key('activation-active-$index'),
          value: activation.active,
          decoration: _field(AppStrings.diagramBuilderActivity),
          options: [
            (true, AppStrings.diagramBuilderActivationStart),
            (false, AppStrings.diagramBuilderActivationEnd),
          ],
          onChanged: (active) => _set(activation.participant, active: active),
        ),
      ],
    ),
  );
}

/// `autonumber`: whether the messages after it show their number, and from
/// which.
final class SequenceNumberingRow extends StatelessWidget {
  /// The row of [numbering] at [index] of [controller]'s items.
  const new({
    required this.controller,
    required this.index,
    required this.numbering,
    required this.onDelete,
    super.key,
  });

  /// What is being built.
  final DiagramBuilderController controller;

  /// Where the row stands in the list.
  final int index;

  /// The row.
  final AutonumberDraft numbering;

  /// Called to delete it.
  final VoidCallback onDelete;

  void _set(AutonumberDraft next, {Object? typing}) => controller.update(
    (controller.draft as SequenceDraft).updateItem(index, next),
    typing: typing,
  );

  Widget _number(
    String name,
    String label,
    int? value,
    AutonumberDraft Function(int? value) withValue,
  ) => Expanded(
    child: DraftTextField(
      fieldKey: Key('$name-$index'),
      value: value == null ? '' : '$value',
      label: label,
      hint: '1',
      says: (text) => withValue(int.tryParse(text)) == numbering,
      keyboardType: TextInputType.number,
      inputFormatters: [
        FilteringTextInputFormatter.digitsOnly,
        LengthLimitingTextInputFormatter(9),
      ],
      onFocus: () => controller.select(DraftRow(index)),
      onChanged: (text) =>
          _set(withValue(int.tryParse(text)), typing: (name, index)),
    ),
  );

  @override
  Widget build(BuildContext context) => SequenceRowFrame(
    controller: controller,
    index: index,
    onDelete: onDelete,
    icon: const Icon(Icons.format_list_numbered),
    child: Column(
      children: [
        MenuChoiceButton<bool>(
          key: Key('numbering-visible-$index'),
          value: numbering.visible,
          decoration: _field(AppStrings.diagramBuilderNumbering),
          options: [
            (true, AppStrings.diagramBuilderNumberingOn),
            (false, AppStrings.diagramBuilderNumberingOff),
          ],
          onChanged: (visible) => _set(AutonumberDraft(visible: visible)),
        ),
        if (numbering.visible) ...[
          const SizedBox(height: 6),
          Row(
            children: [
              _number(
                'numbering-start',
                AppStrings.diagramBuilderNumberingStart,
                numbering.start,
                (start) => AutonumberDraft(
                  start: start ?? (numbering.step == null ? null : 1),
                  step: numbering.step,
                ),
              ),
              const SizedBox(width: 8),
              // A step is written after a start: without one it is 1.
              _number(
                'numbering-step',
                AppStrings.diagramBuilderNumberingStep,
                numbering.step,
                (step) => AutonumberDraft(
                  start: step == null ? numbering.start : numbering.start ?? 1,
                  step: step,
                ),
              ),
            ],
          ),
        ],
      ],
    ),
  );
}
