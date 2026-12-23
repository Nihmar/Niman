// The diagram builder's writers (#1415): the canonical text, the policy for
// labels, and a property test that whatever is written parses back to the
// same diagram.
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/diagrams/builder/arrow_draft.dart';
import 'package:niman/src/diagrams/builder/diagram_signature.dart';
import 'package:niman/src/diagrams/builder/draft_issue.dart';
import 'package:niman/src/diagrams/builder/draft_read.dart';
import 'package:niman/src/diagrams/builder/draft_reader.dart';
import 'package:niman/src/diagrams/builder/draft_text.dart';
import 'package:niman/src/diagrams/builder/draft_writer.dart';
import 'package:niman/src/diagrams/builder/flowchart_draft.dart';
import 'package:niman/src/diagrams/builder/flowchart_groups.dart';
import 'package:niman/src/diagrams/builder/pie_draft.dart';
import 'package:niman/src/diagrams/builder/sequence_boxes.dart';
import 'package:niman/src/diagrams/builder/sequence_draft.dart';
import 'package:niman/src/diagrams/builder/sequence_item_draft.dart';
import 'package:niman/src/diagrams/builder/sequence_participant_draft.dart';
import 'package:niman/src/diagrams/builder/step_draft.dart';
import 'package:niman/src/diagrams/mermaid_lines.dart';
import 'package:niman/src/diagrams/mermaid_parser.dart';

import 'diagram_builder_support.dart';

