/// What is done to a sequence's rows and participants (#1584), the same on
/// the drawing's bar and in the form.
library;

import 'package:flutter/material.dart';
import 'package:niman/src/diagrams/builder/draft_colour.dart';
import 'package:niman/src/diagrams/builder/draft_part.dart';
import 'package:niman/src/diagrams/builder/sequence_boxes.dart';
import 'package:niman/src/diagrams/builder/sequence_draft.dart';
import 'package:niman/src/diagrams/builder/sequence_item_draft.dart';
import 'package:niman/src/diagrams/builder/sequence_rows.dart';
import 'package:niman/src/ui/diagram_builder/block_kind_label.dart';
import 'package:niman/src/ui/diagram_builder/builder_controller.dart';
import 'package:niman/src/ui/diagram_builder/selection_action.dart';
import 'package:niman/src/ui/strings.dart';

/// The label a new block of [kind] starts with: a background has to have a
/// colour.
String newBlockLabel(BlockKind kind) =>
    kind == BlockKind.rect ? rgbText(DraftColour.blue.color) : '';

/// Puts the row at [index], or the block it opens, in a new block.
SelectionAction wrapAction(DiagramBuilderController controller, int index) =>
    SelectionAction.menu(
      name: 'wrap',
      label: AppStrings.diagramBuilderBlockWrap,
      icon: const Icon(Icons.data_array),
      value: '',
      choices: [
        for (final kind in BlockKind.values)
          SelectionChoice(
            label: blockKindLabel(kind),
            icon: Icon(blockKindIcon(kind), size: 20),
            onChosen: () => controller.update(
              (controller.draft as SequenceDraft).wrapItem(
                index,
                kind,
                label: newBlockLabel(kind),
              ),
              select: DraftRow(index),
              reveal: true,
            ),
          ),
      ],
    );

/// What the block that opens at [index] says of what it holds: a kind that
/// may have its sections. A background is none of them.
SelectionAction blockKindAction(
  DiagramBuilderController controller,
  int index,
) {
  SequenceDraft sequence() => controller.draft as SequenceDraft;
  final items = sequence().items;
  final block = items[index] as BlockDraft;
  final blocks = blocksOf(items);
  final hasSections = blocks.entries.any(
    (row) => row.value.open == index && items[row.key] is SectionDraft,
  );
  return SelectionAction.menu(
    name: 'kind',
    label: AppStrings.diagramBuilderBlock,
    icon: Icon(blockKindIcon(block.kind)),
    value: blockKindLabel(block.kind),
    choices: [
      for (final kind in BlockKind.values)
        if (kind != BlockKind.rect && (!hasSections || kind.divider != null))
          SelectionChoice(
            label: blockKindLabel(kind),
            icon: Icon(blockKindIcon(kind), size: 20),
            onChosen: () => controller.update(
              sequence().updateItem(
                index,
                (sequence().items[index] as BlockDraft).copyWith(kind: kind),
              ),
            ),
          ),
    ],
  );
}

/// Adds a section at the end of the block the row at [index] is part of, or
/// null where its kind has none.
SelectionAction? addSectionAction(
  DiagramBuilderController controller,
  int index,
) {
  final items = (controller.draft as SequenceDraft).items;
  final open = blocksOf(items)[index]?.open;
  if (open == null || (items[open] as BlockDraft).kind.divider == null) {
    return null;
  }
  return SelectionAction(
    name: 'section',
    label: AppStrings.diagramBuilderBlockAddSection,
    icon: const Icon(Icons.playlist_add),
    onPressed: () {
      final (next, at) = (controller.draft as SequenceDraft).addSection(index);
      controller.update(next, select: DraftRow(at), reveal: true);
    },
  );
}

/// Whether the message at [index] starts or ends an activation.
SelectionAction activityAction(DiagramBuilderController controller, int index) {
  SequenceDraft sequence() => controller.draft as SequenceDraft;
  MessageDraft now() => sequence().items[index] as MessageDraft;
  final message = now();
  SelectionChoice choice(String label, {bool on = false, bool off = false}) =>
      SelectionChoice(
        label: label,
        onChosen: () => controller.update(
          sequence().updateItem(
            index,
            now().marked(activates: on, deactivates: off),
          ),
        ),
      );
  return SelectionAction.menu(
    name: 'activity',
    label: AppStrings.diagramBuilderActivity,
    icon: const Icon(Icons.align_vertical_center),
    value: message.activates
        ? AppStrings.diagramBuilderActivityReceiver
        : message.deactivates
        ? AppStrings.diagramBuilderActivitySender
        : AppStrings.diagramBuilderActivityNone,
    choices: [
      choice(AppStrings.diagramBuilderActivityNone),
      choice(AppStrings.diagramBuilderActivityReceiver, on: true),
      choice(AppStrings.diagramBuilderActivitySender, off: true),
    ],
  );
}

/// Which box participant [id] is in: none, one of the sequence's, or a new
/// one. Off when [id] is null.
SelectionAction boxAction(DiagramBuilderController controller, String? id) {
  SequenceDraft sequence() => controller.draft as SequenceDraft;
  final now = id == null ? null : sequence().participant(id)?.box;
  return SelectionAction.menu(
    name: 'box',
    label: AppStrings.diagramBuilderBox,
    icon: const Icon(Icons.select_all),
    value: id == null
        ? null
        : now == null
        ? AppStrings.diagramBuilderBoxNone
        : boxName(sequence(), now),
    choices: [
      SelectionChoice(
        label: AppStrings.diagramBuilderBoxNone,
        isCurrent: now == null,
        onChosen: () =>
            controller.update(sequence().withParticipantIn(id!, null)),
      ),
      for (final box in sequence().boxes)
        SelectionChoice(
          label: boxName(sequence(), box.id),
          isCurrent: now == box.id,
          onChosen: () =>
              controller.update(sequence().withParticipantIn(id!, box.id)),
        ),
      SelectionChoice(
        label: AppStrings.diagramBuilderBoxNew,
        icon: const Icon(Icons.add, size: 20),
        isCurrent: false,
        onChosen: () {
          final (next, _) = sequence().boxParticipant(
            id!,
            colour: rgbText(DraftColour.blue.color),
          );
          controller.update(next);
        },
      ),
    ],
  );
}

/// The name a person knows box [id] by: its title, or who is in it.
String boxName(SequenceDraft sequence, String id) {
  final title = sequence.box(id)?.title ?? '';
  if (title.isNotEmpty) return title;
  final inside = [
    for (final p in sequence.participants)
      if (p.box == id) p.shownLabel,
  ];
  return '${AppStrings.diagramBuilderBox} (${inside.join(', ')})';
}
