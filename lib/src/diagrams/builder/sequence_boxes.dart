/// How a sequence draft's participants are added, moved and taken out, and
/// the boxes round them (#1584).
library;

import 'package:niman/src/diagrams/builder/draft_lists.dart';
import 'package:niman/src/diagrams/builder/sequence_box_draft.dart';
import 'package:niman/src/diagrams/builder/sequence_draft.dart';
import 'package:niman/src/diagrams/builder/sequence_item_draft.dart';
import 'package:niman/src/diagrams/builder/sequence_participant_draft.dart';
import 'package:niman/src/diagrams/builder/sequence_rows.dart';
import 'package:niman/src/diagrams/sequence_parser.dart';

/// The edits of a sequence's participants and their boxes.
///
/// Mermaid writes a box as a block of declarations, so those in one box
/// stand side by side: each edit here keeps them so, and takes out a box
/// left with nobody.
extension SequenceBoxes on SequenceDraft {
  /// This sequence with a participant added at the end, given the next free
  /// id.
  SequenceDraft addParticipant({
    String label = '',
    ParticipantKind kind = ParticipantKind.participant,
  }) => copyWith(
    participants: [
      ...participants,
      SequenceParticipantDraft(id: freshId, label: label, kind: kind),
    ],
  );

  /// This sequence with a new participant to the right of [from], in its
  /// box, and a message from [from] to it: the `+` of a participant.
  SequenceDraft addParticipantAfter(String from) {
    final id = freshId;
    return copyWith(
      participants: [
        for (final p in participants) ...[
          p,
          if (p.id == from) SequenceParticipantDraft(id: id, box: p.box),
        ],
      ],
      items: [
        ...items,
        MessageDraft(from: from, to: id),
      ],
    );
  }

  /// This sequence without participant [id], the rows that name it, and
  /// their box when nobody else is in it. The lines kept after it stay where
  /// they were, but for its links: another Mermaid would add it again.
  SequenceDraft removeParticipant(String id) => _withoutLinks(id)._without(id);

  SequenceDraft _withoutLinks(String id) {
    List<String> left(List<String> kept) {
      bool isLink(String line) => sequenceLinkedId(line) == id;
      return kept.any(isLink)
          ? List.unmodifiable(kept.where((line) => !isLink(line)))
          : kept;
    }

    return copyWith(
      kept: left(kept),
      participants: [
        for (final p in participants)
          if (p.kept.isEmpty) p else p.copyWith(kept: left(p.kept)),
      ],
      boxes: [
        for (final box in boxes)
          box.copyWith(kept: left(box.kept), keptAtEnd: left(box.keptAtEnd)),
      ],
    );
  }

  SequenceDraft _without(String id) {
    final rows = {
      for (final (i, item) in items.indexed)
        if (item.participantIds.contains(id) ||
            (item is KeptLineDraft && sequenceLinkedId(item.text) == id))
          i,
    };
    final at = participants.indexWhere((p) => p.id == id);
    final gone = participants[at];
    final box = _isAlone(at) ? this.box(gone.box!) : null;
    return withoutRows(rows)
        ._keepingBefore(at, [...?box?.kept, ...gone.kept, ...?box?.keptAtEnd])
        ._withoutParticipants({id});
  }

  /// This sequence without box [id]; those in it stay.
  SequenceDraft removeBox(String id) {
    final box = this.box(id)!;
    final first = participants.indexWhere((p) => p.box == id);
    final last = participants.lastIndexWhere((p) => p.box == id);
    final kept = _keepingOutside(first, box.kept);
    return kept.copyWith(
      participants: [
        for (final (i, p) in kept.participants.indexed)
          if (p.box != id)
            p
          else if (i == last && box.keptAtEnd.isNotEmpty)
            p.inBox(null).copyWith(kept: [...p.kept, ...box.keptAtEnd])
          else
            p.inBox(null),
      ],
      boxes: [
        for (final box in boxes)
          if (box.id != id) box,
      ],
    );
  }

  /// This sequence with [lines] kept after what is written before the
  /// participant at [index].
  SequenceDraft _keepingBefore(int index, List<String> lines) {
    final own = participants[index].box;
    final first = participants.indexWhere((p) => p.box == own);
    if (own == null || _isAlone(index)) return _keepingOutside(index, lines);
    if (lines.isEmpty) return this;
    if (first < index) return _keepingAfter(index - 1, lines);
    return _withBox(own, (box) => box.copyWith(kept: [...box.kept, ...lines]));
  }

