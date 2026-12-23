/// Reads the body of a `sequenceDiagram` fence into a [SequenceDraft]
/// (#1415).
library;

import 'package:niman/src/diagrams/builder/draft_ids.dart';
import 'package:niman/src/diagrams/builder/draft_issue.dart';
import 'package:niman/src/diagrams/builder/draft_lines.dart';
import 'package:niman/src/diagrams/builder/draft_read.dart';
import 'package:niman/src/diagrams/builder/sequence_box_draft.dart';
import 'package:niman/src/diagrams/builder/sequence_draft.dart';
import 'package:niman/src/diagrams/builder/sequence_item_draft.dart';
import 'package:niman/src/diagrams/builder/sequence_participant_draft.dart';
import 'package:niman/src/diagrams/mermaid_lines.dart';
import 'package:niman/src/diagrams/sequence_parser.dart';

/// A participant's name as the drawing parser reads one.
const String _name = r'[^\s:,;<>+]+';

/// `participant A`, `actor A as Alice`.
final RegExp _participant = RegExp(
  '^(participant|actor)\\s+($_name)'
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

/// `activate A`, `deactivate A`.
final RegExp _activation = RegExp(
  '^(activate|deactivate)\\s+($_name)\$',
  caseSensitive: false,
);

/// `autonumber`, `autonumber 10`, `autonumber 10 5`, `autonumber off`.
final RegExp _numbering = RegExp(
  r'^autonumber(?:\s+(?:(off)|(\d{1,9})(?:\s+(\d{1,9}))?))?$',
  caseSensitive: false,
);

/// The words whose line says something of the diagram that is not drawn: it
/// is kept as it is written.
const Set<String> _keptWords = {
  'title',
  'acctitle',
  'accdescr',
  'link',
  'links',
  'properties',
  'details',
};

final Map<String, BlockKind> _openers = {
  for (final kind in BlockKind.values) kind.keyword: kind,
};

final Set<String> _dividers = {
  for (final kind in BlockKind.values) ?kind.divider,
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

/// Reads [lines], the first of which, past those kept, is the
/// `sequenceDiagram` header.
///
/// A comment, a directive, a front matter, a link, a title and an
/// accessibility text are kept as written, after the statement they follow.
/// Throws a [DraftUnsupported] for what a [SequenceDraft] does not hold: a
/// participant created or destroyed on the way, a box that holds anything
/// but its own participants, ids the builder cannot write, notes on more
/// than two participants.
SequenceDraft readSequence(List<BodyLine> lines) {
  final reader = _SequenceReader();
  lines.forEach(reader.line);
  return reader.draft;
}

final class _SequenceReader {
  bool _sawHeader = false;
  final List<SequenceParticipantDraft> _participants = [];
  final Map<String, SequenceParticipantDraft> _declared = {};
  final List<SequenceItemDraft> _items = [];
  final List<SequenceBoxDraft> _boxes = [];

  /// The blocks open, and whether a box is.
  final List<BlockKind> _open = [];
  bool _inBox = false;
  final List<String> _preamble = [];
  final List<String> _header = [];

  /// Keeps a line after the statement read last.
  late void Function(String line) _keep = _preamble.add;

  SequenceDraft get draft => const SequenceDraft().copyWith(
    preamble: _preamble,
    kept: _header,
    participants: _participants,
    boxes: _boxes,
    items: [
      for (final item in _items)
        // Of nobody the diagram has, it is a line like any other.
        if (item is ActivationDraft && !_isKnown(item.participant))
          KeptLineDraft(
            '${item.active ? 'activate' : 'deactivate'} ${item.participant}',
          )
        else
          item,
    ],
  );

  bool _isKnown(String id) => _participants.any((p) => p.id == id);

  void line(BodyLine line) {
    final text = line.text;
    if (line.kept) return _keep(text);
    if (!_sawHeader) return _headerLine(line);
    final word = mermaidFirstWord(text).toLowerCase();
    if (word == 'end') return _close(line);
    if (_keptWords.contains(word)) {
      // Another Mermaid adds who it names there, with no way to say so.
      if (sequenceLinkedId(text) case final id? when !_isKnown(id)) {
        throw DraftUnsupported(line.number, DraftIssue.notEquivalent, text);
      }
      return _keep(text);
    }
    if (word == 'create' || word == 'destroy') {
      throw DraftUnsupported(line.number, DraftIssue.lifeline, text);
    }
    final declaration = _participant.firstMatch(text);
    if (declaration != null) return _declare(line, declaration);
    if (word == 'box') return _openBox(line);
    if (_inBox) throw DraftUnsupported(line.number, DraftIssue.group, text);
    _row(line, word);
  }

  void _headerLine(BodyLine line) {
    if (line.text.toLowerCase() != 'sequencediagram') {
      throw DraftUnsupported(
        line.number,
        DraftIssue.unknownStatement,
        line.text,
      );
    }
    _sawHeader = true;
    _keep = _header.add;
  }

  void _add(SequenceItemDraft item) {
    _items.add(item);
    _keep = (line) => _items.add(KeptLineDraft(line));
  }

  void _row(BodyLine line, String word) {
    final text = line.text;
    String rest() => text.substring(word.length).trim();
    if (word == 'activate' || word == 'deactivate') {
      final match = _activation.firstMatch(text);
      // What names nobody draws nothing.
      if (match == null) return _keep(text);
      return _add(
        ActivationDraft(_id(line, match.group(2)!), active: word == 'activate'),
      );
    }
    if (word == 'autonumber') {
      final match = _numbering.firstMatch(text);
      // It numbers the messages after it all the same.
      if (match == null) return _add(KeptLineDraft(text));
      return _add(
        AutonumberDraft(
          start: int.tryParse(match.group(2) ?? ''),
          step: int.tryParse(match.group(3) ?? ''),
          visible: match.group(1) == null,
        ),
      );
    }
    if (_openers[word] case final kind?) {
      _open.add(kind);
      return _add(
        BlockDraft(
          kind: kind,
          label: kind == BlockKind.rect
              ? rest()
              : decodeMermaidEntities(rest()),
        ),
      );
    }
    if (_dividers.contains(word)) {
      if (_open.isEmpty || _open.last.divider != word) {
        throw DraftUnsupported(line.number, DraftIssue.block, text);
      }
      return _add(SectionDraft(decodeMermaidEntities(rest())));
    }
    final note = _note.firstMatch(text);
    if (note != null) return _noteOf(line, note);
    final message = _message.firstMatch(text);
    if (message != null) return _messageOf(line, message);
    throw DraftUnsupported(line.number, DraftIssue.unknownStatement, text);
  }

  // -- boxes and participants --------------------------------------------

  void _openBox(BodyLine line) {
    if (_inBox || _open.isNotEmpty) {
      throw DraftUnsupported(line.number, DraftIssue.group, line.text);
    }
    final (:color, :title) = readSequenceBox(
      line.text.substring('box'.length).trim(),
    );
    _inBox = true;
    final at = _boxes.length;
    _boxes.add(
      SequenceBoxDraft(
        id: 'box ${at + 1}',
        title: decodeMermaidEntities(title),
        colour: color?.toLowerCase() == 'transparent' ? null : color,
      ),
    );
    _keep = (line) {
      final box = _boxes[at];
      _boxes[at] = box.copyWith(kept: List.unmodifiable([...box.kept, line]));
    };
  }

  void _close(BodyLine line) {
    if (!_inBox) {
      if (_open.isEmpty) {
        throw DraftUnsupported(line.number, DraftIssue.block, line.text);
      }
      _open.removeLast();
      return _add(const BlockEndDraft());
    }
    _inBox = false;
    final at = _boxes.length - 1;
    // Its participants have to stand side by side to be written in it.
    final own = [
      for (final (i, p) in _participants.indexed)
        if (p.box == _boxes[at].id) i,
    ];
    if (own.isEmpty || own.last - own.first != own.length - 1) {
      throw DraftUnsupported(line.number, DraftIssue.group, line.text);
    }
    _keep = (line) {
      final box = _boxes[at];
      _boxes[at] = box.copyWith(
        keptAtEnd: List.unmodifiable([...box.keptAtEnd, line]),
      );
    };
  }

  void _declare(BodyLine line, RegExpMatch match) {
    final id = _id(line, match.group(2)!);
    final alias = match.group(3);
    final before = _participants.indexWhere((p) => p.id == id);
    final declared = SequenceParticipantDraft(
      id: id,
      label: alias == null ? '' : decodeMermaidEntities(alias.trim()),
      kind: match.group(1)!.toLowerCase() == 'actor'
          ? ParticipantKind.actor
          : ParticipantKind.participant,
      box: _inBox ? _boxes.last.id : null,
      kept: before < 0 ? const [] : _participants[before].kept,
    );
    if (_declared[id] case final other? when other != declared) {
      throw DraftUnsupported(
        line.number,
        DraftIssue.repeatedDefinition,
        line.text,
      );
    }
    _declared[id] = declared;
    if (before < 0) {
      _participants.add(declared);
    } else {
      _participants[before] = declared;
    }
    final at = before < 0 ? _participants.length - 1 : before;
    _keep = (line) {
      final p = _participants[at];
      _participants[at] = _declared[id] = p.copyWith(
        kept: List.unmodifiable([...p.kept, line]),
      );
    };
  }

  void _ensure(String id) {
    if (!_isKnown(id)) _participants.add(SequenceParticipantDraft(id: id));
  }

  // -- messages and notes ------------------------------------------------

  void _messageOf(BodyLine line, RegExpMatch match) {
    final arrow = match.group(2)!;
    if (arrow.startsWith('<<')) {
      throw DraftUnsupported(line.number, DraftIssue.messageArrow, line.text);
    }
    final from = _id(line, match.group(1)!);
    final to = _id(line, match.group(4)!);
    _ensure(from);
    _ensure(to);
    _add(
      MessageDraft(
        from: from,
        to: to,
        text: decodeMermaidEntities((match.group(5) ?? '').trim()),
        kind: _kinds[arrow]!,
        activates: match.group(3) == '+',
        deactivates: match.group(3) == '-',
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
    _add(
      NoteDraft(
        placement: placement,
        participants: List.unmodifiable(ids),
        text: decodeMermaidEntities(match.group(3)!.trim()),
      ),
    );
  }

  String _id(BodyLine line, String id) {
    if (!isSequenceId(id) && !_readsBack(id)) {
      throw DraftUnsupported(line.number, DraftIssue.identifier, id);
    }
    return id;
  }

  /// Whether [id], one with a dash (`web-server`), is read again as it is
  /// from every statement the builder may write it in.
  static bool _readsBack(String id) =>
      RegExp(r'^[A-Za-z][\w-]*$').hasMatch(id) &&
      !reservedSequenceIds.contains(id.toLowerCase()) &&
      _kinds.keys.every((arrow) {
        final match = _message.firstMatch('$id$arrow$id:');
        return match?.group(1) == id &&
            match?.group(2) == arrow &&
            match?.group(4) == id;
      });
}
