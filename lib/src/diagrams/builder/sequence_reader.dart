/// Reads the body of a `sequenceDiagram` fence into a [SequenceDraft]
/// (#1415).
library;

import 'package:niman/src/diagrams/builder/draft_ids.dart';
import 'package:niman/src/diagrams/builder/draft_issue.dart';
import 'package:niman/src/diagrams/builder/draft_lines.dart';
import 'package:niman/src/diagrams/builder/draft_read.dart';
import 'package:niman/src/diagrams/builder/sequence_draft.dart';
import 'package:niman/src/diagrams/builder/sequence_item_draft.dart';
import 'package:niman/src/diagrams/builder/sequence_participant_draft.dart';
import 'package:niman/src/diagrams/mermaid_lines.dart';

/// A participant's name as the drawing parser reads one.
const String _name = r'[^\s:,;<>+]+';

/// `participant A`, `actor A as Alice`; `create` is read too, to be refused.
final RegExp _participant = RegExp(
  '^(create\\s+)?(participant|actor)\\s+($_name)'
  r'(?:\s+as\s+(.+))?$',
  caseSensitive: false,
);

/// A message, as the drawing parser reads it, with the activation mark.
final RegExp _message = RegExp(
  '^($_name?)\\s*'
  r'(<<-->>|<<->>|-->>|->>|-->|->|--x|-x|--\)|-\))\s*([+-]?)\s*'
  '($_name)\\s*(?::\\s*(.*))?\$',
);

/// A note.
final RegExp _note = RegExp(
  r'^note\s+(over|left of|right of)\s+'
  '($_name(?:\\s*,\\s*$_name)*)\\s*:\\s*(.*)\$',
  caseSensitive: false,
);

const Map<String, DraftIssue> _refused = {
  'end': DraftIssue.block,
  'loop': DraftIssue.block,
  'opt': DraftIssue.block,
  'alt': DraftIssue.block,
  'par': DraftIssue.block,
  'critical': DraftIssue.block,
  'break': DraftIssue.block,
  'else': DraftIssue.block,
  'and': DraftIssue.block,
  'option': DraftIssue.block,
  'rect': DraftIssue.group,
  'box': DraftIssue.group,
  'activate': DraftIssue.activation,
  'deactivate': DraftIssue.activation,
  'destroy': DraftIssue.activation,
  'autonumber': DraftIssue.autonumber,
  'title': DraftIssue.metadata,
  'acctitle': DraftIssue.metadata,
  'accdescr': DraftIssue.metadata,
  'link': DraftIssue.metadata,
  'links': DraftIssue.metadata,
  'properties': DraftIssue.metadata,
  'details': DraftIssue.metadata,
};

const Map<String, MessageKind> _kinds = {
  '->>': MessageKind.request,
  '-->>': MessageKind.reply,
  '->': MessageKind.line,
  '-->': MessageKind.dashedLine,
  '-x': MessageKind.cross,
  '--x': MessageKind.dashedCross,
  '-)': MessageKind.async,
  '--)': MessageKind.dashedAsync,
};

/// Reads [lines], the first being the `sequenceDiagram` header.
///
/// Throws a [DraftUnsupported] for what a [SequenceDraft] does not hold:
/// blocks, activations, `autonumber`, a participant declared twice, ids the
/// builder cannot write, notes on more than two participants.
SequenceDraft readSequence(List<BodyLine> lines) {
  final first = lines.first;
  if (first.text.toLowerCase() != 'sequencediagram') {
    throw DraftUnsupported(
      first.number,
      DraftIssue.unknownStatement,
      first.text,
    );
  }
  final reader = _SequenceReader();
  lines.skip(1).forEach(reader.line);
  return reader.draft;
}

final class _SequenceReader {
  final List<SequenceParticipantDraft> _participants = [];
  final Set<String> _declared = {};
  final List<SequenceItemDraft> _items = [];

  SequenceDraft get draft => SequenceDraft(
    participants: List.unmodifiable(_participants),
    items: List.unmodifiable(_items),
  );

  void line(BodyLine line) {
    final text = line.text;
    final issue = _refused[mermaidFirstWord(text).toLowerCase()];
    if (issue != null) throw DraftUnsupported(line.number, issue, text);
    final declaration = _participant.firstMatch(text);
    if (declaration != null) return _declare(line, declaration);
    final note = _note.firstMatch(text);
    if (note != null) return _noteOf(line, note);
    final message = _message.firstMatch(text);
    if (message != null) return _messageOf(line, message);
    throw DraftUnsupported(line.number, DraftIssue.unknownStatement, text);
  }

  void _declare(BodyLine line, RegExpMatch match) {
    if (match.group(1) != null) {
      throw DraftUnsupported(
        line.number,
        DraftIssue.unknownStatement,
        line.text,
      );
    }
    final id = _id(line, match.group(3)!);
    if (!_declared.add(id)) {
      throw DraftUnsupported(
        line.number,
        DraftIssue.repeatedDefinition,
        line.text,
      );
    }
    final alias = match.group(4);
    final declared = SequenceParticipantDraft(
      id: id,
      label: alias == null ? '' : decodeMermaidEntities(alias.trim()),
      kind: match.group(2)!.toLowerCase() == 'actor'
          ? ParticipantKind.actor
          : ParticipantKind.participant,
    );
    final at = _participants.indexWhere((p) => p.id == id);
    if (at < 0) {
      _participants.add(declared);
    } else {
      _participants[at] = declared;
    }
  }

  void _messageOf(BodyLine line, RegExpMatch match) {
    final arrow = match.group(2)!;
    if (arrow.startsWith('<<')) {
      throw DraftUnsupported(line.number, DraftIssue.messageArrow, line.text);
    }
    if (match.group(3)!.isNotEmpty) {
      throw DraftUnsupported(line.number, DraftIssue.activation, line.text);
    }
    final from = _id(line, match.group(1)!);
    final to = _id(line, match.group(4)!);
    _ensure(from);
    _ensure(to);
    _items.add(
      MessageDraft(
        from: from,
        to: to,
        text: decodeMermaidEntities((match.group(5) ?? '').trim()),
        kind: _kinds[arrow]!,
      ),
    );
  }

  void _noteOf(BodyLine line, RegExpMatch match) {
    final placement = switch (match.group(1)!.toLowerCase()) {
      'over' => NotePlacement.over,
      'left of' => NotePlacement.leftOf,
      _ => NotePlacement.rightOf,
    };
    final ids = [
      for (final id in match.group(2)!.split(',')) _id(line, id.trim()),
    ];
    if (ids.length > (placement == NotePlacement.over ? 2 : 1)) {
      throw DraftUnsupported(line.number, DraftIssue.notePlacement, line.text);
    }
    ids.forEach(_ensure);
    _items.add(
      NoteDraft(
        placement: placement,
        participants: List.unmodifiable(ids),
        text: decodeMermaidEntities(match.group(3)!.trim()),
      ),
    );
  }

  String _id(BodyLine line, String id) {
    if (!isSequenceId(id)) {
      throw DraftUnsupported(line.number, DraftIssue.identifier, id);
    }
    return id;
  }

  void _ensure(String id) {
    if (_participants.any((p) => p.id == id)) return;
    _participants.add(SequenceParticipantDraft(id: id));
  }
}
