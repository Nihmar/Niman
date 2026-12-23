/// The parser behind a `sequenceDiagram` Mermaid fence (#530).
///
/// Like the flowchart parser it reports a syntax error as a
/// [MermaidParseException] naming the line, never a silent mis-draw. What
/// a sequence draws is read — participants and their boxes, messages and
/// their numbers, notes, activations, the frames of `loop`, `alt`, `opt`,
/// `par`, `critical` and `break`, the shade of a `rect` — and what it only
/// says about itself (a title, links, `destroy`) is stepped over.
library;

import 'package:niman/src/diagrams/css_color.dart';
import 'package:niman/src/diagrams/mermaid_error.dart';
import 'package:niman/src/diagrams/mermaid_lines.dart';
import 'package:niman/src/diagrams/sequence_comment.dart';
import 'package:niman/src/diagrams/sequence_model.dart';

/// Parses a sequence body (the fence's content, header included).
SequenceDiagram parseSequence(String source) => _SequenceParser(source).parse();

/// A participant's name: anything but spaces and the characters a message
/// or a note uses round it. A `-` may be part of it (`web-server`).
const String _name = r'[^\s:,;<>+]+';

/// A participant declaration, `create` or not, with its alias.
final RegExp _participant = RegExp(
  '^(?:create\\s+)?(participant|actor)\\s+($_name)'
  r'(?:\s+as\s+(.+))?$',
  caseSensitive: false,
);

/// A message: sender, arrow, an activation mark, receiver, text. The
/// sender is the shortest name before an arrow, as Mermaid reads it, so
/// `A-->>B` is from A and `web-server->>db` from `web-server`.
final RegExp _message = RegExp(
  '^($_name?)\\s*'
  r'(<<-->>|<<->>|-->>|->>|-->|->|--x|-x|--\)|-\))\s*([+-]?)\s*'
  '($_name)\\s*(?::\\s*(.*))?\$',
);

/// `Note over A`, `Note left of A: text`, `Note right of A,B: text`.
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

/// The colour a `box` may start with: a function, a `#` and its digits, or
/// a word, which ends where its letters do.
final RegExp _boxColor = RegExp(
  r'^((?:rgb|hsl)a?\s*\([^)]*\)|#[0-9a-f]+(?!\S)|\w+)(.*)$',
  caseSensitive: false,
);

/// The words that are a colour in CSS and none of their own: another
/// Mermaid, asking its browser, takes them for the box's.
final Set<String> _systemColors =
    'accentcolor accentcolortext activeborder activecaption activetext '
            'appworkspace background buttonborder buttonface buttonhighlight '
            'buttonshadow buttontext canvas canvastext captiontext '
            'currentcolor field fieldtext graytext highlight highlighttext '
            'inactiveborder inactivecaption inactivecaptiontext infobackground '
            'infotext inherit initial linktext mark marktext menu menutext '
            'revert scrollbar selecteditem selecteditemtext threeddarkshadow '
            'threedface threedhighlight threedlightshadow threedshadow unset '
            'visitedtext window windowframe windowtext'
        .split(' ')
        .toSet();

/// `link A: …` and the like, with the participant they are about.
final RegExp _linked = RegExp(
  '^(?:links?|properties|details)\\s+($_name)\\s*:',
  caseSensitive: false,
);

/// The participant [line] gives a link or a property, or null when it is no
/// such statement.
String? sequenceLinkedId(String line) => _linked.firstMatch(line)?.group(1);

final RegExp _colorCall = RegExp(r'^(?:rgb|hsl)a?\s*\(', caseSensitive: false);

/// What the text after `box` says: a colour, when it starts with one, and a
/// title.
({String? color, String title}) readSequenceBox(String text) {
  final match = _boxColor.firstMatch(text);
  final first = match?.group(1);
  final word = first?.toLowerCase();
  if (first == null ||
      word == 'none' ||
      !(first.contains(_colorCall) ||
          _systemColors.contains(word) ||
          parseCssColor(first) != null)) {
    return (color: null, title: text);
  }
  return (color: first, title: match!.group(2)?.trim() ?? '');
}

/// The block openers and the frame they draw.
const Map<String, SequenceBlockKind> _openers = {
  'loop': SequenceBlockKind.loop,
  'opt': SequenceBlockKind.opt,
  'alt': SequenceBlockKind.alt,
  'par': SequenceBlockKind.par,
  'critical': SequenceBlockKind.critical,
  'break': SequenceBlockKind.breakOut,
};

