// The diagram builder's drafts (#1415): ids, edits that return new drafts,
// and what removing a step or a participant takes with it.
import 'dart:math';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/diagrams/builder/arrow_draft.dart';
import 'package:niman/src/diagrams/builder/draft_colour.dart';
import 'package:niman/src/diagrams/builder/draft_ids.dart';
import 'package:niman/src/diagrams/builder/draft_text.dart';
import 'package:niman/src/diagrams/builder/flowchart_colours.dart';
import 'package:niman/src/diagrams/builder/flowchart_draft.dart';
import 'package:niman/src/diagrams/builder/flowchart_groups.dart';
import 'package:niman/src/diagrams/builder/look_draft.dart';
import 'package:niman/src/diagrams/builder/pie_draft.dart';
import 'package:niman/src/diagrams/builder/sequence_boxes.dart';
import 'package:niman/src/diagrams/builder/sequence_draft.dart';
import 'package:niman/src/diagrams/builder/sequence_item_draft.dart';
import 'package:niman/src/diagrams/builder/sequence_rows.dart';
import 'package:niman/src/diagrams/builder/step_draft.dart';
import 'package:niman/src/diagrams/mermaid_lines.dart';

import 'diagram_builder_support.dart';

void main() {
  group('ids', () {
    test('run A to Z, then AA, AB', () {
      final used = <String>[];
      for (var i = 0; i < 30; i++) {
        used.add(nextDraftId(used));
      }
      expect(used.take(3), ['A', 'B', 'C']);
      expect(used[25], 'Z');
      expect(used.skip(26), ['AA', 'AB', 'AC', 'AD']);
      expect(nextDraftId(['A', 'B', 'D']), 'C');
    });

    test('never a keyword, and never one in use', () {
      final all = <String>{};
      for (var i = 0; i < 1500; i++) {
        final id = nextDraftId(all);
        expect(reservedDraftIds, isNot(contains(id.toLowerCase())));
        expect(all.add(id), isTrue);
        expect(isDraftId(id), isTrue);
      }
    });

    test('what an id may be', () {
      expect(isDraftId('A1'), isTrue);
      expect(isDraftId('web_2'), isTrue);
      expect(isDraftId('café'), isTrue);
      expect(isDraftId(''), isFalse);
      expect(isDraftId('web-server'), isFalse);
      expect(isDraftId('a b'), isFalse);
      expect(isDraftId('END'), isFalse);
      expect(isDraftId('Class'), isFalse);
    });
  });

  group('flowchart', () {
    final chart = const FlowchartDraft()
        .addStep(label: 'Start')
        .addStepAfter('A', label: 'Middle', arrowLabel: 'go')
        .addStepAfter('B', label: 'End');

    test('a step added after another is joined to it', () {
      expect(chart.steps.map((s) => s.id), ['A', 'B', 'C']);
      expect(chart.arrows, const [
        ArrowDraft(from: 'A', to: 'B', label: 'go'),
        ArrowDraft(from: 'B', to: 'C'),
      ]);
    });

    test('renaming a label keeps the id and the arrows', () {
      final renamed = chart.updateStep('B', label: 'Changed');
      expect(renamed.step('B')!.label, 'Changed');
      expect(renamed.steps.map((s) => s.id), ['A', 'B', 'C']);
      expect(renamed.arrows, chart.arrows);
      expect(chart.step('B')!.label, 'Middle');
    });

    test('removing a step removes its arrows, and ids are not reused up', () {
      final removed = chart.removeStep('B');
      expect(removed.steps.map((s) => s.id), ['A', 'C']);
      expect(removed.arrows, isEmpty);
      expect(removed.addStep().steps.last.id, 'B');
    });

    test('steps and arrows move to the index they end at', () {
      expect(chart.moveStep(0, 2).steps.map((s) => s.id), ['B', 'C', 'A']);
      expect(chart.moveStep(2, 0).steps.map((s) => s.id), ['C', 'A', 'B']);
      expect(chart.moveArrow(0, 1).arrows.first.from, 'B');
    });

    test('arrows are edited by index', () {
      final edited = chart.updateArrow(
        1,
        chart.arrows[1].copyWith(label: 'x', line: ArrowLine.dotted),
      );
      expect(edited.arrows[1].label, 'x');
      expect(edited.arrows[1].line, ArrowLine.dotted);
      expect(edited.removeArrow(0).arrows, [edited.arrows[1]]);
      expect(chart.arrows[1].label, isNull);
    });

    test('a draft is not changed by an edit', () {
      expect(
        () => chart.steps.add(const StepDraft(id: 'Z', label: '')),
        throwsUnsupportedError,
      );
      expect(
        chart.withDirection(FlowchartDirection.left).direction,
        FlowchartDirection.left,
      );
      expect(chart.direction, FlowchartDirection.down);
    });

    test('drafts compare by value', () {
      final again = const FlowchartDraft()
          .addStep(label: 'Start')
          .addStepAfter('A', label: 'Middle', arrowLabel: 'go')
          .addStepAfter('B', label: 'End');
      expect(again, chart);
      expect(again.hashCode, chart.hashCode);
      expect(chart.updateStep('A', shape: StepShape.pill), isNot(chart));
    });
  });

  group('groups', () {
    // A and B in one, C in a group inside it, D outside.
    final chart = const FlowchartDraft()
        .addStep()
        .addStep()
        .addStep()
        .addStep()
        .groupStep('A', title: 'Outer')
        .withStepIn('B', 'E')
        .addGroup(title: 'Inner', parent: 'E')
        .withStepIn('C', 'F')
        .addArrow(const ArrowDraft(from: 'D', to: 'F'))
        .addArrow(const ArrowDraft(from: 'D', to: 'E'))
        .addArrow(const ArrowDraft(from: 'A', to: 'C'));

    test('hold steps and other groups', () {
      expect(chart.groups.map((g) => (g.id, g.parent)), [
        ('E', null),
        ('F', 'E'),
      ]);
      expect(chart.groupsIn('E'), {'E', 'F'});
      expect(chart.stepsIn('E'), 3);
      expect(chart.arrowEnds, ['A', 'B', 'C', 'D', 'E', 'F']);
      expect(chart.addGroup().arrowEnds, isNot(contains('G')));
      expect(chart.addStepAfter('C').steps.last.group, 'F');
      expect(chart.addStepAfter('F').steps.last.group, 'E');
      expect(chart.addStepAfter('E').steps.last.group, isNull);
      // Not a group and what is in it, however deep.
      expect(chart.canJoin('A', 'F'), isTrue);
      expect(chart.canJoin('A', 'E'), isFalse);
      expect(chart.canJoin('F', 'E'), isFalse);
      expect(chart.canJoin('E', 'C'), isFalse);
      expect(chart.canJoin('D', 'E'), isTrue);
      expect(chart.canJoin('D', 'D'), isTrue);
    });

    test('a group taken out leaves what it held where the group was', () {
      final removed = chart.removeGroup('E');
      expect(removed.steps.map((s) => s.group), [null, null, 'F', null]);
      expect(removed.group('F')!.parent, isNull);
      expect(removed.arrows.map((a) => a.to), ['F', 'C']);
      expect(chart.removeGroup('F').step('C')!.group, 'E');
    });

    test('a group left with no step loses the arrows that name it', () {
      for (final emptied in [
        chart.removeStep('C'),
        chart.withStepIn('C', null),
      ]) {
        expect(emptied.group('F'), isNotNull);
        expect(emptied.arrows.map((a) => a.to), isNot(contains('F')));
        expect(emptied.arrows.map((a) => a.to), contains('E'));
      }
      expect(chart.withGroupIn('F', null).arrows.map((a) => a.to), [
        'F',
        'E',
        'C',
      ]);
    });

    test('a step is copied with its group and its look', () {
      final styled = chart
          .withColour('C', DraftColour.red.set)
          .duplicateStep('C');
      final copy = styled.steps.last;
      expect((copy.id, copy.group, copy.label), ('G', 'F', ''));
      expect(styled.colourOf('G')!.ready, DraftColour.red);
      expect(styled.arrows, chart.arrows);
    });

    test('an arrow between a group and what is put in it goes', () {
      final joined = chart
          .addArrow(const ArrowDraft(from: 'D', to: 'E'))
          .addArrow(const ArrowDraft(from: 'D', to: 'F'));
      final moved = joined.withStepIn('D', 'E');
      expect(moved.arrows, contains(const ArrowDraft(from: 'D', to: 'F')));
      expect(
        moved.arrows,
        isNot(contains(const ArrowDraft(from: 'D', to: 'E'))),
      );
      expect(moved.arrows, hasLength(joined.arrows.length - 2));
    });

    test('what an edit leaves alone is the same object', () {
      final moved = chart.withStepIn('D', 'E');
      expect(identical(moved.step('A'), chart.step('A')), isTrue);
      expect(identical(moved.arrows.last, chart.arrows.last), isTrue);
      expect(identical(moved.group('F'), chart.group('F')), isTrue);
    });
  });

  group('kept lines', () {
    final chart = const FlowchartDraft()
        .addStep(label: 'one')
        .addStep(label: 'two')
        .addStep(label: 'three')
        .copyWith(kept: ['%% header']);
    final commented = chart.copyWith(
      steps: [
        for (final step in chart.steps) step.copyWith(kept: ['%% ${step.id}']),
      ],
      arrows: const [
        ArrowDraft(from: 'A', to: 'B', kept: ['%% AB']),
        ArrowDraft(from: 'B', to: 'C', kept: ['%% BC']),
      ],
    );

    test('stay where they were when their statement goes', () {
      final less = commented.removeStep('B');
      expect(less.step('A')!.kept, ['%% A', '%% B']);
      expect(less.step('C')!.kept, ['%% C', '%% AB', '%% BC']);
      final first = commented.removeStep('A');
      expect(first.kept, ['%% header', '%% A']);
      expect(first.step('C')!.kept, ['%% C', '%% AB']);
    });

    test('go with their statement when it moves', () {
      expect(commented.moveStep(0, 2).steps.last.kept, ['%% A']);
      expect(commented.moveArrow(1, 0).arrows.first.kept, ['%% BC']);
    });

    test('a new id is none that a kept line names', () {
      final linked = chart.copyWith(kept: ['click D "x"', '%% E is free']);
      expect(linked.freshId, 'E');
    });
  });

  group('colours', () {
    const hot = 'fill:#f00,stroke-width:2px';
    final chart = const FlowchartDraft()
        .addStep()
        .addStep()
        .addStep()
        .groupStep('C')
        .copyWith(
          looks: const [
            ClassDefDraft(['hot', 'warm'], hot),
            ClassDefDraft(['wide'], 'stroke-width:4px'),
            ClassUseDraft(['A', 'B', 'D'], ['wide', 'hot'], kept: ['%% why']),
            StyleDraft('B', 'fill:tomato,stroke-dasharray:5 5'),
          ],
        );

    test('come from a style, from a class, or from nothing', () {
      expect(chart.colourClasses.keys, ['hot', 'warm']);
      expect(chart.colourOf('A')!.className, 'hot');
      expect(chart.colourOf('A')!.shown, const Color(0xFFFF0000));
      expect(chart.colourOf('B')!.className, isNull);
      expect(chart.colourOf('B')!.ready, isNull);
      expect(chart.colourOf('B')!.shown, const Color(0xFFFF6347));
      expect(chart.colourOf('D')!.className, 'hot');
      expect(chart.colourOf('C'), isNull);
    });

    test('a ready one is found again, and None takes it away', () {
      for (final ready in DraftColour.values) {
        final coloured = chart.withColour('C', ready.set);
        expect(coloured.colourOf('C')!.ready, ready);
        expect(coloured.colourOf('C')!.shown, ready.color);
        expect(coloured.withColour('C', null), chart);
      }
    });

    test('only the colour changes: a width, a dash and a class stay', () {
      final blue = chart.withColour('B', DraftColour.blue.set);
      expect(blue.classesOf('B'), ['wide']);
      expect(blue.classesOf('A'), ['wide', 'hot']);
      expect(
        blue.looks.whereType<StyleDraft>().single.look,
        'fill:#dbeafe,stroke:#1d4ed8,color:#1e3a8a,stroke-dasharray:5 5',
      );
      final none = chart.withColour('A', null);
      expect(none.colourOf('A'), isNull);
      expect(none.classesOf('A'), ['wide']);
      expect(none.keptLines, ['%% why']);
    });

    test('a class of the chart takes the place of the colour', () {
      final step = chart.withColourClass('C', 'warm');
      expect(step.step('C')!.className, 'warm');
      expect(step.withColourClass('C', 'hot').classesOf('C'), ['hot']);
      final group = chart.withColourClass('D', 'warm');
      expect(group.classesOf('D'), ['wide', 'warm']);
      expect(group.colourOf('D')!.className, 'warm');
    });

    test('a free colour gets a border and a text that can be read', () {
      final dark = colourSetOf(const Color(0xFF102030));
      expect(dark.fill, '#102030');
      expect(dark.text, '#ffffff');
      expect(colourSetOf(const Color(0xFFEEEEEE)).text, '#000000');
      expect(chart.withColour('C', dark).colourOf('C')!.ready, isNull);
    });
  });

  group('sequence', () {
    final sequence = const SequenceDraft()
        .addParticipant(label: 'Alice')
        .addParticipant(label: 'Bob')
        .addParticipant(label: 'Cara')
        .addItem(const MessageDraft(from: 'A', to: 'B', text: 'hi'))
        .addItem(const MessageDraft(from: 'B', to: 'C', text: 'psst'))
        .addItem(
          const NoteDraft(
            placement: NotePlacement.over,
            participants: ['A', 'C'],
            text: 'x',
          ),
        )
        .addItem(const MessageDraft(from: 'A', to: 'A', text: 'self'));

    test('removing a participant removes what names it', () {
      final removed = sequence.removeParticipant('C');
      expect(removed.participants.map((p) => p.id), ['A', 'B']);
      expect(removed.items, const [
        MessageDraft(from: 'A', to: 'B', text: 'hi'),
        MessageDraft(from: 'A', to: 'A', text: 'self'),
      ]);
    });

    test('renaming a label changes no id and no message', () {
      final renamed = sequence.updateParticipant('B', label: 'Robert');
      expect(renamed.participant('B')!.label, 'Robert');
      expect(renamed.items, sequence.items);
    });

    test('items insert, move, update and remove by index', () {
      const extra = MessageDraft(from: 'C', to: 'A', text: 'new');
      expect(sequence.insertItem(1, extra).items[1], extra);
      expect(sequence.moveItem(0, 3).items.last, sequence.items.first);
      expect(sequence.updateItem(0, extra).items.first, extra);
      expect(sequence.removeItem(0).items, hasLength(3));
      expect(sequence.moveParticipant(2, 0).participants.map((p) => p.id), [
        'C',
        'A',
        'B',
      ]);
    });

    test('a participant with no text is drawn as its id', () {
      expect(
        const SequenceDraft().addParticipant(),
        const SequenceDraft().addParticipant(label: 'A'),
      );
    });
  });

  group('sequence rows', () {
    const hi = MessageDraft(from: 'A', to: 'B', text: 'hi');
    const bye = MessageDraft(from: 'B', to: 'A', text: 'bye');
    const loop = BlockDraft(kind: BlockKind.loop, label: 'l');
    const alt = BlockDraft(kind: BlockKind.alt, label: 'a');
    const other = SectionDraft('b');
    const end = BlockEndDraft();
    const note = KeptLineDraft('%% x');
    SequenceDraft of(List<SequenceItemDraft> items) => const SequenceDraft()
        .addParticipant()
        .addParticipant()
        .copyWith(items: items);

    test('know the block around them, and how deep they are', () {
      const items = [hi, alt, loop, hi, end, other, bye, end];
      final blocks = blocksOf(items);
      expect(blocks.keys, unorderedEquals([1, 2, 4, 5, 7]));
      expect(blocks[5], (open: 1, end: 7));
      expect(blocks[4], (open: 2, end: 4));
      expect(depthsOf(items), [0, 0, 1, 2, 1, 0, 1, 0]);
      expect(areBlocksWhole(items), isTrue);
      expect(areBlocksWhole(const [loop, other, end]), isFalse);
      expect(areBlocksWhole(const [end, loop]), isFalse);
      expect(areBlocksWhole(const [loop]), isFalse);
    });

    test('a block goes and what it held stays', () {
      final sequence = of(const [alt, hi, other, loop, bye, end, end, note]);
      expect(sequence.removeItem(0).items, [hi, loop, bye, end, note]);
      expect(sequence.removeItem(6).items, [hi, loop, bye, end, note]);
      expect(sequence.removeItem(3).items, [alt, hi, other, bye, end, note]);
      expect(sequence.removeItem(2).items, [
        alt,
        hi,
        loop,
        bye,
        end,
        end,
        note,
      ]);
    });

    test('move with the lines kept after them, a block whole', () {
      final sequence = of(const [hi, note, loop, bye, end, note, alt, end]);
      expect(sequence.moveItem(0, 1).items, [
        loop,
        hi,
        note,
        bye,
        end,
        note,
        alt,
        end,
      ]);
      expect(sequence.moveItem(2, 0).items, [
        loop,
        bye,
        end,
        note,
        hi,
        note,
        alt,
        end,
      ]);
      expect(sequence.moveItem(2, 3).items, [
        hi,
        note,
        alt,
        loop,
        bye,
        end,
        note,
        end,
      ]);
      // Up to the row above, not between it and its line.
      expect(sequence.moveItem(2, 1).items, sequence.moveItem(2, 0).items);
      expect(sequence.moveItem(1, 0).items, sequence.items);
      expect(sequence.moveItem(6, 7).items, sequence.items);
    });

    test('an end and a section move alone, and never out of their block', () {
      final sequence = of(const [alt, hi, other, end, bye]);
      expect(sequence.moveItem(3, 4).items, [alt, hi, other, bye, end]);
      expect(sequence.moveItem(2, 1).items, [alt, other, hi, end, bye]);
      expect(sequence.moveItem(2, 0).items, sequence.items);
      expect(sequence.moveItem(2, 4).items, sequence.items);
      expect(sequence.moveItem(3, 0).items, sequence.items);
    });

    test('are wrapped in a block, and given another section', () {
      final sequence = of(const [hi, note, loop, bye, end]);
      expect(sequence.wrapItem(0, BlockKind.alt, label: 'a').items, [
        alt,
        hi,
        note,
        end,
        loop,
        bye,
        end,
      ]);
      final (more, at) = sequence.wrapItem(2, BlockKind.alt).addSection(2);
      expect(at, 6);
      expect(more.items[at], const SectionDraft());
      expect(more.items, hasLength(8));
    });

    test('what ended an activation goes with what started it', () {
      const start = ActivationDraft('B', active: true);
      const stop = ActivationDraft('B', active: false);
      final marked = hi.marked(activates: true);
      final unmarked = bye.marked(deactivates: true);
      expect(of([start, hi, stop]).removeItem(0).items, [hi]);
      expect(of([marked, unmarked]).removeItem(0).items, [bye]);
      expect(of([marked, stop]).removeItem(1).items, [marked]);
      // One that was astray before stays, to be seen.
      expect(of([stop, start, hi]).removeItem(2).items, [stop, start]);
      expect(strayDeactivations([stop, marked, unmarked, unmarked]), {0, 3});
      expect(of([marked, bye]).removeParticipant('A').items, isEmpty);
    });
  });

  group('sequence boxes', () {
    // A, then B and C in a box, then D.
    final (first, box) = const SequenceDraft()
        .addParticipant()
        .addParticipant()
        .addParticipant()
        .addParticipant()
        .boxParticipant('B', colour: 'Aqua');
    final sequence = first.withParticipantIn('C', box);
    List<String> shown(SequenceDraft sequence) => [
      for (final p in sequence.participants)
        '${p.id}${p.box == null ? '' : '*'}',
    ];

    test('keep their participants side by side', () {
      expect(shown(sequence), ['A', 'B*', 'C*', 'D']);
      expect(shown(sequence.withParticipantIn('A', box)), [
        'B*',
        'C*',
        'A*',
        'D',
      ]);
      expect(shown(sequence.withParticipantIn('B', null)), [
        'A',
        'C*',
        'B',
        'D',
      ]);
      expect(shown(sequence.addParticipantAfter('B')), [
        'A',
        'B*',
        'E*',
        'C*',
        'D',
      ]);
    });

    test('a participant moved among them joins, and away leaves', () {
      expect(shown(sequence.moveParticipant(0, 1)), ['B*', 'A*', 'C*', 'D']);
      expect(shown(sequence.moveParticipant(1, 3)), ['A', 'C*', 'D', 'B']);
      expect(shown(sequence.moveParticipant(1, 2)), ['A', 'C*', 'B*', 'D']);
      final (two, _) = sequence.boxParticipant('D');
      // Alone in a box, it goes past the other.
      expect(two.moveParticipant(3, 2).participants.map((p) => p.id), [
        'A',
        'D',
        'B',
        'C',
      ]);
      expect(
        two
            .moveParticipant(3, 2)
            .moveParticipant(1, 2)
            .participants
            .map((p) => p.id),
        ['A', 'B', 'C', 'D'],
      );
      expect(two.moveParticipant(3, 1).participants.map((p) => p.id), [
        'A',
        'D',
        'B',
        'C',
      ]);
    });

    test('one deleted takes its links, which would add it again', () {
      final linked = sequence
          .copyWith(
            kept: ['link B: x @ y', '%% B'],
            participants: [
              for (final p in sequence.participants)
                p.copyWith(kept: ['link B: x @ y', 'links ${p.id}: {}']),
            ],
          )
          .addItem(const KeptLineDraft('details B: z'));
      expect(linked.removeParticipant('B').keptLines, [
        '%% B',
        'links A: {}',
        'links C: {}',
        'links D: {}',
      ]);
    });

    test('one left with nobody goes, and its kept lines stay', () {
      final kept = sequence.copyWith(
        boxes: [
          sequence.boxes.single.copyWith(
            kept: ['%% in'],
            keptAtEnd: ['%% out'],
          ),
        ],
      );
      final one = kept.removeParticipant('B');
      expect(one.boxes.single.kept, ['%% in']);
      final none = one.removeParticipant('C');
      expect(none.boxes, isEmpty);
      expect(none.participant('A')!.kept, ['%% in', '%% out']);
      final removed = kept.removeBox(box);
      expect(shown(removed), ['A', 'B', 'C', 'D']);
      expect(removed.participant('A')!.kept, ['%% in']);
      expect(removed.participant('C')!.kept, ['%% out']);
      expect(removed.boxes, isEmpty);
    });
  });

  group('pie', () {
    final pie = const PieDraft()
        .addSlice(label: 'a')
        .addSlice(label: 'b', value: 2)
        .addSlice(label: 'c', value: 3);

    test('slices edit by index', () {
      expect(pie.updateSlice(1, value: 5).slices[1].value, 5);
      expect(pie.updateSlice(1, label: 'z').slices[1].label, 'z');
      expect(pie.removeSlice(0).slices.map((s) => s.label), ['b', 'c']);
      expect(pie.moveSlice(0, 2).slices.map((s) => s.label), ['b', 'c', 'a']);
      expect(pie.withTitle('T').title, 'T');
      expect(pie.withShowData(showData: true).showData, isTrue);
    });

    test('a pie is complete with a slice above zero', () {
      expect(const PieDraft().isComplete, isFalse);
      expect(pie.isComplete, isTrue);
      expect(pie.updateSlice(0, value: 0).isComplete, isFalse);
      expect(pie.updateSlice(0, value: double.nan).isComplete, isFalse);
    });

    test('an empty title is none', () {
      expect(pie.withTitle(''), pie);
    });
  });

  test('text is escaped so that decoding gives it back', () {
    final random = Random(7);
    for (var i = 0; i < 5000; i++) {
      final text = nastyText(random);
      for (final pipe in [false, true]) {
        final written = encodeDraftText(text, pipe: pipe);
        final flat = text.replaceAll(RegExp(r'\r\n|\r|\n'), '<br/>');
        expect(decodeMermaidEntities(written), flat, reason: written);
        expect(written, isNot(contains('"')));
        expect(written, isNot(contains(';\n')));
        expect(written, isNot(contains('%%')));
      }
    }
  });
}
