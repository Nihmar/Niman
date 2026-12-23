/// The text of a part of a draft (#1583): the label typed over on the
/// drawing is the one the form's field edits.
library;

import 'package:niman/src/diagrams/builder/arrow_draft.dart';
import 'package:niman/src/diagrams/builder/diagram_draft.dart';
import 'package:niman/src/diagrams/builder/draft_part.dart';
import 'package:niman/src/diagrams/builder/flowchart_draft.dart';
import 'package:niman/src/diagrams/builder/pie_draft.dart';
import 'package:niman/src/diagrams/builder/sequence_draft.dart';
import 'package:niman/src/diagrams/builder/sequence_item_draft.dart';
import 'package:niman/src/diagrams/builder/slice_draft.dart';

/// The text of [part] of [draft], empty where it has none yet, or null when
/// [draft] has no such part.
String? draftPartText(DiagramDraft draft, DraftPart part) {
  if (!draftHasPart(draft, part)) return null;
  return switch (part) {
    DraftBox(:final id) => switch (draft) {
      FlowchartDraft() => draft.step(id)?.label,
      SequenceDraft() => draft.participant(id)?.label,
      _ => null,
    },
    DraftRow(:final index) => switch (draftRows(draft)[index]) {
      ArrowDraft(:final label) => label ?? '',
      MessageDraft(:final text) || NoteDraft(:final text) => text,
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
  return switch ((draft, part)) {
    (final FlowchartDraft chart, DraftBox(:final id)) => chart.updateStep(
      id,
      label: text,
    ),
    (final FlowchartDraft chart, DraftRow(:final index)) => chart.updateArrow(
      index,
      chart.arrows[index].copyWith(label: text),
    ),
    (final SequenceDraft sequence, DraftBox(:final id)) =>
      sequence.updateParticipant(id, label: text),
    (final SequenceDraft sequence, DraftRow(:final index)) =>
      sequence.updateItem(index, switch (sequence.items[index]) {
        final MessageDraft message => message.copyWith(text: text),
        final NoteDraft note => note.copyWith(text: text),
      }),
    (final PieDraft pie, DraftRow(:final index)) => pie.updateSlice(
      index,
      label: text,
    ),
    (final PieDraft pie, DraftTitle()) => pie.withTitle(text),
    _ => draft,
  };
}
