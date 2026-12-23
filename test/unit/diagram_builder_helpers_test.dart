// The small pure pieces of the diagram builder's UI (#1415): which part a tap
// lands on, the view that keeps it in sight, how a slice value reads, row
// identity, where the + handles stand and the edit that writes the fence.

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/diagrams/builder/arrow_draft.dart';
import 'package:niman/src/diagrams/builder/diagram_draft.dart';
import 'package:niman/src/diagrams/builder/draft_part.dart';
import 'package:niman/src/diagrams/builder/draft_read.dart';
import 'package:niman/src/diagrams/builder/draft_reader.dart';
import 'package:niman/src/diagrams/builder/draft_targets.dart';
import 'package:niman/src/diagrams/builder/draft_writer.dart';
import 'package:niman/src/diagrams/builder/flowchart_draft.dart';
import 'package:niman/src/diagrams/builder/flowchart_groups.dart';
import 'package:niman/src/diagrams/builder/pie_draft.dart';
import 'package:niman/src/diagrams/builder/sequence_draft.dart';
import 'package:niman/src/diagrams/builder/sequence_item_draft.dart';
import 'package:niman/src/diagrams/builder/slice_draft.dart';
import 'package:niman/src/diagrams/builder/slice_value.dart';
import 'package:niman/src/diagrams/builder/step_draft.dart';
import 'package:niman/src/diagrams/diagram_result.dart';
import 'package:niman/src/diagrams/diagram_style.dart';
import 'package:niman/src/editor/diagram_starters.dart';
import 'package:niman/src/ui/diagram_builder/handle_centers.dart';
import 'package:niman/src/ui/diagram_builder/preview_view.dart';
import 'package:niman/src/ui/diagram_builder/row_keys.dart';

DiagramReady _drawn(String source) =>
    resolveDiagram(source, const DiagramStyle()) as DiagramReady;

