/// Writes a [SequenceDraft] as the body of a ```` ```mermaid ```` fence
/// (#1415).
library;

import 'package:niman/src/diagrams/builder/draft_text.dart';
import 'package:niman/src/diagrams/builder/sequence_draft.dart';
import 'package:niman/src/diagrams/builder/sequence_item_draft.dart';
import 'package:niman/src/diagrams/builder/sequence_participant_draft.dart';

/// The body of a sequence fence for [draft]: `sequenceDiagram`, every
/// participant on a line of its own, then the messages and notes in order,
/// indented two spaces, with no line ending after the last.
///
/// A participant is `participant A as Label`; one whose label is empty, or
/// is its id, is written without the `as`. Message and note text is written
/// after a colon, empty when there is none.
String writeSequence(SequenceDraft draft) {
  final lines = ['sequenceDiagram'];
  for (final participant in draft.participants) {
    lines.add('  ${_participant(participant)}');
  }
  for (final item in draft.items) {
    lines.add('  ${_item(item)}');
  }
  return lines.join('\n');
}

String _participant(SequenceParticipantDraft participant) {
  final keyword = participant.kind == ParticipantKind.actor
      ? 'actor'
      : 'participant';
  if (participant.shownLabel == participant.id) {
    return '$keyword ${participant.id}';
  }
  return '$keyword ${participant.id} as '
      '${encodeDraftText(participant.label)}';
}

String _item(SequenceItemDraft item) => switch (item) {
  MessageDraft() =>
    '${item.from}${item.kind.arrow}${item.to}:${_text(item.text)}',
  NoteDraft() =>
    'Note ${item.placement.keyword} ${item.participants.join(',')}:'
        '${_text(item.text)}',
};

/// A message's or note's text after its colon: a space, then the text; no
/// space when there is none.
String _text(String text) => text.isEmpty ? '' : ' ${encodeDraftText(text)}';