void main() {
  group('canonical text', () {
    test('a pie', () {
      const pie = PieDraft(title: 'Pets', showData: true);
      expect(
        writeDraft(
          pie
              .addSlice(label: 'Dogs', value: 386)
              .addSlice(label: 'Cats', value: 85.5),
        ),
        'pie showData\n  title Pets\n  "Dogs" : 386\n  "Cats" : 85.5',
      );
      expect(
        writeDraft(const PieDraft().addSlice(label: 'A')),
        'pie\n  "A" : 1',
      );
    });

    test('a flowchart declares steps first, then arrows', () {
      final chart = const FlowchartDraft(direction: FlowchartDirection.right)
          .addStep(label: 'Start', shape: StepShape.pill)
          .addStep(label: 'Ok?', shape: StepShape.choice)
          .addStep(label: 'Done', shape: StepShape.circle)
          .addStep(label: 'Work', shape: StepShape.rounded)
          .addStep(label: 'Box')
          .addArrow(const ArrowDraft(from: 'A', to: 'B'))
          .addArrow(
            const ArrowDraft(
              from: 'B',
              to: 'C',
              label: 'yes',
              ends: ArrowEnds.both,
            ),
          )
          .addArrow(
            const ArrowDraft(
              from: 'B',
              to: 'D',
              line: ArrowLine.dotted,
              ends: ArrowEnds.none,
            ),
          )
          .addArrow(
            const ArrowDraft(
              from: 'D',
              to: 'E',
              line: ArrowLine.thick,
              ends: ArrowEnds.cross,
            ),
          )
          .addArrow(
            const ArrowDraft(from: 'E', to: 'A', line: ArrowLine.invisible),
          );
      expect(
        writeDraft(chart),
        '''
flowchart LR
  A(["Start"])
  B{"Ok?"}
  C(("Done"))
  D("Work")
  E["Box"]
  A --> B
  B <-->|"yes"| C
  B -.- D
  D ==x E
  E ~~~ A'''
            .trimLeft(),
      );
    });

    test('the line and ends spell as Mermaid does', () {
      const spellings = {
        (ArrowLine.solid, ArrowEnds.arrow): '-->',
        (ArrowLine.solid, ArrowEnds.none): '---',
        (ArrowLine.solid, ArrowEnds.both): '<-->',
        (ArrowLine.solid, ArrowEnds.circle): '--o',
        (ArrowLine.solid, ArrowEnds.cross): '--x',
        (ArrowLine.thick, ArrowEnds.arrow): '==>',
        (ArrowLine.thick, ArrowEnds.none): '===',
        (ArrowLine.thick, ArrowEnds.both): '<==>',
        (ArrowLine.thick, ArrowEnds.circle): '==o',
        (ArrowLine.thick, ArrowEnds.cross): '==x',
        (ArrowLine.dotted, ArrowEnds.arrow): '-.->',
        (ArrowLine.dotted, ArrowEnds.none): '-.-',
        (ArrowLine.dotted, ArrowEnds.both): '<-.->',
        (ArrowLine.dotted, ArrowEnds.circle): '-.-o',
        (ArrowLine.dotted, ArrowEnds.cross): '-.-x',
        (ArrowLine.invisible, ArrowEnds.arrow): '~~~',
      };
      for (final MapEntry(key: (line, ends), value: text)
          in spellings.entries) {
        final chart = const FlowchartDraft()
            .addStep(label: 'a')
            .addStep(label: 'b')
            .addArrow(ArrowDraft(from: 'A', to: 'B', line: line, ends: ends));
        expect(writeDraft(chart).split('\n').last, '  A $text B');
        expect(
          diagramSignature(parseMermaid(writeDraft(chart))),
          expectedSignature(chart),
          reason: text,
        );
      }
    });

    test('a sequence declares participants first', () {
      var sequence = const SequenceDraft()
          .addParticipant(label: 'Alice')
          .addParticipant(kind: ParticipantKind.actor)
          .addParticipant(label: 'Cara', kind: ParticipantKind.actor);
      sequence = sequence
          .addItem(const MessageDraft(from: 'A', to: 'B', text: 'Hello'))
          .addItem(
            const MessageDraft(from: 'B', to: 'A', kind: MessageKind.reply),
          )
          .addItem(
            const NoteDraft(
              placement: NotePlacement.over,
              participants: ['A', 'B'],
              text: 'Both',
            ),
          )
          .addItem(
            const NoteDraft(
              placement: NotePlacement.leftOf,
              participants: ['C'],
            ),
          );
      expect(
        writeDraft(sequence),
        '''
sequenceDiagram
  participant A as Alice
  actor B
  actor C as Cara
  A->>B: Hello
  B-->>A:
  Note over A,B: Both
  Note left of C:'''
            .trimLeft(),
      );
    });

    test('every message kind spells and parses as written', () {
      for (final kind in MessageKind.values) {
        final sequence = const SequenceDraft()
            .addParticipant()
            .addParticipant()
            .addItem(MessageDraft(from: 'A', to: 'B', text: 't', kind: kind));
        expect(writeDraft(sequence).split('\n').last, '  A${kind.arrow}B: t');
        expect(
          diagramSignature(parseMermaid(writeDraft(sequence))),
          expectedSignature(sequence),
          reason: kind.name,
        );
      }
    });
  });

  group('label policy', () {
    test('a flowchart label is always quoted', () {
      final chart = const FlowchartDraft().addStep(label: 'a]b) -->|c|; %% d');
      expect(writeDraft(chart), 'flowchart TD\n  A["a]b) -->|c|#59; #37;% d"]');
    });

    test('quotes, pipes, semicolons and doubled percents are entities', () {
      expect(
        encodeDraftText('say "hi"; 50%% | x', pipe: true),
        'say #quot;hi#quot;#59; 50#37;% #124; x',
      );
      expect(encodeDraftText('a|b'), 'a|b');
    });

    test('entities the text itself holds are escaped, not decoded', () {
      for (final text in ['&amp;', '#quot;', '&#65;', '#58;', '&#', '##59;']) {
        final written = encodeDraftText(text);
        expect(decodeMermaidEntities(written), text, reason: written);
      }
      expect(encodeDraftText('R&D, issue #5'), 'R&D, issue #5');
    });

    test('spaces at the ends survive where the parser trims', () {
      expect(encodeDraftText('  a b '), '#32;#32;a b#32;');
      expect(quoteDraftText('  a b '), '"  a b "');
    });

    test('line breaks are <br/>, or a space in a pie', () {
      expect(encodeDraftText('a\nb\r\nc'), 'a<br/>b<br/>c');
      expect(encodeDraftText('a\nb', singleLine: true), 'a b');
    });

    test('empty labels', () {
      final chart = const FlowchartDraft()
          .addStep()
          .addStep(label: 'x')
          .addArrow(const ArrowDraft(from: 'A', to: 'B', label: ''));
      expect(writeDraft(chart), 'flowchart TD\n  A["A"]\n  B["x"]\n  A --> B');
      final sequence = const SequenceDraft().addParticipant();
      expect(writeDraft(sequence), 'sequenceDiagram\n  participant A');
      expect(writeDraft(const PieDraft(title: '').addSlice()), 'pie\n  "" : 1');
    });

    test('a title of spaces is kept', () {
      final pie = const PieDraft(title: '  ').addSlice(label: 'a');
      expect(
        diagramSignature(parseMermaid(writeDraft(pie))),
        expectedSignature(pie),
      );
    });
  });

  // Read by Mermaid's own parser (11.x) when they were written: each is a
  // form it takes, where the plain one it refuses or reads as another.
  group('for another Mermaid', () {
    String again(String body) => writeDraft((readDraft(body) as DraftOk).draft);

    test('a group runs down as TB, which is no word of the header alone', () {
      final written = again(
        'graph TB\nsubgraph S\ndirection TB\nA\nend\nA --> B',
      );
      expect(written, startsWith('flowchart TD\n'));
      expect(written, contains('    direction TB\n'));
      expect(written, isNot(contains('direction TD')));
    });

    test('a click comes after its step, wherever that is moved', () {
      const body =
          'flowchart TD\nA --> B\nsubgraph S\nA\nend\nclick B "x.md"\n'
          'click A "y.md"';
      final read = readDraft(body) as DraftOk;
      final chart = read.draft as FlowchartDraft;
      for (final draft in [
        chart,
        chart.moveStep(1, 0),
        chart.withStepIn('B', 'S').withStepIn('A', null),
      ]) {
        final written = writeDraft(draft);
        for (final id in ['A', 'B']) {
          expect(
            written.indexOf('click $id '),
            greaterThan(written.indexOf('$id["$id"]')),
            reason: written,
          );
        }
        expect(readDraft(written), isA<DraftOk>());
      }
      // Before its step it does nothing there: it is not made to.
      final early = readDraft('flowchart TD\nA\nclick B "x.md"\nB');
      expect(early, isA<DraftUnsupported>().having((e) => e.line, 'line', 3));
    });

    test('words that say a direction are not one', () {
      final written = writeDraft(
        const FlowchartDraft().addStep(label: 'change direction  LR now'),
      );
      expect(written, contains('direction#32; LR now'));
      expect(again(written), written);
    });

    test('every linkStyle stays a statement of its own', () {
      final written = again(
        'flowchart TD\nA --> B\nlinkStyle 0 interpolate basis\n'
        'linkStyle 0 stroke:red',
      );
      expect(
        written,
        endsWith('  linkStyle 0 interpolate basis\n  linkStyle 0 stroke:red'),
      );
    });

    test('a # in a sequence is no comment', () {
      final written = again(
        'sequenceDiagram\nA->>B: issue #35;42\nloop try #35;3\nend',
      );
      expect(written, contains('A->>B: issue #35;42\n'));
      expect(written, contains('loop try #35;3\n'));
    });

    test('a box holds its participants and comments, and the links and '
        'texts come after', () {
      final written = again(
        'sequenceDiagram\nbox Aqua Us\n%% in\nparticipant A\n'
        'link A: x @ y\nparticipant B\ntitle Hi\nend\n%% out\nA->>B: x',
      );
      expect(
        written,
        'sequenceDiagram\n  box Aqua Us\n    %% in\n    participant A\n'
        '    participant B\n  end\n  link A: x @ y\n  title Hi\n  %% out\n'
        '  A->>B: x',
      );
      final linked = readDraft(
        'sequenceDiagram\nparticipant A\nlink B: x @ y\nparticipant B',
      );
      expect(linked, isA<DraftUnsupported>().having((e) => e.line, 'line', 3));
    });

    test("a box's title is never read as its colour, nor the other way", () {
      final (boxed, id) = const SequenceDraft().addParticipant().boxParticipant(
        'A',
      );
      String box(String title, [String? colour]) =>
          writeDraft(boxed.renameBox(id, title).colourBox(id, colour))
              .split('\n')[1]
              .trim();
      expect(box('Us'), 'box Us');
      expect(box('Blue/Green'), 'box transparent Blue/Green');
      expect(box('Menu'), 'box transparent Menu');
      expect(box('None'), 'box None');
      expect(box('Us (EU)', 'rgb(1, 2, 3)'), 'box rgb(1, 2, 3) Us (EU#41;');
      for (final title in ['Blue/Green', 'Menu', 'Us (EU)']) {
        final written = writeDraft(
          boxed.renameBox(id, title).colourBox(id, 'rgb(1, 2, 3)'),
        );
        final read = (readDraft(written) as DraftOk).draft as SequenceDraft;
        expect(read.boxes.single.title, title);
      }
    });

    test('the later of two directives or titles stays the later', () {
      const chart =
          'flowchart TD\nA --> B\n%%{init: {"theme":"dark"}}%%\nC[c]\n'
          '%%{init: {"theme":"forest"}}%%';
      const sequence =
          'sequenceDiagram\nA->>B: x\ntitle One\nparticipant A\ntitle Two';
      for (final body in [chart, sequence]) {
        expect(
          (readDraft(body) as DraftUnsupported).issue,
          DraftIssue.notEquivalent,
        );
      }
    });
  });

  group('every written draft parses back to itself', () {
    for (var seed = 0; seed < 300; seed++) {
      test('seed $seed', () {
        final random = Random(seed);
        for (final draft in [
          randomPie(random),
          randomFlowchart(random),
          randomSequence(random),
        ]) {
          final text = writeDraft(draft);
          expect(
            diagramSignature(parseMermaid(text)),
            expectedSignature(draft),
            reason: text,
          );
        }
      });
    }
  });
}
