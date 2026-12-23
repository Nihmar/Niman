/// Writes a [SequenceDraft] as the body of a ```` ```mermaid ```` fence
/// (#1415).
library;

import 'package:niman/src/diagrams/builder/draft_text.dart';
import 'package:niman/src/diagrams/builder/sequence_box_draft.dart';
import 'package:niman/src/diagrams/builder/sequence_draft.dart';
import 'package:niman/src/diagrams/builder/sequence_item_draft.dart';
import 'package:niman/src/diagrams/builder/sequence_participant_draft.dart';
import 'package:niman/src/diagrams/sequence_parser.dart';

/// The body of a sequence fence for [draft]: `sequenceDiagram`, every
/// participant on a line of its own, inside its `box`, then the rows in
/// order, those of a block two spaces further in, with no line ending after
/// the last.
///
/// A participant is `participant A as Label`; one whose label is empty, or
/// is its id, is written without the `as`. Message and note text is written
/// after a colon, empty when there is none. A line kept as it was written
/// comes after its statement.
String writeSequence(SequenceDraft draft) {
  final lines = [...draft.preamble, 'sequenceDiagram'];
  void add(int depth, String text) => lines.add('${'  ' * depth}$text');
  for (final line in draft.kept) {
    add(1, line);
  }
  SequenceBoxDraft? open;
  void close() {
    if (open == null) return;
    add(1, 'end');
    for (final line in open!.keptAtEnd) {
      add(1, line);
    }
    open = null;
  }

  for (final participant in draft.participants) {
    if (participant.box != open?.id) {
      close();
      if (participant.box case final id?) {
        open = draft.box(id);
        add(1, _box(open!));
        for (final line in open!.kept) {
          add(2, line);
        }
      }
    }
    final depth = open == null ? 1 : 2;
    add(depth, _participant(participant));
    for (final line in participant.kept) {
      add(depth, line);
    }
  }
  close();

  final blocks = <BlockKind>[];
  for (final item in draft.items) {
    switch (item) {
      case BlockDraft(:final kind, :final label):
        add(
          blocks.length + 1,
          kind == BlockKind.rect
              ? _with(kind.keyword, label)
              : _with(kind.keyword, encodeDraftText(label)),
        );
        blocks.add(kind);
      case SectionDraft(:final label):
        add(blocks.length, _with(blocks.last.divider!, encodeDraftText(label)));
      case BlockEndDraft():
        blocks.removeLast();
        add(blocks.length + 1, 'end');
      case _:
        add(blocks.length + 1, _item(item));
    }
  }
  return lines.join('\n');
}

String _with(String keyword, String text) =>
    text.isEmpty ? keyword : '$keyword $text';

/// A title whose first word names a colour would be read as the box's, so a
/// box with no colour says that it has none.
String _box(SequenceBoxDraft box) {
  final title = encodeDraftText(box.title);
  final colour =
      box.colour ?? (readSequenceBox(title).color == null ? '' : 'transparent');
  return _with(_with('box', colour), title);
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
    '${item.from}${item.kind.arrow}${_mark(item)}${item.to}:'
        '${_text(item.text)}',
  NoteDraft() =>
    'Note ${item.placement.keyword} ${item.participants.join(',')}:'
        '${_text(item.text)}',
  ActivationDraft(:final participant, :final active) =>
    '${active ? 'activate' : 'deactivate'} $participant',
  AutonumberDraft(visible: false) => 'autonumber off',
  AutonumberDraft(:final start, :final step) => [
    'autonumber',
    ?start,
    ?step,
  ].join(' '),
  KeptLineDraft(:final text) => text,
  BlockDraft() ||
  SectionDraft() ||
  BlockEndDraft() => throw ArgumentError('a block is written by its rows'),
};

String _mark(MessageDraft message) => message.activates
    ? '+'
    : message.deactivates
    ? '-'
    : '';

/// A message's or note's text after its colon: a space, then the text; no
/// space when there is none.
String _text(String text) => text.isEmpty ? '' : ' ${encodeDraftText(text)}';
