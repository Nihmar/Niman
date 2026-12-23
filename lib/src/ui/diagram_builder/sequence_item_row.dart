import 'dart:async';

import 'package:flutter/material.dart';
import 'package:niman/src/diagrams/builder/draft_part.dart';
import 'package:niman/src/diagrams/builder/sequence_draft.dart';
import 'package:niman/src/diagrams/builder/sequence_item_draft.dart';
import 'package:niman/src/ui/diagram_builder/builder_controller.dart';
import 'package:niman/src/ui/diagram_builder/builder_deletes.dart';
import 'package:niman/src/ui/diagram_builder/kept_line_row.dart';
import 'package:niman/src/ui/diagram_builder/row_moves.dart';
import 'package:niman/src/ui/diagram_builder/sequence_actions.dart';
import 'package:niman/src/ui/diagram_builder/sequence_block_rows.dart';
import 'package:niman/src/ui/diagram_builder/sequence_mark_rows.dart';
import 'package:niman/src/ui/diagram_builder/sequence_message_row.dart';
import 'package:niman/src/ui/diagram_builder/sequence_note_row.dart';
import 'package:niman/src/ui/strings.dart';

/// One row of a sequence's form, of whichever kind it is (#1584), set in by
/// the blocks round it.
final class SequenceItemRow extends StatelessWidget {
  /// The row at [index] of [controller]'s items.
  const new({
    required this.controller,
    required this.index,
    required this.depth,
    this.open,
    this.isStray = false,
    this.autofocus = false,
    super.key,
  });

  /// What is being built.
  final DiagramBuilderController controller;

  /// Where the row stands in the list.
  final int index;

  /// How many blocks are round it.
  final int depth;

  /// For a row of a block, where the block opens.
  final int? open;

  /// Whether it ends an activation nobody started.
  final bool isStray;

  /// Whether its text takes the focus when the row shows.
  final bool autofocus;

  /// How far a block sets its rows in, and how many blocks do: past them a
  /// phone's row would have no room left.
  static const double _indent = 14;
  static const int _deepest = 4;

  SequenceDraft get _sequence => controller.draft as SequenceDraft;

  void _set(SequenceItemDraft item, {bool typing = false}) => controller.update(
    _sequence.updateItem(index, item),
    typing: typing ? DraftRow(index) : null,
  );

  @override
  Widget build(BuildContext context) {
    final row = _row(context);
    final inset = (depth > _deepest ? _deepest : depth) * _indent;
    return Padding(
      padding: EdgeInsetsDirectional.only(start: inset),
      child: isStray
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [row, const _StrayWarning()],
            )
          : row,
    );
  }

  Widget _row(BuildContext context) {
    final part = DraftRow(index);
    final selected = controller.part == part;
    void select() => controller.select(part);
    void delete() => unawaited(deletePart(context, controller, part));
    final block = switch (open == null ? null : _sequence.items[open!]) {
      BlockDraft(:final kind) => kind,
      _ => null,
    };
    return switch (_sequence.items[index]) {
      final MessageDraft message => SequenceMessageRow(
        index: index,
        message: message,
        participants: _sequence.participants,
        selected: selected,
        autofocus: autofocus,
        more: [
          activityAction(controller, index),
          wrapAction(controller, index),
        ],
        onSelect: select,
        onChanged: _set,
        onText: (next) => _set(next, typing: true),
        onDelete: delete,
        moves: () => rowMoves(controller, part, index),
      ),
      final NoteDraft note => SequenceNoteRow(
        index: index,
        note: note,
        participants: _sequence.participants,
        selected: selected,
        autofocus: autofocus,
        more: [wrapAction(controller, index)],
        onSelect: select,
        onChanged: _set,
        onText: (next) => _set(next, typing: true),
        onDelete: delete,
        moves: () => rowMoves(controller, part, index),
      ),
      final BlockDraft block => SequenceBlockRow(
        controller: controller,
        index: index,
        block: block,
        autofocus: autofocus,
        onDelete: delete,
      ),
      final SectionDraft section => SequenceSectionRow(
        controller: controller,
        index: index,
        section: section,
        kind: block,
        autofocus: autofocus,
        onDelete: delete,
      ),
      BlockEndDraft() => SequenceBlockEndRow(
        controller: controller,
        index: index,
        open: open ?? index,
        kind: block ?? BlockKind.alt,
        onDelete: delete,
      ),
      final ActivationDraft activation => SequenceActivationRow(
        controller: controller,
        index: index,
        activation: activation,
        onDelete: delete,
      ),
      final AutonumberDraft numbering => SequenceNumberingRow(
        controller: controller,
        index: index,
        numbering: numbering,
        onDelete: delete,
      ),
      KeptLineDraft(:final text) => KeptLineRow(
        text: text,
        detail: AppStrings.diagramBuilderKept,
        selected: selected,
        onTap: select,
        onDelete: delete,
      ),
    };
  }
}

final class _StrayWarning extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.error;
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 0, 16, 4),
      child: Row(
        children: [
          Icon(Icons.warning_amber, size: 18, color: color),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              AppStrings.diagramBuilderActivityStray,
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: color),
            ),
          ),
        ],
      ),
    );
  }
}
