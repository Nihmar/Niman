/// The menus that colour a part of a draft (#1584), the same on the
/// drawing's bar and in the forms.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:niman/src/diagrams/builder/draft_colour.dart';
import 'package:niman/src/diagrams/builder/draft_part.dart';
import 'package:niman/src/diagrams/builder/flowchart_colours.dart';
import 'package:niman/src/diagrams/builder/flowchart_draft.dart';
import 'package:niman/src/diagrams/builder/sequence_boxes.dart';
import 'package:niman/src/diagrams/builder/sequence_draft.dart';
import 'package:niman/src/diagrams/builder/sequence_item_draft.dart';
import 'package:niman/src/diagrams/css_color.dart';
import 'package:niman/src/ui/diagram_builder/builder_controller.dart';
import 'package:niman/src/ui/diagram_builder/part_colour_label.dart';
import 'package:niman/src/ui/diagram_builder/selection_action.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:niman/src/ui/theme/color_picker_dialog.dart';

/// The colour of the flowchart's step or group [id]: none, a ready one, one
/// of the chart's own classes, or any other. Off when [id] is null.
SelectionAction flowColourAction(
  BuildContext context,
  DiagramBuilderController controller,
  String? id,
) {
  FlowchartDraft chart() => controller.draft as FlowchartDraft;
  final classes = chart().colourClasses;
  final now = id == null ? null : chart().colourOf(id);
  final name = now?.className;
  return _colourAction(
    context,
    isOn: id != null,
    shown: now?.shown,
    value: switch (now) {
      null => AppStrings.diagramBuilderColourNone,
      (ready: final ready?, className: _, shown: _) => draftColourLabel(ready),
      (ready: _, className: final name?, shown: _) =>
        AppStrings.diagramBuilderColourClass(name),
      _ => AppStrings.diagramBuilderColourCustom,
    },
    onNone: () => controller.update(chart().withColour(id!, null)),
    onColour: (colours) => controller.update(chart().withColour(id!, colours)),
    more: [
      for (final MapEntry(:key, value: colour) in classes.entries)
        SelectionChoice(
          label: AppStrings.diagramBuilderColourClass(key),
          icon: ColourDisc(colour),
          isCurrent: name == key,
          onChosen: () => controller.update(chart().withColourClass(id!, key)),
        ),
    ],
  );
}

/// The colour of the sequence's [part]: a box, or the row that opens a
/// `rect`, which is nothing without one.
SelectionAction sequenceColourAction(
  BuildContext context,
  DiagramBuilderController controller,
  DraftPart part,
) {
  SequenceDraft sequence() => controller.draft as SequenceDraft;
  final text = switch (part) {
    DraftBox(:final id) => sequence().box(id)?.colour ?? '',
    DraftRow(:final index) => switch (sequence().items[index]) {
      BlockDraft(:final label) => label,
      _ => '',
    },
    DraftTitle() => '',
  };
  final shown = parseCssColor(text);
  final ready = DraftColour.values
      .where((colour) => colour.color == shown)
      .firstOrNull;
  void set(String? colour) => controller.update(switch (part) {
    DraftRow(:final index) => sequence().updateItem(
      index,
      BlockDraft(kind: BlockKind.rect, label: colour ?? ''),
    ),
    DraftBox(:final id) => sequence().colourBox(id, colour),
    DraftTitle() => sequence(),
  });
  return _colourAction(
    context,
    isOn: true,
    shown: shown,
    value: text.isEmpty
        ? AppStrings.diagramBuilderColourNone
        : ready != null
        ? draftColourLabel(ready)
        : AppStrings.diagramBuilderColourCustom,
    onNone: part is DraftRow ? null : () => set(null),
    onColour: (colours) => set(rgbText(parseCssColor(colours.fill)!)),
  );
}

SelectionAction _colourAction(
  BuildContext context, {
  required bool isOn,
  required Color? shown,
  required String value,
  required VoidCallback? onNone,
  required ValueChanged<ColourSet> onColour,
  List<SelectionChoice> more = const [],
}) {
  Future<void> other() async {
    final picked = await showColorPickerDialog(
      context,
      title: AppStrings.diagramBuilderColour,
      initial: shown ?? DraftColour.blue.color,
    );
    // The bar it was chosen from may be gone: a phone's keyboard, up for the
    // dialog, takes its room.
    if (picked != null) onColour(colourSetOf(picked));
  }

  return SelectionAction.menu(
    name: 'colour',
    label: AppStrings.diagramBuilderColour,
    icon: shown == null
        ? const Icon(Icons.palette_outlined)
        : ColourDisc(shown),
    value: isOn ? value : null,
    choices: [
      if (onNone != null)
        SelectionChoice(
          label: AppStrings.diagramBuilderColourNone,
          icon: const ColourDisc(null),
          onChosen: onNone,
        ),
      for (final colour in DraftColour.values)
        SelectionChoice(
          label: draftColourLabel(colour),
          icon: ColourDisc(colour.color),
          onChosen: () => onColour(colour.set),
        ),
      ...more,
      SelectionChoice(
        label: AppStrings.diagramBuilderColourOther,
        icon: const Icon(Icons.colorize_outlined, size: 20),
        onChosen: () => unawaited(other()),
      ),
    ],
  );
}
