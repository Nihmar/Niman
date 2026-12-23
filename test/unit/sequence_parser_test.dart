// The Mermaid sequence-diagram parser (#530): participants, the message
// spellings, notes, the blocks and their sections, and the errors that name
// a line.
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/diagrams/mermaid_error.dart';
import 'package:niman/src/diagrams/sequence_model.dart';
import 'package:niman/src/diagrams/sequence_parser.dart';

SequenceDiagram _sequence(String source) => parseSequence(source);

List<SequenceMessage> _messages(SequenceDiagram diagram) =>
    diagram.items.whereType<SequenceMessage>().toList();

Matcher _error(int line, String message) => throwsA(
  isA<MermaidParseException>()
      .having((e) => e.line, 'line', line)
      .having((e) => e.message, 'message', contains(message)),
);

void main() {
  test('participants appear in order, an alias drawn in the box', () {
    final diagram = _sequence(
      'sequenceDiagram\nparticipant B as Bob\nactor A\nA->>B: hi\nC->>A: yo',
    );
    expect(diagram.participants.map((p) => p.id), ['B', 'A', 'C']);
    expect(diagram.participants.first.label, 'Bob');
  });

  test('every message spelling sets the line and the head', () {
    final diagram = _sequence(
      'sequenceDiagram\n'
      'A->B: solid\nA-->B: dotted\nA->>B: arrow\nA-->>B: dotted arrow\n'
      'A-xB: cross\nA--xB: dotted cross\nA-)B: async\nA--)B: dotted async\n'
      'A<<->>B: both\nA<<-->>B: both dotted',
    );
    final messages = _messages(diagram);
    expect(messages.map((m) => m.arrow), [
      SequenceArrow.none,
      SequenceArrow.none,
      SequenceArrow.filled,
      SequenceArrow.filled,
      SequenceArrow.cross,
      SequenceArrow.cross,
      SequenceArrow.open,
      SequenceArrow.open,
      SequenceArrow.filled,
      SequenceArrow.filled,
    ]);
    expect(messages.map((m) => m.dashed), [
      false, true, false, true, false, true, false, true, false, true, //
    ]);
    expect(messages.map((m) => m.twoWay).where((two) => two), hasLength(2));
    // No space round the arrow: the sender is still A, never "A-".
    expect(messages.map((m) => m.from).toSet(), {'A'});
    expect(messages.map((m) => m.to).toSet(), {'B'});
  });

  test('a name may hold a dash or an accent, and a message no text', () {
    final diagram = _sequence(
      'sequenceDiagram\nweb-server->>db: query\nUtente-->>Società\n',
    );
    expect(diagram.participants.map((p) => p.id), [
      'web-server',
      'db',
      'Utente',
      'Società',
    ]);
    expect(_messages(diagram).last.text, isEmpty);
  });

  test('an activation mark is read past, not taken for a name', () {
    final diagram = _sequence('sequenceDiagram\nA->>+B: open\nB-->>-A: close');
    expect(diagram.participants.map((p) => p.id), ['A', 'B']);
    expect(_messages(diagram), hasLength(2));
  });

  test('notes sit over, left of or right of their participants', () {
    final diagram = _sequence(
      'sequenceDiagram\nA->>B: hi\nNote over A,B: both\n'
      'note left of A: left\nNote right of B: right',
    );
    final notes = diagram.items.whereType<SequenceNote>().toList();
    expect(notes.map((n) => n.placement), [
      SequenceNotePlacement.over,
      SequenceNotePlacement.leftOf,
      SequenceNotePlacement.rightOf,
    ]);
    expect(notes.first.participants, ['A', 'B']);
    expect(notes.first.text, 'both');
  });

  test('blocks nest and split into sections', () {
    final diagram = _sequence(
      'sequenceDiagram\n'
      'loop Every minute\n'
      '  alt is sick\n    A->>B: not good\n  else is well\n    A->>B: fine\n'
      '  end\n'
      'end\n'
      'critical Connect\n  A->>B: open\noption Timeout\n  A->>B: retry\nend\n'
      'par\n  A->>B: one\nand\n  A->>C: two\nend\n'
      'break when down\n  A->>B: bail\nend',
    );
    final blocks = diagram.items.whereType<SequenceBlock>().toList();
    expect(blocks.map((b) => b.kind), [
      SequenceBlockKind.loop,
      SequenceBlockKind.critical,
      SequenceBlockKind.par,
      SequenceBlockKind.breakOut,
    ]);
    final alt = blocks.first.sections.single.items.single as SequenceBlock;
    expect(alt.sections.map((s) => s.label), ['is sick', 'is well']);
    expect(blocks[1].sections.map((s) => s.label), ['Connect', 'Timeout']);
    expect(blocks[2].sections, hasLength(2));
    expect(SequenceBlockKind.breakOut.title, 'break');
  });

  test('a rect shades what it holds, a box groups its participants', () {
    final diagram = _sequence(
      'sequenceDiagram\n'
      'box Aqua The team\n  participant A\n  participant B\nend\n'
      'box Another team\n  actor C\nend\n'
      'loop forever\n  rect rgb(200, 220, 255)\n    A->>B: hi\n  end\n'
      '  B->>A: back\nend',
    );
    expect(diagram.boxes.map((b) => (b.colorText, b.title)), [
      ('Aqua', 'The team'),
      (null, 'Another team'),
    ]);
    expect(diagram.participants.map((p) => p.box), [0, 0, 1]);
    expect(diagram.participants.map((p) => p.isActor), [false, false, true]);
    final loop = diagram.items.single as SequenceBlock;
    final [shade, message] = loop.sections.single.items;
    expect((shade as SequenceShade).colorText, 'rgb(200, 220, 255)');
    expect(shade.items.single, isA<SequenceMessage>());
    expect((message as SequenceMessage).text, 'back');
  });

  test('activations and numbers are read where they are written', () {
    final diagram = _sequence(
      'sequenceDiagram\nautonumber 10 5\nA->>+B: hi\nB-->>-A: ho\n'
      'activate A\ndeactivate A\nautonumber off\nautonumber soon',
    );
    final [number, hi, ho, on, off, hidden, plain] = diagram.items;
    number as SequenceNumbering;
    expect((number.start, number.step, number.visible), (10, 5, true));
    hi as SequenceMessage;
    expect((hi.activates, hi.deactivates), (true, false));
    ho as SequenceMessage;
    expect((ho.activates, ho.deactivates), (false, true));
    expect((on as SequenceActivation).active, isTrue);
    expect((off as SequenceActivation).active, isFalse);
    expect((hidden as SequenceNumbering).visible, isFalse);
    expect((plain as SequenceNumbering).start, isNull);
    expect(diagram.skipped, ['autonumber soon']);
  });

  test('what a sequence says about itself is stepped over', () {
    final diagram = _sequence(
      'sequenceDiagram\ntitle Hello\nA->>B: hi\n'
      'create participant C\nB->>C: new\ndestroy C\nlink A: x @ y',
    );
    expect(_messages(diagram), hasLength(2));
    expect(diagram.participants.map((p) => p.id), ['A', 'B', 'C']);
    expect(diagram.skipped, [
      'title Hello',
      'create participant C',
      'destroy C',
      'link A: x @ y',
    ]);
  });

  test('front matter and comments come before the header', () {
    final diagram = _sequence(
      '---\ntitle: x\n---\n%% a note\n'
      'sequenceDiagram\nA->>B: "50%% off" %% kept',
    );
    expect(_messages(diagram).single.text, '"50%% off" %% kept');
  });

  test('a %% in a text is text, and anywhere else a comment', () {
    // As Mermaid's own parser reads each.
    SequenceDiagram read(String line) =>
        _sequence('sequenceDiagram %% why\n$line\nA->>B: z');
    expect(_messages(read('A->>B: 200 %% or 202')).first.text, '200 %% or 202');
    expect(_messages(read('A->>B: %% x')).first.text, '%% x');
    expect(_messages(read('A->>B %% x')).first.text, isEmpty);
    expect(_messages(read('A->>B: a %%{init: {}}%%')).first.text, 'a');
    expect(
      (read('Note over A: a %% b').items.first as SequenceNote).text,
      'a %% b',
    );
    for (final (line, label) in [
      ('participant A as Al %% x', 'Al %% x'),
      ('actor A as Al %% x', 'Al %% x'),
      ('participant A %% as x', 'A'),
    ]) {
      expect(read(line).participants.first.label, label, reason: line);
    }
    final block = read('alt a %% b\nelse %% c\nend %% d').items.first;
    expect((block as SequenceBlock).sections.map((section) => section.label), [
      'a %% b',
      '%% c',
    ]);
    expect(
      read('box Aqua Us %% x\nparticipant A\nend %% y').boxes.single.title,
      'Us %% x',
    );
    expect(read('title Hi %% x').skipped, ['title Hi %% x']);
    for (final line in [
      'autonumber 5 %% x',
      'activate A %% x',
      'deactivate A %% x',
      'rect pink %% x\nend',
      '%% A->>B: x',
    ]) {
      final diagram = read(line);
      expect(diagram.skipped, isEmpty, reason: line);
      expect(diagram.participants, hasLength(2), reason: line);
    }
  });

  test('a block left open names the line it opened on', () {
    expect(
      () => parseSequence('sequenceDiagram\nA->>B: hi\nloop again\nA->>B: x'),
      _error(3, 'missing "end"'),
    );
  });

  test('an end or an else with no block is an error on its line', () {
    expect(
      () => parseSequence('sequenceDiagram\nA->>B: hi\nend'),
      _error(3, 'unexpected "end"'),
    );
    expect(
      () => parseSequence('sequenceDiagram\nA->>B: hi\nelse no'),
      _error(3, 'unexpected "else"'),
    );
  });

  test('a line that is no statement names itself', () {
    expect(
      () => parseSequence('sequenceDiagram\nA->>B: hi\nA => B'),
      _error(3, 'found "A => B"'),
    );
  });

  test('a sequence with no participant is an error', () {
    expect(
      () => parseSequence('sequenceDiagram\n'),
      _error(1, 'needs a participant'),
    );
  });

  test("a box's first word is its colour where a browser knows it", () {
    // As Mermaid reads it: the word ends where its letters do.
    expect(readSequenceBox('Aqua Us'), (color: 'Aqua', title: 'Us'));
    expect(readSequenceBox('Blue/Green'), (color: 'Blue', title: '/Green'));
    expect(readSequenceBox('Menu of it'), (color: 'Menu', title: 'of it'));
    expect(readSequenceBox('Blues band'), (color: null, title: 'Blues band'));
    expect(readSequenceBox('None'), (color: null, title: 'None'));
    expect(readSequenceBox('#abc Us'), (color: '#abc', title: 'Us'));
    expect(readSequenceBox('rgb(1, 2, 3) A (b)'), (
      color: 'rgb(1, 2, 3)',
      title: 'A (b)',
    ));
  });

  test('a link of who is not there yet says after how many it comes', () {
    final diagram = parseSequence(
      'sequenceDiagram\nparticipant A\nlink B: x @ y\nlink A: x @ y\n'
      'participant B',
    );
    expect(diagram.unmet, ['1 link B: x @ y']);
  });
}
