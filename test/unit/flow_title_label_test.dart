// The two open items of the flowchart layout (#1482): a subgraph's box is
// never narrower than its title, and a label on a crowded curve is put
// beside nodes, not over them.
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/diagrams/diagram_layout.dart';
import 'package:niman/src/diagrams/diagram_style.dart';
import 'package:niman/src/diagrams/flow_subgraph_boxes.dart';
import 'package:niman/src/diagrams/flowchart_layout.dart';
import 'package:niman/src/diagrams/mermaid_parser.dart';

const DiagramStyle _style = DiagramStyle();

DiagramLayout _layout(String source) =>
    layoutFlowchart((parseMermaid(source) as MermaidFlowchart).chart, _style);

void main() {
  group("a subgraph's title", () {
    for (final direction in ['TD', 'BT', 'LR', 'RL']) {
      test('is inside a box wide enough for it, drawn $direction', () {
        final layout = _layout(
          'flowchart $direction\n'
          'subgraph S1 [A rather long title for the subgraph box]\n'
          'A --> B\n'
          'end\n'
          'subgraph S2 [Another title, as long as the first]\n'
          'C\n'
          'end\n'
          'B --> C\n',
        );
        expect(layout.subgraphs, hasLength(2));
        for (final sub in layout.subgraphs) {
          expect(
            sub.rect.width,
            greaterThanOrEqualTo(subgraphTitleWidth(sub.title, _style) - 0.5),
            reason: '${sub.title} in $direction',
          );
          expect(
            sub.rect.contains(sub.titleRect.topLeft) &&
                sub.rect.contains(sub.titleRect.bottomRight),
            isTrue,
            reason: 'the title is inside its box',
          );
        }
        // Widened, the boxes still do not meet.
        final [first, second] = [for (final s in layout.subgraphs) s.rect];
        expect(first.overlaps(second), isFalse, reason: direction);
      });
    }

    test('widens the box it is in, a nested title as well', () {
      final layout = _layout(
        'flowchart TD\n'
        'subgraph Outer [Outer]\n'
        'subgraph Inner [An inner title much wider than anything it holds]\n'
        'A\n'
        'end\n'
        'end\n',
      );
      final boxes = {for (final s in layout.subgraphs) s.title: s.rect};
      final inner = boxes['An inner title much wider than anything it holds']!;
      final outer = boxes['Outer']!;
      expect(
        inner.width,
        greaterThanOrEqualTo(
          subgraphTitleWidth(
            'An inner title much wider than anything it holds',
            _style,
          ),
        ),
      );
      expect(outer.left, lessThanOrEqualTo(inner.left));
      expect(outer.right, greaterThanOrEqualTo(inner.right));
    });

    test('leaves a box already wide enough as it was', () {
      const source =
          'flowchart TD\n'
          'subgraph S [Short]\n'
          'A[A node with a label wider than the title above it] --> B\n'
          'end\n';
      final layout = _layout(source);
      final node = layout.nodes.first.rect;
      final box = layout.subgraphs.single.rect;
      // The box is the node's width and its pads, nothing more.
      expect(box.width, lessThan(node.width + 2 * _style.subgraphPadding + 4));
    });
  });

  group('an edge label', () {
    // Three labelled edges between the same pair, and cycles round them:
    // nowhere along their curves is clear of the nodes.
    const crowded =
        'flowchart LR\n'
        'N2[Node number 2] -->|label x| N8[Node number 8]\n'
        'N7[Node number 7] -->|label xxxxx| N2\n'
        'N1[Node number 1] -->|label xxxx| N0[Node number 0]\n'
        'N4[Node number 4] --> N2\n'
        'N4 -->|label xx| N2\n'
        'N5[Node number 5] -->|label xxxxxxxxx| N3[Node number 3]\n'
        'N6[Node number 6] -->|label x| N8\n'
        'N8 -->|label xxxxxxxxxxxx| N7\n'
        'N7 --> N6\n'
        'N1 -->|label xxxxxxxx| N7\n'
        'N1 --> N6\n'
        'N1 -->|label xxxxx| N6\n'
        'N9[Node number 9] -->|label xx| N7\n';

    test('on a crowded curve is not left over a node', () {
      final layout = _layout(crowded);
      for (final edge in layout.edges) {
        final box = edge.labelBox;
        if (box == null) continue;
        final drawn = box.inflate(_style.edgeLabelPadding.left);
        for (final node in layout.nodes) {
          expect(
            node.rect.overlaps(drawn),
            isFalse,
            reason: '${edge.edge.from} -> ${edge.edge.to}',
          );
        }
      }
    });

    test('still sits on its curve, or touching it, where it had to move', () {
      final layout = _layout(crowded);
      for (final edge in layout.edges) {
        final box = edge.labelBox;
        if (box == null) continue;
        var near = double.infinity;
        for (var i = 0; i <= 200; i++) {
          final point = edge.at(i / 200);
          // The distance from the point to the box, 0 inside it.
          final dx =
              (box.left - point.dx).clamp(0, double.infinity) +
              (point.dx - box.right).clamp(0, double.infinity);
          final dy =
              (box.top - point.dy).clamp(0, double.infinity) +
              (point.dy - box.bottom).clamp(0, double.infinity);
          near = near < Offset(dx.toDouble(), dy.toDouble()).distance
              ? near
              : Offset(dx.toDouble(), dy.toDouble()).distance;
        }
        expect(near, lessThan(_style.edgeLabelPadding.left + 3));
      }
    });
  });
}