/// The words that split a block into sections: `alt … else`, `par … and`,
/// `critical … option`.
const Set<String> _splitters = {'else', 'and', 'option'};

/// The blocks that draw no frame: a shade behind what it holds, and a box
/// round the participants declared in it.
const Set<String> _groups = {'rect', 'box'};

/// The words whose line carries nothing to draw.
const Set<String> _ignored = {
  'title',
  'acctitle',
  'accdescr',
  'link',
  'links',
  'properties',
  'details',
  'destroy',
};

/// One section of an open block: the text after its opener or splitter,
/// and what it holds so far.
typedef _OpenSection = ({String label, List<SequenceItem> items});

/// An open block: the word that opened it, its frame (none for a group), the
/// line it opened on, and its sections.
typedef _OpenBlock = ({
  String word,
  SequenceBlockKind? kind,
  int line,
  List<_OpenSection> sections,
});

/// Parses one sequence diagram.
final class _SequenceParser {
  new(this.source);

  final String source;
  final List<SequenceParticipant> _participants = [];
  final Map<String, int> _byId = {};
  final List<SequenceItem> _items = [];
  final List<_OpenBlock> _stack = [];
  final List<SequenceBox> _boxes = [];
  final List<String> _skipped = [];
  final List<String> _unmet = [];

  /// Which of [_boxes] is open, or null.
  int? _box;

  /// Runs the parse.
  SequenceDiagram parse() {
    final lines = source.split('\n');
    var sawHeader = false;
    for (var index = mermaidBodyStart(lines); index < lines.length; index++) {
      final line = stripSequenceComment(lines[index]).trim();
      if (line.isEmpty) continue;
      if (!sawHeader) {
        if (_firstWord(line).toLowerCase() != 'sequencediagram') {
          throw MermaidParseException(index + 1, 'expected "sequenceDiagram"');
        }
        sawHeader = true;
        continue;
      }
      _line(line, index + 1);
    }
    if (!sawHeader) {
      throw const MermaidParseException(1, 'expected "sequenceDiagram"');
    }
    if (_stack.isNotEmpty) {
      throw MermaidParseException(_stack.last.line, 'missing "end"');
    }
    if (_participants.isEmpty) {
      throw const MermaidParseException(1, 'a sequence needs a participant');
    }
    return SequenceDiagram(
      participants: List.unmodifiable(_participants),
      items: List.unmodifiable(_items),
      boxes: List.unmodifiable(_boxes),
      skipped: List.unmodifiable(_skipped),
      unmet: List.unmodifiable(_unmet),
    );
  }

  void _line(String line, int number) {
    final word = _firstWord(line).toLowerCase();
    if (word == 'end') return _close(number);
    if (_ignored.contains(word) || word == 'create') _skipped.add(line);
    if (sequenceLinkedId(line) case final id? when !_byId.containsKey(id)) {
      _unmet.add('${_participants.length} $line');
    }
    if (_ignored.contains(word)) return;
    final declaration = _participant.firstMatch(line);
    if (declaration != null) {
      return _declare(
        declaration.group(2)!,
        declaration.group(3)?.trim(),
        isActor: declaration.group(1)!.toLowerCase() == 'actor',
      );
    }
    if (word == 'activate' || word == 'deactivate') return _activate(line);
    if (word == 'autonumber') return _number(line);
    final opener = _openers[word];
    if (opener != null || _groups.contains(word)) {
      final label = line.substring(word.length).trim();
      if (word == 'box') _openBox(label);
      _stack.add((
        word: word,
        kind: opener,
        line: number,
        sections: [(label: label, items: <SequenceItem>[])],
      ));
      return;
    }
    if (_splitters.contains(word)) {
      if (_stack.isEmpty || _stack.last.kind == null) {
        throw MermaidParseException(number, 'unexpected "$word"');
      }
      _stack.last.sections.add((
        label: line.substring(word.length).trim(),
        items: <SequenceItem>[],
      ));
      return;
    }
    final note = _note.firstMatch(line);
    if (note != null) return _noteItem(note);
    final message = _message.firstMatch(line);
    if (message != null) return _messageItem(message);
    throw MermaidParseException(
      number,
      'expected a message ("A->>B: text"), a note or a block, found "$line"',
    );
  }

