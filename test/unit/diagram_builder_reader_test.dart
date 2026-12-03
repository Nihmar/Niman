// The diagram builder's readers (#1415): what they accept, that the draft
// they give draws what the body drew, and what they refuse, by line.
import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/diagrams/builder/arrow_draft.dart';
import 'package:niman/src/diagrams/builder/diagram_draft.dart';
import 'package:niman/src/diagrams/builder/diagram_signature.dart';
import 'package:niman/src/diagrams/builder/draft_issue.dart';
import 'package:niman/src/diagrams/builder/draft_read.dart';
import 'package:niman/src/diagrams/builder/draft_reader.dart';
import 'package:niman/src/diagrams/builder/draft_writer.dart';
import 'package:niman/src/diagrams/builder/flowchart_draft.dart';
import 'package:niman/src/diagrams/builder/pie_draft.dart';
import 'package:niman/src/diagrams/builder/sequence_draft.dart';
import 'package:niman/src/diagrams/builder/sequence_item_draft.dart';
import 'package:niman/src/diagrams/builder/sequence_participant_draft.dart';
import 'package:niman/src/diagrams/builder/slice_draft.dart';
import 'package:niman/src/diagrams/builder/step_draft.dart';
import 'package:niman/src/diagrams/mermaid_error.dart';
import 'package:niman/src/diagrams/mermaid_parser.dart';

import 'diagram_builder_support.dart';

/// The draft [body] reads as; fails the test when it is refused.
DiagramDraft _ok(String body) {
  final read = readDraft(body);
  if (read is! DraftOk) fail('refused: $read\n$body');
  return read.draft;
}

DraftUnsupported _refused(String body) {
  final read = readDraft(body);
  if (read is! DraftUnsupported) fail('accepted: $body');
  return read;
}

/// The signature of [body], or null when the drawing parser refuses it.
String? _signature(String body) {
  try {
    return diagramSignature(parseMermaid(body));
  } on MermaidParseException {
    return null;
  }
}

