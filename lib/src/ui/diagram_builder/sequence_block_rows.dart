/// The rows a block of a sequence is made of (#1584): the one that opens it,
/// its other sections, and its end.
library;

import 'package:flutter/material.dart';
import 'package:niman/src/diagrams/builder/draft_part.dart';
import 'package:niman/src/diagrams/builder/sequence_draft.dart';
import 'package:niman/src/diagrams/builder/sequence_item_draft.dart';
import 'package:niman/src/ui/diagram_builder/block_kind_label.dart';
import 'package:niman/src/ui/diagram_builder/builder_controller.dart';
import 'package:niman/src/ui/diagram_builder/colour_actions.dart';
import 'package:niman/src/ui/diagram_builder/draft_text_field.dart';
import 'package:niman/src/ui/diagram_builder/selection_menu.dart';
import 'package:niman/src/ui/diagram_builder/sequence_actions.dart';
import 'package:niman/src/ui/diagram_builder/sequence_row_frame.dart';
import 'package:niman/src/ui/strings.dart';

/// What opens a block: what it says of what it holds, with its first
/// section's text or, for a background, its colour.
final class SequenceBlockRow extends StatelessWidget {
  /// The row of [block] at [index] of [controller]'s items.
  const new({
    required this.controller,
    required this.index,
    required this.block,
    required this.onDelete,
    this.autofocus = false,
    super.key,
  });

  /// What is being built.
  final DiagramBuilderController controller;

  /// Where the row stands in the list.
  final int index;

  /// The block.
  final BlockDraft block;

  /// Called to delete it.
  final VoidCallback onDelete;

  /// Whether the text takes the focus when the row shows.
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    final isShade = block.kind == BlockKind.rect;
    return SequenceRowFrame(
      controller: controller,
      index: index,
      onDelete: onDelete,
      more: [
        ?addSectionAction(controller, index),
        wrapAction(controller, index),
      ],
      icon: Icon(
        blockKindIcon(block.kind),
        color: Theme.of(context).colorScheme.primary,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (isShade) ...[
            Text(blockKindLabel(block.kind)),
            SelectionMenuButton(
              key: Key('block-colour-$index'),
              action: sequenceColourAction(
                context,
                controller,
                DraftRow(index),
              ),
            ),
          ] else ...[
            SelectionMenuButton(
              key: Key('block-kind-$index'),
              action: blockKindAction(controller, index),
            ),
            _RowText(
              controller: controller,
              index: index,
              value: block.label,
              autofocus: autofocus,
              withText: (text) => block.copyWith(label: text),
            ),
          ],
        ],
      ),
    );
  }
}

/// What starts another section of a block.
final class SequenceSectionRow extends StatelessWidget {
  /// The row of [section], of a block of [kind], at [index] of
  /// [controller]'s items.
  const new({
    required this.controller,
    required this.index,
    required this.section,
    required this.kind,
    required this.onDelete,
    this.autofocus = false,
    super.key,
  });

  /// What is being built.
  final DiagramBuilderController controller;

  /// Where the row stands in the list.
  final int index;

  /// The section.
  final SectionDraft section;

  /// What its block is.
  final BlockKind? kind;

  /// Called to delete it.
  final VoidCallback onDelete;

  /// Whether the text takes the focus when the row shows.
  final bool autofocus;

  @override
  Widget build(BuildContext context) => SequenceRowFrame(
    controller: controller,
    index: index,
    onDelete: onDelete,
    more: [?addSectionAction(controller, index)],
    icon: const Icon(Icons.horizontal_rule),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          kind?.divider == null
              ? AppStrings.diagramBuilderBlockSection
              : '${AppStrings.diagramBuilderBlockSection} (${kind!.divider})',
        ),
        const SizedBox(height: 4),
        _RowText(
          controller: controller,
          index: index,
          value: section.label,
          autofocus: autofocus,
          withText: SectionDraft.new,
        ),
      ],
    ),
  );
}

/// Where a block ends: dragged, it takes rows in or leaves them out.
final class SequenceBlockEndRow extends StatelessWidget {
  /// The row at [index] of [controller]'s items that ends the block of
  /// [kind] opened at [open].
  const new({
    required this.controller,
    required this.index,
    required this.open,
    required this.kind,
    required this.onDelete,
    super.key,
  });

  /// What is being built.
  final DiagramBuilderController controller;

  /// Where the row stands in the list.
  final int index;

  /// Where its block opens.
  final int open;

  /// What its block is.
  final BlockKind kind;

  /// Called to delete the block.
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) => SequenceRowFrame(
    controller: controller,
    index: index,
    selects: open,
    onDelete: onDelete,
    icon: const Icon(Icons.keyboard_arrow_up),
    child: Text(AppStrings.diagramBuilderBlockEnd(blockKindLabel(kind))),
  );
}

final class _RowText extends StatelessWidget {
  const new({
    required this.controller,
    required this.index,
    required this.value,
    required this.autofocus,
    required this.withText,
  });

  final DiagramBuilderController controller;
  final int index;
  final String value;
  final bool autofocus;

  /// The row with another text.
  final SequenceItemDraft Function(String text) withText;

  @override
  Widget build(BuildContext context) => DraftTextField(
    fieldKey: Key('block-text-$index'),
    value: value,
    label: AppStrings.diagramBuilderText,
    autofocus: autofocus,
    onFocus: () => controller.select(DraftRow(index)),
    onChanged: (text) => controller.update(
      (controller.draft as SequenceDraft).updateItem(index, withText(text)),
      typing: DraftRow(index),
    ),
  );
}
