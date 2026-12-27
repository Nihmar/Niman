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
import 'package:niman/src/diagrams/builder/flowchart_colours.dart';
import 'package:niman/src/diagrams/builder/flowchart_draft.dart';
import 'package:niman/src/diagrams/builder/look_draft.dart';
import 'package:niman/src/diagrams/builder/pie_draft.dart';
import 'package:niman/src/diagrams/builder/sequence_boxes.dart';
import 'package:niman/src/diagrams/builder/sequence_draft.dart';
import 'package:niman/src/diagrams/builder/sequence_item_draft.dart';
import 'package:niman/src/diagrams/builder/sequence_participant_draft.dart';
import 'package:niman/src/diagrams/builder/slice_draft.dart';
import 'package:niman/src/diagrams/builder/step_draft.dart';
import 'package:niman/src/diagrams/mermaid_error.dart';
import 'package:niman/src/diagrams/mermaid_parser.dart';
import 'package:path/path.dart' as p;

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

/// The realistic diagrams, each written as people write them.
const List<String> _fixtures = [
  'nested-services.mmd',
  'subgraph-pipeline.mmd',
  'release-steps.mmd',
  'order-before-groups.mmd',
  'checkout-sequence.mmd',
];

String _fixture(String name) =>
    File(p.join('test', 'fixtures', 'mermaid', name))
        .readAsStringSync()
        .replaceAll('\r\n', '\n')
        .trimRight();

