// The diagram builder's drafts (#1415): ids, edits that return new drafts,
// and what removing a step or a participant takes with it.
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/diagrams/builder/arrow_draft.dart';
import 'package:niman/src/diagrams/builder/draft_ids.dart';
import 'package:niman/src/diagrams/builder/draft_text.dart';
import 'package:niman/src/diagrams/builder/flowchart_draft.dart';
import 'package:niman/src/diagrams/builder/pie_draft.dart';
import 'package:niman/src/diagrams/builder/sequence_draft.dart';
import 'package:niman/src/diagrams/builder/sequence_item_draft.dart';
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
      expect((sequence.updateItem(0, extra)).items.first, extra);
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

  group('pie', () {
    final pie = const PieDraft()
        .addSlice(label: 'a', value: 1)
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