  /// The same, before the box that starts with that participant.
  SequenceDraft _keepingOutside(int index, List<String> lines) {
    if (lines.isEmpty) return this;
    if (index == 0) return copyWith(kept: [...kept, ...lines]);
    final before = participants[index - 1].box;
    if (before == null) return _keepingAfter(index - 1, lines);
    return _withBox(
      before,
      (box) => box.copyWith(keptAtEnd: [...box.keptAtEnd, ...lines]),
    );
  }

  /// Whether the participant at [index] is the only one in a box.
  bool _isAlone(int index) {
    final own = participants[index].box;
    return own != null && participants.where((p) => p.box == own).length == 1;
  }

  SequenceDraft _keepingAfter(int index, List<String> lines) {
    final p = participants[index];
    return copyWith(
      participants: [...participants]
        ..[index] = p.copyWith(kept: [...p.kept, ...lines]),
    );
  }

  SequenceDraft _withBox(
    String id,
    SequenceBoxDraft Function(SequenceBoxDraft) change,
  ) => copyWith(
    boxes: [
      for (final box in boxes)
        if (box.id == id) change(box) else box,
    ],
  );

  SequenceDraft _withoutParticipants(Set<String> ids) {
    final left = [
      for (final p in participants)
        if (!ids.contains(p.id)) p,
    ];
    final used = {for (final p in left) p.box};
    return copyWith(
      participants: left,
      boxes: [
        for (final box in boxes)
          if (used.contains(box.id)) box,
      ],
    );
  }

  /// This sequence with the participant at [from] moved to index [to] of the
  /// list it ends up in.
  ///
  /// Among those of a box it joins it, and away from its own it leaves it;
  /// one alone in a box takes the box along, past any other.
  SequenceDraft moveParticipant(int from, int to) {
    final own = participants[from].box;
    final alone = _isAlone(from);
    var at = to;
    var moved = moveInList(participants, from, to);
    String? boxAt(int index) =>
        index < 0 || index >= moved.length ? null : moved[index].box;
    String? around(int index) {
      final before = boxAt(index - 1);
      return before == boxAt(index + 1) ? before : null;
    }

    if (alone) {
      while (around(at) != null) {
        moved = moveInList(moved, at, to < from ? --at : ++at);
      }
      return copyWith(participants: moved);
    }
    final box =
        around(at) ??
        (own != null && (boxAt(at - 1) == own || boxAt(at + 1) == own)
            ? own
            : null);
    if (box != own) moved[at] = moved[at].inBox(box);
    return copyWith(participants: moved);
  }

  /// This sequence with a new box round participant [id], out of the one it
  /// was in, and the box's id.
  (SequenceDraft, String) boxParticipant(String id, {String? colour}) {
    final next = withParticipantIn(id, null);
    var n = 1;
    while (next.box('box $n') != null) {
      n++;
    }
    final box = 'box $n';
    return (
      next.copyWith(
        participants: [
          for (final p in next.participants)
            if (p.id == id) p.inBox(box) else p,
        ],
        boxes: [
          ...next.boxes,
          SequenceBoxDraft(id: box, colour: colour),
        ],
      ),
      box,
    );
  }

  /// This sequence with participant [id] in the box [box], beside those in
  /// it, or in none, just after those of the one it leaves.
  SequenceDraft withParticipantIn(String id, String? box) {
    final from = participants.indexWhere((p) => p.id == id);
    final own = participants[from];
    if (own.box == box) return this;
    final beside = box ?? own.box;
    final others = [...participants]..removeAt(from);
    final last = others.lastIndexWhere((p) => p.box == beside);
    final left = _keepingBox(from);
    final joined = [...left.participants]..removeAt(from);
    final at = last < 0 ? from : last + 1;
    joined.insert(at, left.participants[from].inBox(box));
    return left.copyWith(participants: joined)._withoutParticipants({});
  }

  /// This sequence, with what is kept of a box that is about to lose its
  /// only participant, the one at [index], kept by the participant.
  SequenceDraft _keepingBox(int index) {
    if (!_isAlone(index)) return this;
    final box = this.box(participants[index].box!)!;
    return _keepingAfter(index, [...box.kept, ...box.keptAtEnd]);
  }

  /// This sequence with box [id] given [title].
  SequenceDraft renameBox(String id, String title) =>
      _withBox(id, (box) => box.copyWith(title: title));

  /// This sequence with box [id] in [colour], or in none.
  SequenceDraft colourBox(String id, String? colour) =>
      _withBox(id, (box) => box.coloured(colour));
}