void main() {
  group('flowcharts', () {
    test('what the writer wrote', () {
      final chart = const FlowchartDraft(direction: FlowchartDirection.up)
          .addStep(label: 'Start', shape: StepShape.pill)
          .addStepAfter('A', label: 'Ok?', shape: StepShape.choice)
          .addStepAfter(
            'B',
            label: 'Done',
            shape: StepShape.circle,
            arrowLabel: 'yes',
          );
      expect(_ok(writeDraft(chart)), chart);
    });

    test('graph, no spaces, inline definitions, trailing semicolons', () {
      final draft = _ok(
        'graph LR;\n\nA[Start]-->B{Ok?};\n  B -->|yes| C((Go))',
      );
      expect(
        draft,
        const FlowchartDraft(
          direction: FlowchartDirection.right,
          steps: [
            StepDraft(id: 'A', label: 'Start'),
            StepDraft(id: 'B', label: 'Ok?', shape: StepShape.choice),
            StepDraft(id: 'C', label: 'Go', shape: StepShape.circle),
          ],
          arrows: [
            ArrowDraft(from: 'A', to: 'B'),
            ArrowDraft(from: 'B', to: 'C', label: 'yes'),
          ],
        ),
      );
    });

    test('an id without a definition is labelled with itself', () {
      final draft = _ok('flowchart\n  A --> B\n  B --> A') as FlowchartDraft;
      expect(draft.direction, FlowchartDirection.down);
      expect(draft.steps.map((s) => s.label), ['A', 'B']);
      expect(draft.steps.every((s) => s.shape == StepShape.box), isTrue);
    });

    test('a step named before and defined after keeps its first place', () {
      final draft =
          _ok('flowchart TD\n  B --> A\n  A[Alpha]') as FlowchartDraft;
      expect(draft.steps.map((s) => s.id), ['B', 'A']);
      expect(draft.step('A')!.label, 'Alpha');
    });

    test('chains and labels inside the edge', () {
      final draft =
          _ok('flowchart TD\n  A -- one --> B ==> C -.-> D') as FlowchartDraft;
      expect(draft.arrows, const [
        ArrowDraft(from: 'A', to: 'B', label: 'one'),
        ArrowDraft(from: 'B', to: 'C', line: ArrowLine.thick),
        ArrowDraft(from: 'C', to: 'D', line: ArrowLine.dotted),
      ]);
    });

    test('every offered spelling', () {
      for (final line in ArrowLine.values) {
        for (final ends in ArrowEnds.values) {
          final chart = const FlowchartDraft().addStep().addStep().addArrow(
            ArrowDraft(from: 'A', to: 'B', line: line, ends: ends),
          );
          expect(_ok(writeDraft(chart)), chart, reason: '$line $ends');
        }
      }
    });

    test('quoted labels hold what would end an unquoted one', () {
      final draft = _ok(
        'flowchart TD\n  A["a ] b #quot;c#quot; --> d"]\n'
        '  A -->|"x #124; y"| A',
      ) as FlowchartDraft;
      expect(draft.steps.single.label, 'a ] b "c" --> d');
      expect(draft.arrows.single.label, 'x | y');
    });

    test('empty text', () {
      expect(_ok('flowchart TD'), const FlowchartDraft());
      expect(
        _ok('flowchart TD\n  A[""]'),
        const FlowchartDraft(
          steps: [StepDraft(id: 'A', label: 'A')],
        ),
      );
    });
  });

  group('sequences', () {
    test('what the writer wrote', () {
      final sequence = const SequenceDraft()
          .addParticipant(label: 'Alice')
          .addParticipant(label: 'Bob', kind: ParticipantKind.actor)
          .addItem(
            const MessageDraft(from: 'A', to: 'B', text: 'Hi: "you"; ok'),
          )
          .addItem(
            const MessageDraft(
              from: 'B',
              to: 'A',
              kind: MessageKind.dashedAsync,
            ),
          )
          .addItem(
            const NoteDraft(
              placement: NotePlacement.over,
              participants: ['A', 'B'],
              text: '50%% sure',
            ),
          );
      expect(_ok(writeDraft(sequence)), sequence);
    });

    test('participants a message introduces, aliases, actors', () {
      final draft = _ok(
        'sequenceDiagram\n'
        '  actor U as User\n'
        '  U->>S: ask\n'
        '\n'
        '    S-->>U: answer\n'
        '  Note right of S: thinks',
      ) as SequenceDraft;
      expect(draft.participants, const [
        SequenceParticipantDraft(
          id: 'U',
          label: 'User',
          kind: ParticipantKind.actor,
        ),
        SequenceParticipantDraft(id: 'S'),
      ]);
      expect(draft.items, const [
        MessageDraft(from: 'U', to: 'S', text: 'ask'),
        MessageDraft(
          from: 'S',
          to: 'U',
          text: 'answer',
          kind: MessageKind.reply,
        ),
        NoteDraft(
          placement: NotePlacement.rightOf,
          participants: ['S'],
          text: 'thinks',
        ),
      ]);
    });

    test('a message with no colon, a self message, a late declaration', () {
      final draft = _ok(
        'sequenceDiagram\nA->>A\nA->>B: x\nparticipant B as Bee',
      ) as SequenceDraft;
      expect(draft.participants.map((p) => p.shownLabel), ['A', 'Bee']);
      expect(draft.items.first, const MessageDraft(from: 'A', to: 'A'));
    });
  });

  group('pies', () {
    test('what the writer wrote', () {
      const pie = PieDraft(
        title: 'Pets: 100%',
        showData: true,
        slices: [
          SliceDraft(label: 'Dogs "best"', value: 386),
          SliceDraft(label: '', value: 0.5),
        ],
      );
      expect(_ok(writeDraft(pie)), pie);
    });

    test('title in the header, a title line, showData apart', () {
      expect(
        _ok('pie title Pets\n  "A" : 1.5'),
        const PieDraft(
          title: 'Pets',
          slices: [SliceDraft(label: 'A', value: 1.5)],
        ),
      );
      expect(
        _ok('PIE\nshowData\ntitle  Pets #58; all \n"A":2'),
        const PieDraft(
          title: 'Pets : all',
          showData: true,
          slices: [SliceDraft(label: 'A', value: 2)],
        ),
      );
    });
  });

  group('the draft draws what the body drew', () {
    const corpus = [
      'flowchart TD\n  A --> B',
      'graph BT\n  A[One] --- B(Two) --o C([Three]) --x D{Four} ==> E((Five))',
      'flowchart RL\n  A -->|go| B\n  B -.->|"back, then"| A\n  A <--> B',
      'flowchart TD\n  A["Q: 1 < 2 & 3 > 2?"] --> B["#35;1"]',
      'flowchart LR\n  1 --> 2\n  2 --> 1',
      'flowchart TD\n  a[caf\u00E9] --> b[\u65E5\u672C\u8A9E]',
      'flowchart TD\n  A~~~B\n  A -. text .-> B\n  A == text ==> B',
      'flowchart TD\n  A[  spaced  ]',
      'flowchart TD\n  A\n  B\n  A --> B',
      'sequenceDiagram\nA->>B: x\nB-->>A: y\nA-)B: z\nA-xB: w\nA->B: v',
      'sequenceDiagram\nparticipant A as Alice\nNote left of A: l\nA-->B: u',
      'sequenceDiagram\nNote over A,B: o\nAlice->>Bob: Hello &amp; welcome',
      'sequenceDiagram\nBob-->>Alice: #quot;Hi#quot;',
      'sequenceDiagram\nA->>B:\nNote over A:',
      'pie\n"a" : 1\n"b" : 2',
      'pie showData\n  title T\n  "a" : 0.1\n  "b" : 1e3',
    ];
    for (final body in corpus) {
      test(body.replaceAll('\n', ' | '), () {
        final draft = _ok(body);
        expect(
          _signature(writeDraft(draft)),
          _signature(body),
          reason: writeDraft(draft),
        );
        expect(_signature(body), isNotNull);
      });
    }

    test('the documented mermaid blocks, accepted or refused', () {
      final fence = RegExp(r'```mermaid\r?\n([\s\S]*?)```');
      for (final file in Directory('docs').listSync(recursive: true)) {
        if (file is! File || !file.path.endsWith('.md')) continue;
        for (final match in fence.allMatches(file.readAsStringSync())) {
          _holdsToTheDrawing(match.group(1)!);
        }
      }
    });

    test('the fixtures are refused, not rewritten', () {
      final subgraph = File('test/fixtures/mermaid/subgraph-pipeline.mmd');
      final nested = File('test/fixtures/mermaid/nested-services.mmd');
      for (final file in [subgraph, nested]) {
        final body = file.readAsStringSync();
        final read = _refused(body);
        expect(
          const {
            DraftIssue.comment,
            DraftIssue.styling,
            DraftIssue.subgraph,
            DraftIssue.directive,
            DraftIssue.frontMatter,
          },
          contains(read.issue),
          reason: file.path,
        );
        expect(body.split('\n')[read.line - 1], isNotEmpty);
      }
    });
  });

  group('refused', () {
    const cases = <(String, int, DraftIssue)>[
      ('flowchart TD\n  %% note\n  A --> B', 2, DraftIssue.comment),
      ('flowchart TD\n  A --> B %% why', 2, DraftIssue.comment),
      ('%%{init: {}}%%\nflowchart TD\n  A --> B', 1, DraftIssue.directive),
      (
        '---\ntitle: x\n---\nflowchart TD\n  A --> B',
        1,
        DraftIssue.frontMatter,
      ),
      (
        'flowchart TD\n  A --> B\n  classDef x fill:#f00',
        3,
        DraftIssue.styling,
      ),
      ('flowchart TD\n  A --> B\n  style A fill:#f00', 3, DraftIssue.styling),
      ('flowchart TD\n  A --> B\n  class A x', 3, DraftIssue.styling),
      (
        'flowchart TD\n  A --> B\n  linkStyle 0 stroke:#f00',
        3,
        DraftIssue.styling,
      ),
      ('flowchart TD\n  A:::hot --> B', 2, DraftIssue.styling),
      (
        'flowchart TD\n  A --> B\n  click A callback',
        3,
        DraftIssue.interaction,
      ),
      (
        'flowchart TD\n  subgraph S\n    A --> B\n  end',
        2,
        DraftIssue.subgraph,
      ),
      ('flowchart TD\n  A --> B\n  direction LR', 3, DraftIssue.subgraph),
      ('flowchart TD\n  A & B --> C', 2, DraftIssue.multiTarget),
      ('flowchart TD\n  A --> B & C', 2, DraftIssue.multiTarget),
      ('flowchart TD\n  A --> B; B --> C', 2, DraftIssue.statements),
      ('flowchart TD\n  A[One]\n  A[Two]', 3, DraftIssue.repeatedDefinition),
      (
        'flowchart TD\n  A[One] --> B\n  B --> A[One]',
        3,
        DraftIssue.repeatedDefinition,
      ),
      ('flowchart TD\n  A{{Hex}} --> B', 2, DraftIssue.shape),
      ('flowchart TD\n  A[(Db)] --> B', 2, DraftIssue.shape),
      ('flowchart TD\n  A>Flag] --> B', 2, DraftIssue.shape),
      ('flowchart TD\n  A --> B\n  B ---> C', 3, DraftIssue.edge),
      ('flowchart TD\n  A <-- B', 2, DraftIssue.edge),
      ('flowchart TD\n  A o--o B', 2, DraftIssue.edge),
      ('flowchart TD\n  A x--x B', 2, DraftIssue.edge),
      ('flowchart TD\n  A -...-> B', 2, DraftIssue.edge),
      ('flowchart TD\n  A -- text ---> B', 2, DraftIssue.edge),
      ('flowchart TD\n  A --> end', 2, DraftIssue.identifier),
      ('flowchart TD\n  A --> B\n  B -->', 3, DraftIssue.syntaxError),
      ('flowchart TD\n  A[open --> B', 2, DraftIssue.syntaxError),
      ('flowchart TD\n  A-- B', 2, DraftIssue.syntaxError),
      ('flowchart XX\n  A --> B', 1, DraftIssue.syntaxError),
      ('flowchart TD\n  A --> B\n  ???', 3, DraftIssue.syntaxError),
      (
        'sequenceDiagram\n  A->>B: x\n  alt ok\n    B-->>A: y\n  end',
        3,
        DraftIssue.block,
      ),
      (
        'sequenceDiagram\n  loop every\n    A->>B: x\n  end',
        2,
        DraftIssue.block,
      ),
      ('sequenceDiagram\n  A->>B: x\n  end', 3, DraftIssue.block),
      (
        'sequenceDiagram\n  rect rgb(0,0,0)\n    A->>B: x\n  end',
        2,
        DraftIssue.group,
      ),
      ('sequenceDiagram\n  A->>B: x\n  activate B', 3, DraftIssue.activation),
      ('sequenceDiagram\n  A->>+B: x', 2, DraftIssue.activation),
      ('sequenceDiagram\n  A->>B: x\n  B-->>-A: y', 3, DraftIssue.activation),
      ('sequenceDiagram\n  autonumber\n  A->>B: x', 2, DraftIssue.autonumber),
      ('sequenceDiagram\n  title Hello\n  A->>B: x', 2, DraftIssue.metadata),
      ('sequenceDiagram\n  A->>B: x %% why', 2, DraftIssue.comment),
      ('sequenceDiagram\n  A<<->>B: x', 2, DraftIssue.messageArrow),
      (
        'sequenceDiagram\n  participant A\n  participant A',
        3,
        DraftIssue.repeatedDefinition,
      ),
      (
        'sequenceDiagram\n  A->>B: x\n  Note over A,B,C: x',
        3,
        DraftIssue.notePlacement,
      ),
      (
        'sequenceDiagram\n  A->>B: x\n  Note left of A,B: x',
        3,
        DraftIssue.notePlacement,
      ),
      ('sequenceDiagram\n  web-server->>db: x', 2, DraftIssue.identifier),
      (
        'sequenceDiagram\n  create participant A\n  A->>B: x',
        2,
        DraftIssue.unknownStatement,
      ),
      ('sequenceDiagram\n  A->>B: x\n  hello', 3, DraftIssue.syntaxError),
      ('pie\n  "A" : 1\n  accTitle: x', 3, DraftIssue.metadata),
      ('pie title A\n  title B\n  "A" : 1', 2, DraftIssue.repeatedDefinition),
      ('pie showData\n  showData\n  "A" : 1', 2, DraftIssue.repeatedDefinition),
      ('pie\n  "A" : 1\n  "B" : 0', 3, DraftIssue.value),
      ('pie\n  "A" : 1\n  "B" : -2', 3, DraftIssue.value),
      ('pie\n  "A" : 1\n  B : 2', 3, DraftIssue.syntaxError),
      ('pie\n  "A" : many', 2, DraftIssue.syntaxError),
      ('pie\n  %% why\n  "A" : 1', 2, DraftIssue.comment),
      ('gantt\n  title x', 1, DraftIssue.wrongKind),
      ('classDiagram\n  A <|-- B', 1, DraftIssue.wrongKind),
      ('', 1, DraftIssue.wrongKind),
    ];
    for (final (body, line, issue) in cases) {
      test(body.replaceAll('\n', ' | '), () {
        final read = _refused(body);
        expect(read.issue, issue, reason: '$read');
        expect(read.line, line, reason: '$read');
      });
    }

    test('a refused block is named by its first problem', () {
      final read = _refused(
        'flowchart TD\n  A --> B\n  %% a\n  style A fill:#f00',
      );
      expect(read.line, 3);
      expect(read.issue, DraftIssue.comment);
    });
  });

  group('idempotence', () {
    for (var seed = 0; seed < 200; seed++) {
      test('seed $seed', () {
        final random = Random(seed);
        for (final draft in [
          randomPie(random),
          randomFlowchart(random),
          randomSequence(random),
        ]) {
          final text = writeDraft(draft);
          final read = _ok(text);
          expect(writeDraft(read), text);
          expect(_ok(writeDraft(read)), read);
        }
      });
    }
  });

  group('whatever it reads is what was drawn', () {
    test('mutated bodies are read, or refused, never reinterpreted', () {
      final random = Random(42);
      const junk = [
        '-',
        '>',
        '[',
        ']',
        '"',
        ' ',
        ':',
        ';',
        'x',
        '|',
        '%',
        '&',
        '\n',
        '(',
      ];
      var accepted = 0;
      for (var i = 0; i < 4000; i++) {
        final body = writeDraft(
          [
            randomPie(random),
            randomFlowchart(random),
            randomSequence(random),
          ][random.nextInt(3)],
        );
        final cut = random.nextInt(body.length + 1);
        final mutated = switch (random.nextInt(3)) {
          0 =>
            body.substring(0, cut) +
                junk[random.nextInt(junk.length)] +
                body.substring(cut),
          1 =>
            body.substring(0, cut) +
                body.substring(min(body.length, cut + 1 + random.nextInt(3))),
          _ => body.substring(0, cut),
        };
        final read = readDraft(mutated);
        if (read is DraftOk) {
          accepted++;
          _holdsToTheDrawing(mutated);
        } else {
          read as DraftUnsupported;
          expect(read.issue, isNot(DraftIssue.notEquivalent), reason: mutated);
          expect(
            read.line,
            inInclusiveRange(1, mutated.split('\n').length),
            reason: '$read\n$mutated',
          );
        }
      }
      expect(accepted, greaterThan(100));
    });
  });
}

/// Checks that [body], read, either is refused or gives a draft that draws
/// what [body] drew.
void _holdsToTheDrawing(String body) {
  final read = readDraft(body);
  if (read is DraftUnsupported) {
    expect(read.issue, isNot(DraftIssue.notEquivalent), reason: body);
    expect(read.line, inInclusiveRange(1, body.split('\n').length));
    return;
  }
  final draft = (read as DraftOk).draft;
  final expected = _signature(body);
  expect(expected, isNotNull, reason: body);
  expect(_signature(writeDraft(draft)), expected, reason: body);
}