FlowchartDraft _chart(String body) => _ok(body) as FlowchartDraft;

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

    test('the fixtures open, and are written back whole', () {
      for (final name in _fixtures) {
        final body = _fixture(name);
        final written = writeDraft(_ok(body));
        expect(bodySignature(written), bodySignature(body), reason: written);
        expect(writeDraft(_ok(written)), written);
      }
    });
  });

  group('what a flowchart keeps', () {
    test('a step is in the first group to close that names it', () {
      final chart = _chart(
        'flowchart TD\nA --> B\nsubgraph S\nA\nsubgraph T\nB --> C\nend\nend\n'
        'subgraph U\nC --> D\nend',
      );
      expect(chart.steps.map((s) => (s.id, s.group)), [
        ('A', 'S'),
        ('B', 'T'),
        ('C', 'T'),
        ('D', 'U'),
      ]);
      expect(chart.group('T')!.parent, 'S');
      // A and B come before what the groups' order would put first.
      expect(writeDraft(chart), '''
flowchart TD
  subgraph S["S"]
    A["A"]
    subgraph T["T"]
      B["B"]
      C["C"]
    end
  end
  subgraph U["U"]
    D["D"]
  end
  A --> B
  B --> C
  C --> D''');
    });

    test('steps out of their groups order are written before them', () {
      final chart = _chart(
        'flowchart TD\nB --> A --> C\nsubgraph S\nA[One]\nend\n'
        'subgraph T\nB[Two]:::hot\nend',
      );
      expect(writeDraft(chart), '''
flowchart TD
  B["Two"]:::hot
  subgraph S["S"]
    A["One"]
  end
  subgraph T["T"]
    B
  end
  C["C"]
  B --> A
  A --> C''');
    });

    test('a group no arrow could name is given an id of its own', () {
      final chart = _chart(
        'flowchart TD\nsubgraph Two words\nA --> B\nend\n'
        'subgraph web-tier["Web"]\nC\nend\nsubgraph\nD\nend\n'
        'style web-tier fill:#fff',
      );
      expect(chart.groups.map((g) => (g.id, g.title)), [
        ('E', 'Two words'),
        ('F', 'Web'),
        ('G', 'subgraph-3'),
      ]);
      expect(chart.looks.single, const StyleDraft('F', 'fill:#fff'));
    });

    test('kept lines follow the statement they came after', () {
      final chart = _chart(
        '%% before\nflowchart TD\n%% header\nA[One] %% a step\n'
        'subgraph S\n%% opened\ndirection LR\n%% running\nB\nend %% closed\n'
        'A --> B %% an arrow\nclick A "x.md"\nstyle A fill:red %% a look\n'
        'style Z fill:red\n%% what for?\nclassDef hot fill:red',
      );
      expect(chart.preamble, ['%% before']);
      expect(chart.kept, ['%% header']);
      expect(chart.step('A')!.kept, ['%% a step']);
      expect(chart.groups.single.kept, ['%% opened', '%% running']);
      expect(chart.groups.single.keptAtEnd, ['%% closed']);
      expect(chart.arrows.single.kept, ['%% an arrow', 'click A "x.md"']);
      expect(chart.looks, const [
        StyleDraft(
          'A',
          'fill:red',
          kept: ['%% a look', 'style Z fill:red', '%% what for?'],
        ),
        ClassDefDraft(['hot'], 'fill:red'),
      ]);
    });

    test('a class on a step, before and after a class statement', () {
      final chart = _chart(
        'flowchart TD\nclass A,Z early\nA:::one --> B\nclass A,B two\n'
        'A:::three',
      );
      expect(chart.classesOf('A'), ['early', 'one', 'two', 'three']);
      expect(chart.classesOf('B'), ['two']);
      expect(chart.looks.first.kept, ['class Z early']);
    });

    test('a linkStyle goes with its arrow, whatever its place becomes', () {
      final chart = _chart(
        'flowchart TD\nA --> B\nB --> C\nC --> D\n'
        'linkStyle 1,2 stroke:red\nlinkStyle 2 stroke-width:4px\n'
        'linkStyle default color:blue',
      );
      expect(chart.arrows.map((a) => a.looks), [
        <String>[],
        ['stroke:red'],
        ['stroke:red', 'stroke-width:4px'],
      ]);
      final written = writeDraft(chart.removeArrow(0));
      expect(written, contains('  linkStyle 0 stroke:red\n'));
      expect(
        written,
        contains('linkStyle 1 stroke:red\n  linkStyle 1 stroke-width:4px'),
      );
      expect(written, contains('linkStyle default color:blue'));
    });

    test('several on a side, several on a line', () {
      final chart = _chart(
        'graph TD; A & B --> C & D:::hot --> E; F[x;y]\nF --- A;',
      );
      expect(chart.arrows.map((a) => '${a.from}${a.to}'), [
        'AC',
        'AD',
        'BC',
        'BD',
        'CE',
        'DE',
        'FA',
      ]);
      expect(chart.step('D')!.className, 'hot');
      expect(chart.step('F')!.label, 'x;y');
    });
  });

  group('what a sequence keeps', () {
    SequenceDraft sequence(String body) => _ok(body) as SequenceDraft;

    test('blocks, activations and numbers, a row each', () {
      final draft = sequence(
        'sequenceDiagram\nautonumber 10 5\nalt ok\nA->>+web-app: x\n'
        'else no: 1\nrect rgb(1, 2, 3)\nweb-app-->>-A: y\nend\nend\n'
        'activate A\nautonumber off\ndeactivate A',
      );
      expect(draft.items, const [
        AutonumberDraft(start: 10, step: 5),
        BlockDraft(kind: BlockKind.alt, label: 'ok'),
        MessageDraft(from: 'A', to: 'web-app', text: 'x', activates: true),
        SectionDraft('no: 1'),
        BlockDraft(kind: BlockKind.rect, label: 'rgb(1, 2, 3)'),
        MessageDraft(
          from: 'web-app',
          to: 'A',
          text: 'y',
          kind: MessageKind.reply,
          deactivates: true,
        ),
        BlockEndDraft(),
        BlockEndDraft(),
        ActivationDraft('A', active: true),
        AutonumberDraft(visible: false),
        ActivationDraft('A', active: false),
      ]);
    });

    test('a %% in a text is read and written back with it', () {
      const body =
          'sequenceDiagram\ntitle T %% t\nactor A as Al %% a\n'
          'box Aqua Us %% u\nparticipant B\nend %% closed\n'
          'loop x %% l\nA->>B: 200 %% or 202\nNote over A: n %% n\n'
          'end %% ended';
      final read = readDraft(body) as DraftOk;
      final draft = read.draft as SequenceDraft;
      expect(draft.keptLines, ['title T %% t', '%% closed', '%% ended']);
      expect(draft.participant('A')!.label, 'Al %% a');
      expect(draft.boxes.single.title, 'Us %% u');
      expect(draft.items.whereType<BlockDraft>().single.label, 'x %% l');
      expect(
        draft.items.whereType<MessageDraft>().single.text,
        '200 %% or 202',
      );
      expect(draft.items.whereType<NoteDraft>().single.text, 'n %% n');
      final again = readDraft(writeDraft(draft)) as DraftOk;
      expect(again.draft, draft);
    });

    test('lines where they were, after their statement', () {
      final draft = sequence(
        '%% before\nsequenceDiagram\ntitle T\nactor A\n%% on A\n'
        'box Red\n%% in\nparticipant B\nend %% out\nA->>B: hi\n%% why\n'
        'link B: Page @ https://example.org\nactivate Z\nB->>A: ho\n'
        'participant C\nautonumber soon\nB->>A: he',
      );
      expect(draft.preamble, ['%% before']);
      expect(draft.kept, ['title T']);
      expect(draft.participant('A')!.kept, ['%% on A']);
      final box = draft.boxes.single;
      expect((box.colour, box.title), ('Red', ''));
      expect(box.kept, ['%% in']);
      expect(box.keptAtEnd, ['%% out']);
      expect(draft.items.skip(1).take(3), const [
        KeptLineDraft('%% why'),
        KeptLineDraft('link B: Page @ https://example.org'),
        KeptLineDraft('activate Z'),
      ]);
      // It counts from where it stands.
      expect(draft.items[5], const KeptLineDraft('autonumber soon'));
    });

    test('a box title that starts with a colour stays a title', () {
      final (draft, box) = const SequenceDraft()
          .addParticipant()
          .boxParticipant('A');
      final titled = draft.renameBox(box, 'Red alert');
      expect(writeDraft(titled), contains('  box transparent Red alert\n'));
      expect(_ok(writeDraft(titled)), titled);
    });
  });

  group('refused', () {
    const cases = <(String, int, DraftIssue)>[
      (
        'flowchart TD\n  A --> B\n  linkStyle 1 stroke:#f00',
        3,
        DraftIssue.styling,
      ),
      ('flowchart TD\n  A --> B\n  direction LR', 3, DraftIssue.subgraph),
      (
        'flowchart TD\n  subgraph S\n    A\n  end\n  subgraph S\n    B\n  end',
        5,
        DraftIssue.subgraph,
      ),
      (
        'flowchart TD\n  S[Step]\n  subgraph S\n    A\n  end',
        3,
        DraftIssue.subgraph,
      ),
      ('flowchart TD\n  A --> S\n  subgraph S\n  end', 3, DraftIssue.subgraph),
      (
        'flowchart TD\n  subgraph my-group\n    A\n  end\n'
            '  click my-group "x"',
        2,
        DraftIssue.identifier,
      ),
      ('flowchart TD\n  subgraph S\n    A', 2, DraftIssue.syntaxError),
      ('flowchart TD\n  A\n  end', 3, DraftIssue.syntaxError),
      ('flowchart TD\n  A\n  style A', 3, DraftIssue.syntaxError),
      ('flowchart TD\n  A[One]\n  A[Two]', 3, DraftIssue.repeatedDefinition),
      (
        'flowchart TD\n  A[One] --> B\n  B --> A(One)',
        3,
        DraftIssue.repeatedDefinition,
      ),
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
      ('sequenceDiagram\n  A->>B: x\n  end', 3, DraftIssue.block),
      ('sequenceDiagram\n  A->>B: x\n  else y', 3, DraftIssue.block),
      (
        'sequenceDiagram\n  loop x\n  A->>B: x\n  else y\n  end',
        4,
        DraftIssue.block,
      ),
      ('sequenceDiagram\n  alt x\n  A->>B: x', 2, DraftIssue.syntaxError),
      ('sequenceDiagram\n  box X\n  end\n  A->>B: x', 3, DraftIssue.group),
      (
        'sequenceDiagram\n  box X\n  participant A\n  A->>B: x\n  end',
        4,
        DraftIssue.group,
      ),
      (
        'sequenceDiagram\n  A->>B: x\n  C->>A: x\n  box X\n  participant A\n'
            '  participant C\n  end',
        7,
        DraftIssue.group,
      ),
      ('sequenceDiagram\n  A<<->>B: x', 2, DraftIssue.messageArrow),
      (
        'sequenceDiagram\n  participant A\n  actor A',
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
      ('sequenceDiagram\n  a-xq->>db: x', 2, DraftIssue.identifier),
      (
        'sequenceDiagram\n  create participant A\n  A->>B: x',
        2,
        DraftIssue.lifeline,
      ),
      ('sequenceDiagram\n  A->>B: x\n  destroy B', 3, DraftIssue.lifeline),
      ('sequenceDiagram\n  A->>B: x\n  hello', 3, DraftIssue.syntaxError),
      ('pie\n  "A" : 1\n  accTitle: x', 3, DraftIssue.metadata),
      ('pie title A\n  title B\n  "A" : 1', 2, DraftIssue.repeatedDefinition),
      ('pie showData\n  showData\n  "A" : 1', 2, DraftIssue.repeatedDefinition),
      ('pie\n  "A" : 1\n  "B" : 0', 3, DraftIssue.value),
      ('pie\n  "A" : 1\n  "B" : -2', 3, DraftIssue.value),
      ('pie\n  "A" : 1\n  B : 2', 3, DraftIssue.syntaxError),
      ('pie\n  "A" : many', 2, DraftIssue.syntaxError),
      ('pie\n  %% why\n  "A" : 1', 2, DraftIssue.comment),
      ('flowchart TD\n  A\n  B["a#10;b"]', 3, DraftIssue.notEquivalent),
      ('classDiagram\n  A <|-- B', 1, DraftIssue.wrongKind),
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
        'flowchart TD\n  A --> B\n  B ---> A\n  direction LR',
      );
      expect(read.line, 3);
      expect(read.issue, DraftIssue.edge);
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
        final body = random.nextInt(10) == 0
            ? _fixture(pick(random, _fixtures))
            : writeDraft(
                [
                  randomPie(random),
                  randomFlowchart(random),
                  randomSequence(random),
                ][random.nextInt(3)],
              );
        final cut = random.nextInt(body.length + 1);
        final lines = body.split('\n');
        final line = random.nextInt(lines.length);
        final mutated = switch (random.nextInt(6)) {
          3 => ([...lines]..removeAt(line)).join('\n'),
          4 => ([
            ...lines,
          ]..insert(random.nextInt(lines.length), lines[line])).join('\n'),
          5 =>
            ([...lines]
                  ..removeAt(line)
                  ..insert(random.nextInt(lines.length), lines[line]))
                .join('\n'),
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
          if (read.issue == DraftIssue.notEquivalent) {
            expect(
              read.detail,
              matches('#0*1[03];|^(?:click|links?|properties|details) '),
              reason: mutated,
            );
          }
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
  expect(_signature(body), isNotNull, reason: body);
  expect(bodySignature(writeDraft(draft)), bodySignature(body), reason: body);
}