  void _openBox(String text) {
    final (:color, :title) = readSequenceBox(text);
    _box = _boxes.length;
    _boxes.add(
      SequenceBox(
        title: decodeMermaidEntities(title),
        colorText: color,
        color: color == null ? null : parseCssColor(color),
      ),
    );
  }

  /// An `activate` of nobody is nothing to draw.
  void _activate(String line) {
    final match = _activation.firstMatch(line);
    if (match == null) {
      _skipped.add(line);
      return;
    }
    _current.add(
      SequenceActivation(
        participant: match.group(2)!,
        active: match.group(1)!.toLowerCase() == 'activate',
      ),
    );
  }

  /// What follows `autonumber` and is no number leaves it at its own.
  void _number(String line) {
    final match = _numbering.firstMatch(line);
    if (match == null) _skipped.add(line);
    _current.add(
      SequenceNumbering(
        start: int.tryParse(match?.group(2) ?? ''),
        step: int.tryParse(match?.group(3) ?? ''),
        visible: match?.group(1) == null,
      ),
    );
  }

  void _messageItem(RegExpMatch match) {
    final from = match.group(1)!;
    final to = match.group(4)!;
    final operator = match.group(2)!;
    final mark = match.group(3)!;
    _ensure(from);
    _ensure(to);
    _current.add(
      SequenceMessage(
        from: from,
        to: to,
        text: decodeMermaidEntities((match.group(5) ?? '').trim()),
        activates: mark == '+',
        deactivates: mark == '-',
        dashed: operator.contains('--'),
        twoWay: operator.startsWith('<<'),
        arrow: operator.endsWith('>>')
            ? SequenceArrow.filled
            : operator.endsWith('x')
            ? SequenceArrow.cross
            : operator.endsWith(')')
            ? SequenceArrow.open
            : SequenceArrow.none,
      ),
    );
  }

  void _noteItem(RegExpMatch match) {
    final ids = [for (final id in match.group(2)!.split(',')) id.trim()]
      ..forEach(_ensure);
    _current.add(
      SequenceNote(
        placement: switch (match.group(1)!.toLowerCase()) {
          'over' => SequenceNotePlacement.over,
          'left of' => SequenceNotePlacement.leftOf,
          _ => SequenceNotePlacement.rightOf,
        },
        participants: ids,
        text: decodeMermaidEntities(match.group(3)!.trim()),
      ),
    );
  }

  void _close(int number) {
    if (_stack.isEmpty) {
      throw MermaidParseException(number, 'unexpected "end"');
    }
    final open = _stack.removeLast();
    final kind = open.kind;
    if (kind == null) {
      final (:label, :items) = open.sections.single;
      if (open.word == 'rect') {
        _current.add(
          SequenceShade(
            colorText: label,
            color: parseCssColor(label),
            items: List.unmodifiable(items),
          ),
        );
      } else {
        // A box is the participants': what else it held is read as if it
        // were not there.
        _box = null;
        _current.addAll(items);
      }
      return;
    }
    _current.add(
      SequenceBlock(
        kind: kind,
        sections: [
          for (final section in open.sections)
            SequenceSection(
              label: decodeMermaidEntities(section.label),
              items: List.unmodifiable(section.items),
            ),
        ],
      ),
    );
  }

  /// The list new items land in: the open section, or the top level.
  List<SequenceItem> get _current =>
      _stack.isEmpty ? _items : _stack.last.sections.last.items;

  /// Names participant [id], in the order it first appears.
  void _ensure(String id) {
    if (_byId.containsKey(id)) return;
    _byId[id] = _participants.length;
    _participants.add(
      SequenceParticipant(id: id, label: decodeMermaidEntities(id)),
    );
  }

  /// Declares participant [id], with the [alias] drawn in its box.
  void _declare(String id, String? alias, {required bool isActor}) {
    _ensure(id);
    final at = _byId[id]!;
    final before = _participants[at];
    _participants[at] = SequenceParticipant(
      id: id,
      label: alias == null || alias.isEmpty
          ? before.label
          : decodeMermaidEntities(alias),
      isActor: isActor,
      box: before.box ?? _box,
    );
  }

  static String _firstWord(String line) =>
      RegExp('^[A-Za-z_][A-Za-z0-9_-]*').firstMatch(line)?.group(0) ?? '';
}