void main() {
  group('draft targets', () {
    /// [source] read back, with where its parts are drawn.
    (DiagramDraft, List<DraftTarget>) drawn(String source) {
      final draft = (readDraft(source) as DraftOk).draft;
      return (draft, draftTargets(draft, _drawn(writeDraft(draft)).drawing));
    }

    test('a flowchart gives a box for each step, and a tap names it', () {
      final (_, targets) = drawn('flowchart TD\n  A["One"] --> B["Two"]');
      for (final id in ['A', 'B']) {
        final target = draftTargetOf(targets, DraftBox(id))!;
        expect(draftTargetAt(targets, target.rect.center), DraftBox(id));
      }
      expect(draftTargetAt(targets, const Offset(-50, -50)), isNull);
    });

    test('an arrow is taken along its whole path, as far as the reach', () {
      final (_, targets) = drawn(
        'flowchart TD\n  A["One"] --> B["Two"]\n  A -->|"yes"| C["Three"]',
      );
      for (final index in [0, 1]) {
        final arrow = draftTargetOf(targets, DraftRow(index))!;
        for (final share in [0.25, 0.5, 0.75]) {
          final on = arrow.line[(arrow.line.length * share).round()];
          expect(draftTargetAt(targets, on, reach: 1), DraftRow(index));
        }
      }
      final first = draftTargetOf(targets, const DraftRow(0))!;
      final middle = first.line[first.line.length ~/ 2];
      final beside = middle + const Offset(-10, 0);
      expect(draftTargetAt(targets, beside, reach: 4), isNull);
      expect(draftTargetAt(targets, beside, reach: 12), const DraftRow(0));
      // Its label is its own too, and a box wins over a line that ends on it.
      final labelled = draftTargetOf(targets, const DraftRow(1))!;
      expect(draftTargetAt(targets, labelled.rect.center), const DraftRow(1));
      final box = draftTargetOf(targets, const DraftBox('A'))!.rect;
      expect(
        draftTargetAt(targets, box.bottomCenter - const Offset(0, 2), reach: 9),
        const DraftBox('A'),
      );
    });

    test('a hidden arrow has a place, and nothing to tap', () {
      final (_, targets) = drawn('flowchart TD\n  A["One"] ~~~ B["Two"]');
      final arrow = draftTargetOf(targets, const DraftRow(0))!;
      expect(arrow.line, isNotEmpty);
      expect(draftTargetAt(targets, arrow.rect.center, reach: 20), isNull);
    });

    test('a sequence gives the participants, the messages and the notes, '
        'each by its row', () {
      final (_, targets) = drawn(
        'sequenceDiagram\n  Alice->>Bob: Hi\n  Note over Bob: Thinks\n'
        '  Bob->>Bob: Hm\n  Bob-->>Alice:',
      );
      final alice = targets.where((t) => t.part == const DraftBox('Alice'));
      expect(alice, hasLength(2), reason: 'at the top and at the foot');
      expect(
        draftTargetOf(targets, const DraftBox('Alice')),
        same(alice.first),
      );
      expect(alice.first.rect.top, lessThan(alice.last.rect.top));
      double top(int index) =>
          draftTargetOf(targets, DraftRow(index))!.bounds.top;
      for (var i = 0; i < 4; i++) {
        final target = draftTargetOf(targets, DraftRow(i))!;
        if (i > 0) expect(top(i), greaterThan(top(i - 1)));
        final at = target.rect.isEmpty
            ? target.line.first + (target.line.last - target.line.first) * 0.4
            : target.rect.center;
        expect(draftTargetAt(targets, at, reach: 2), DraftRow(i));
      }
    });

    test('an arrow dragged to a participant reaches it anywhere on its '
        'lifeline, and to a step only on its box', () {
      bool any(String id) => true;
      final (_, sequence) = drawn('sequenceDiagram\n  Alice->>Bob: Hi');
      final bob = draftTargetOf(sequence, const DraftBox('Bob'))!.rect;
      expect(draftBoxAt(sequence, bob.center, offers: any), 'Bob');
      expect(
        draftBoxAt(
          sequence,
          bob.bottomCenter + const Offset(0, 9),
          offers: any,
        ),
        'Bob',
      );
      expect(
        draftBoxAt(sequence, bob.topRight + const Offset(9, 9), offers: any),
        isNull,
      );
      final (_, chart) = drawn('flowchart TD\n  A["One"] --> B["Two"]');
      final box = draftTargetOf(chart, const DraftBox('B'))!.rect;
      expect(draftBoxAt(chart, box.center, offers: any), 'B');
      expect(
        draftBoxAt(chart, box.topCenter - const Offset(0, 9), offers: any),
        isNull,
      );
    });

    test('a group is taken where nothing in it is, the inner one first', () {
      final (draft, targets) = drawn(
        'flowchart TD\n  subgraph S["Outer"]\n  A --> B\n'
        '  subgraph T["Inner"]\n  C\n  end\n  end\n  A --> C\n  A --> D',
      );
      for (final id in ['S', 'T']) {
        final group = draftTargetOf(targets, DraftBox(id))!;
        expect(group.isFrame, isTrue);
        expect(group.rect.contains(group.face.center), isTrue);
        expect(
          draftTargetAt(targets, group.rect.topLeft + const Offset(3, 3)),
          DraftBox(id),
        );
      }
      final step = draftTargetOf(targets, const DraftBox('C'))!.rect;
      expect(draftTargetAt(targets, step.center), const DraftBox('C'));
      final inner = draftTargetOf(targets, const DraftBox('T'))!.rect;
      final corner = inner.topLeft + const Offset(3, 3);
      final chart = draft as FlowchartDraft;
      String? from(String id, Offset at) =>
          draftBoxAt(targets, at, offers: (to) => chart.canJoin(id, to));
      expect(from('D', corner), 'T');
      expect(from('A', corner), 'T');
      expect(from('C', corner), isNull, reason: 'it is in both');
      expect(from('D', step.center), 'C');
    });

    test("a sequence's blocks, sections and boxes are each their row", () {
      final (draft, targets) = drawn(
        'sequenceDiagram\n  box Aqua Us\n  participant A\n  end\n'
        '  participant B\n  autonumber\n  loop l\n  end\n'
        '  alt one\n  opt in\n  A->>B: x\n  end\n  else two\n'
        '  rect pink\n  rect red\n  B->>A: y\n  end\n  end\n  else\n'
        '  Note over A: n\n  end\n  par p\n  A->>B: z\n  and q\n  end',
      );
      final items = (draft as SequenceDraft).items;
      var last = double.negativeInfinity;
      for (final (i, item) in items.indexed) {
        final target = draftTargetOf(targets, DraftRow(i));
        if (item is BlockEndDraft || item is AutonumberDraft) {
          expect(target, isNull);
          continue;
        }
        expect(target, isNotNull, reason: '$item');
        final top = target!.bounds.top;
        expect(top, greaterThan(last), reason: '$item');
        last = top;
        final at = switch (item) {
          BlockDraft() => target.rect.topLeft + const Offset(2, 2),
          SectionDraft() => target.face.center,
          _ => null,
        };
        if (at == null) continue;
        expect(draftTargetAt(targets, at), DraftRow(i), reason: '$item');
      }
      final box = draftTargetOf(targets, DraftBox(draft.boxes.single.id))!;
      expect(draftTargetAt(targets, box.face.center), box.part);
    });

    test('a pie gives its title and each slice, by the legend and on the '
        'pie', () {
      final (_, targets) = drawn('pie title Pets\n  "A" : 3\n  "B" : 1');
      expect(targets.first.part, const DraftTitle());
      final legend = draftTargetOf(targets, const DraftRow(1))!;
      expect(draftTargetAt(targets, legend.rect.center), const DraftRow(1));
      final slices = targets.where((t) => t.area.isNotEmpty).toList();
      expect(slices.map((t) => t.part), const [DraftRow(0), DraftRow(1)]);
      // B is the last quarter: up and to the left of the centre.
      final centre = slices.first.area.first;
      expect(
        draftTargetAt(targets, centre + const Offset(-20, -20)),
        const DraftRow(1),
      );
    });

    test('the slices a pie draws as one are none of them', () {
      final rows = [for (var i = 0; i < 11; i++) '  "S$i" : 1'];
      final (_, targets) = drawn(['pie', ...rows].join('\n'));
      expect(draftTargetOf(targets, const DraftRow(6)), isNotNull);
      expect(draftTargetOf(targets, const DraftRow(7)), isNull);
    });

    test('where boxes overlap the later one wins', () {
      const targets = [
        DraftTarget(part: DraftBox('under'), rect: Rect.fromLTWH(0, 0, 10, 10)),
        DraftTarget(part: DraftBox('over'), rect: Rect.fromLTWH(5, 5, 10, 10)),
      ];
      expect(
        draftTargetAt(targets, const Offset(7, 7)),
        const DraftBox('over'),
      );
      expect(
        draftTargetAt(targets, const Offset(2, 2)),
        const DraftBox('under'),
      );
    });
  });

  group('the view', () {
    const viewport = Size(400, 300);
    Rect seen(Matrix4 view, Rect rect) => MatrixUtils.transformRect(view, rect);

    test('fits a large drawing whole, and leaves a small one its size', () {
      final large = fitView(viewport, const Size(2000, 500));
      final shown = seen(large, Offset.zero & const Size(2000, 500));
      expect(shown.width, closeTo(376, 0.01));
      expect(shown.center.dx, closeTo(200, 0.01));
      expect(shown.center.dy, closeTo(150, 0.01));
      expect(
        fitView(viewport, const Size(100, 100)).getMaxScaleOnAxis(),
        closeTo(1, 1e-9),
      );
    });

    test('leaves the handles their room, less of it where there is little', () {
      double width(Size viewport) => seen(
        fitView(viewport, const Size(1000, 50), handles: true),
        Offset.zero & const Size(1000, 50),
      ).width;
      expect(width(viewport), closeTo(400 - 92, 0.01));
      expect(width(const Size(120, 300)), closeTo(120 - 40, 0.01));
    });

    test('keeps a part the layout moved where it was seen', () {
      final view = Matrix4.diagonal3Values(2, 2, 1);
      const before = Rect.fromLTWH(60, 50, 40, 20);
      const now = Rect.fromLTWH(560, 350, 60, 20);
      final next = followView(view, viewport, now: now, before: before);
      expect(seen(next, now).center, seen(view, before).center);
      expect(next.getMaxScaleOnAxis(), 2);
    });

    test('brings one out of sight in, and leaves one in sight alone', () {
      final view = Matrix4.identity();
      const inside = Rect.fromLTWH(150, 100, 60, 30);
      expect(followView(view, viewport, now: inside), view);
      const outside = Rect.fromLTWH(900, -500, 60, 30);
      final next = seen(followView(view, viewport, now: outside), outside);
      expect((Offset.zero & viewport).contains(next.topLeft), isTrue);
      expect((Offset.zero & viewport).contains(next.bottomRight), isTrue);
    });

    test('centres one too large for it, unless it fills it already', () {
      final view = Matrix4.identity();
      const wide = Rect.fromLTWH(500, 100, 900, 30);
      final next = followView(view, viewport, now: wide);
      expect(seen(next, wide).center.dx, closeTo(200, 0.01));
      const filling = Rect.fromLTWH(-300, 100, 900, 30);
      expect(followView(view, viewport, now: filling), view);
    });
  });

  group('slice values', () {
    test('a whole number is written without .0', () {
      expect(formatSliceValue(6), '6');
      expect(formatSliceValue(2.5), '2.5');
      expect(formatSliceValue(0), '0');
    });

    test('a comma counts as a point, and what is not a number is null', () {
      expect(parseSliceValue('7,5'), 7.5);
      expect(parseSliceValue(' 3 '), 3);
      expect(parseSliceValue(''), isNull);
      expect(parseSliceValue('abc'), isNull);
      expect(parseSliceValue('Infinity'), isNull);
    });

    test('the total counts only what draws, and shows no float drift', () {
      expect(formatSliceTotal([6, 4, 2]), '12');
      expect(formatSliceTotal([0.1, 0.2]), '0.3');
      expect(formatSliceTotal([5, 0, -3]), '5');
    });
  });

  group('row keys', () {
    const pie = PieDraft(
      slices: [
        SliceDraft(label: 'a', value: 1),
        SliceDraft(label: 'b', value: 2),
        SliceDraft(label: 'c', value: 3),
      ],
    );
    List<int> keysOf(RowKeys keys) => [
      for (var i = 0; i < keys.length; i++) keys[i],
    ];

    test('they follow a move, a removal and an addition', () {
      final keys = RowKeys(pie.slices);
      expect(keysOf(keys), [0, 1, 2]);
      final moved = pie.moveSlice(0, 2);
      keys.follow(moved.slices);
      expect(keysOf(keys), [1, 2, 0]);
      final removed = moved.removeSlice(1);
      keys.follow(removed.slices);
      expect(keysOf(keys), [1, 0]);
      keys.follow(removed.addSlice().slices);
      expect(keysOf(keys), [1, 0, 3]);
    });

    test('an edited row keeps its key, and so does one an undo puts back '
        'as it was', () {
      final keys = RowKeys(pie.slices);
      final edited = pie.updateSlice(1, label: 'B');
      keys.follow(edited.slices);
      expect(keysOf(keys), [0, 1, 2]);
      keys.follow(pie.slices);
      expect(keysOf(keys), [0, 1, 2]);
    });

    test('several rows gone at once leave the others their keys', () {
      const chart = FlowchartDraft(
        steps: [
          StepDraft(id: 'A', label: ''),
          StepDraft(id: 'B', label: ''),
          StepDraft(id: 'C', label: ''),
        ],
        arrows: [
          ArrowDraft(from: 'A', to: 'B'),
          ArrowDraft(from: 'A', to: 'C'),
          ArrowDraft(from: 'B', to: 'C'),
        ],
      );
      final keys = RowKeys(chart.arrows)..follow(chart.removeStep('B').arrows);
      expect(keysOf(keys), [1]);
    });

    test('of two rows that are one object each keeps its own', () {
      const twin = SliceDraft(label: 'a', value: 1);
      final keys = RowKeys(const [twin, twin])..follow(const [twin, twin]);
      expect(keysOf(keys), [0, 1]);
      keys.follow([
        ...const [twin, twin],
        twin,
      ]);
      expect(keysOf(keys), [0, 1, 2]);
    });
  });

  group('handles', () {
    const box = Rect.fromLTWH(100, 100, 80, 40);
    const viewport = Size(400, 300);

    test('one stands on the side the chart runs towards', () {
      expect(
        handleCenters(box, FlowchartDirection.down, viewport).after.dy,
        greaterThan(box.bottom),
      );
      expect(
        handleCenters(box, FlowchartDirection.up, viewport).after.dy,
        lessThan(box.top),
      );
      expect(
        handleCenters(box, FlowchartDirection.right, viewport).after.dx,
        greaterThan(box.right),
      );
      expect(
        handleCenters(box, FlowchartDirection.left, viewport).after.dx,
        lessThan(box.left),
      );
    });

    test('the other stands across it', () {
      for (final direction in FlowchartDirection.values) {
        final centers = handleCenters(box, direction, viewport);
        final vertical =
            direction == FlowchartDirection.down ||
            direction == FlowchartDirection.up;
        expect(
          vertical
              ? centers.beside.dx > box.right
              : centers.beside.dy > box.bottom,
          isTrue,
          reason: '$direction',
        );
        expect(centers.beside, isNot(centers.after));
      }
    });

    test('where the preview ends, one stands on the other side, off the '
        'box', () {
      const low = Rect.fromLTWH(300, 250, 90, 40);
      final centers = handleCenters(low, FlowchartDirection.down, viewport);
      expect(centers.after.dy, lessThan(low.top - 24));
      expect(centers.beside.dx, lessThan(low.left - 24));
    });
  });

  group('insertDiagramFence', () {
    const selection = TextSelection.collapsed(offset: 5);

    test('goes on lines of its own, the caret on the line after it', () {
      final edit = insertDiagramFence(
        text: 'Intro\nOutro',
        selection: selection,
        body: 'pie\n  "A" : 1',
      );
      expect(edit.text, 'Intro\n\n```mermaid\npie\n  "A" : 1\n```\n\nOutro');
      expect(edit.selection.isCollapsed, isTrue);
      expect(edit.text.substring(edit.selection.baseOffset), '\nOutro');
    });

    test('at the end of the note it makes the line the caret stands on', () {
      final edit = insertDiagramFence(
        text: 'Intro',
        selection: selection,
        body: 'pie\n  "A" : 1',
      );
      expect(edit.text, 'Intro\n\n```mermaid\npie\n  "A" : 1\n```\n');
      expect(edit.selection.baseOffset, edit.text.length);
    });

    test('in an empty note it is the note', () {
      final edit = insertDiagramFence(
        text: '',
        selection: const TextSelection.collapsed(offset: 0),
        body: 'pie\n  "A" : 1',
      );
      expect(edit.text, '```mermaid\npie\n  "A" : 1\n```\n');
      expect(edit.selection.baseOffset, edit.text.length);
    });
  });
}
