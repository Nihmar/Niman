/// The text of a part of a draft (#1583): the label typed over on the
/// drawing is the one the form's field edits.
library;

import 'package:niman/src/diagrams/builder/arrow_draft.dart';
import 'package:niman/src/diagrams/builder/diagram_draft.dart';
import 'package:niman/src/diagrams/builder/draft_part.dart';
import 'package:niman/src/diagrams/builder/flowchart_draft.dart';
import 'package:niman/src/diagrams/builder/flowchart_groups.dart';
import 'package:niman/src/diagrams/builder/pie_draft.dart';
import 'package:niman/src/diagrams/builder/rows_draft.dart';
import 'package:niman/src/diagrams/builder/sequence_boxes.dart';
import 'package:niman/src/diagrams/builder/sequence_draft.dart';
import 'package:niman/src/diagrams/builder/sequence_item_draft.dart';
import 'package:niman/src/diagrams/builder/slice_draft.dart';

/// The text of [part] of [draft], empty where it has none yet, or null when
/// [draft] has no such part.
String? draftPartText(DiagramDraft draft, DraftPart part) {
  if (!draftHasPart(draft, part)) return null;
  if (draft is RowsDraft) {
    final row = draft.rowOf(part);
    return row == null ? draft.title ?? '' : draft.textAt(row);
  }
  return switch (part) {
    DraftBox(:final id) => switch (draft) {
      FlowchartDraft() => switch (draft.step(id)) {
        final step? => draft.hasText(step) ? step.label : null,
        null => draft.group(id)?.title,
      },
      SequenceDraft() => draft.participant(id)?.label ?? draft.box(id)?.title,
      _ => null,
    },
    DraftRow(:final index) => switch (draftRows(draft)[index]) {
      ArrowDraft(:final label) => label ?? '',
      MessageDraft(:final text) || NoteDraft(:final text) => text,
      BlockDraft(kind: BlockKind.rect) => null,
      BlockDraft(:final label) || SectionDraft(:final label) => label,
      SliceDraft(:final label) => label,
      _ => null,
    },
    DraftTitle() => draft is PieDraft ? draft.title ?? '' : null,
  };
}

/// [draft] with the text of [part] made [text]; [draft] itself when it has
/// no such part.
DiagramDraft withDraftPartText(
  DiagramDraft draft,
  DraftPart part,
  String text,
) {
  if (!draftHasPart(draft, part)) return draft;
  if (draft is RowsDraft) {
    final row = draft.rowOf(part);
    return row == null ? draft.withTitle(text) : draft.withTextAt(row, text);
  }
  return switch ((draft, part)) {
    (final FlowchartDraft chart, DraftBox(:final id)) =>
      chart.step(id) == null
          ? chart.renameGroup(id, text)
          : chart.updateStep(id, label: text),
    (final FlowchartDraft chart, DraftRow(:final index)) => chart.updateArrow(
      index,
      chart.arrows[index].copyWith(label: text),
    ),
    (final SequenceDraft sequence, DraftBox(:final id)) =>
      sequence.participant(id) == null
          ? sequence.renameBox(id, text)
          : sequence.updateParticipant(id, label: text),
    (final SequenceDraft sequence, DraftRow(:final index)) =>
      sequence.updateItem(index, switch (sequence.items[index]) {
        final MessageDraft message => message.copyWith(text: text),
        final NoteDraft note => note.copyWith(text: text),
        final BlockDraft block when block.kind != BlockKind.rect =>
          block.copyWith(label: text),
        SectionDraft() => SectionDraft(text),
        final item => item,
      }),
    (final PieDraft pie, DraftRow(:final index)) => pie.updateSlice(
      index,
      label: text,
    ),
    (final PieDraft pie, DraftTitle()) => pie.withTitle(text),
    _ => draft,
  };
}
