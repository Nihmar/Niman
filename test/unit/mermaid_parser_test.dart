// The Mermaid flowchart parser (#530): the shapes, the edge spellings and,
// above all, the errors that name a line.
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/diagrams/diagram_style.dart';
import 'package:niman/src/diagrams/flow_model.dart';
import 'package:niman/src/diagrams/flowchart_layout.dart';
import 'package:niman/src/diagrams/mermaid_error.dart';
import 'package:niman/src/diagrams/mermaid_parser.dart';

Flowchart _chart(String source) =>
    (parseMermaid(source) as MermaidFlowchart).chart;

FlowNode _node(Flowchart chart, String id) =>
    chart.nodes.firstWhere((node) => node.id == id);

void main() {
  test('the header names the direction', () {
    expect(_chart('flowchart LR\nA --> B').direction, FlowDirection.leftRight);
    expect(_chart('graph BT\nA --> B').direction, FlowDirection.bottomUp);
  });

  test('a missing direction is top-down, as in Mermaid', () {
    expect(_chart('flowchart\nA --> B').direction, FlowDirection.topDown);
    expect(_chart('graph;A --> B').direction, FlowDirection.topDown);
  });

  test('an unknown direction is an error on line 1', () {
    expect(
      () => parseMermaid('flowchart XY\nA --> B'),
      throwsA(
        isA<MermaidParseException>()
            .having((e) => e.line, 'line', 1)
            .having((e) => e.message, 'message', contains('"XY"')),
      ),
    );
  });

  test('a missing header is an error', () {
    expect(
      () => parseMermaid('A --> B'),
      throwsA(
        isA<MermaidParseException>().having(
          (e) => e.message,
          'message',
          contains('"flowchart" or "graph"'),
        ),
      ),
    );
  });

  test('node shapes and labels are read', () {
    final chart = _chart(
      'flowchart TD\n'
      'A[Start]\n'
      'B(Decision)\n'
      'C([Stadium])\n'
      'D[[Sub]]\n'
      'E[(Store)]\n'
      'F((Circle))\n'
      'G{Diamond}\n'
      'H{{Hex}}\n'
      'I[/Para/]\n'
      'J[\\ParaAlt\\]\n'
      'K[/Trap\\]\n'
      'L[\\TrapAlt/]\n'
      'M>Flag]',
    );
    expect(_node(chart, 'A').shape, FlowNodeShape.rect);
    expect(_node(chart, 'A').label, 'Start');
    expect(_node(chart, 'B').shape, FlowNodeShape.round);
    expect(_node(chart, 'C').shape, FlowNodeShape.stadium);
    expect(_node(chart, 'D').shape, FlowNodeShape.subroutine);
    expect(_node(chart, 'E').shape, FlowNodeShape.database);
    expect(_node(chart, 'F').shape, FlowNodeShape.circle);
    expect(_node(chart, 'G').shape, FlowNodeShape.diamond);
    expect(_node(chart, 'H').shape, FlowNodeShape.hexagon);
    expect(_node(chart, 'I').shape, FlowNodeShape.parallelogram);
    expect(_node(chart, 'J').shape, FlowNodeShape.parallelogramAlt);
    expect(_node(chart, 'K').shape, FlowNodeShape.trapezoid);
    expect(_node(chart, 'L').shape, FlowNodeShape.trapezoidAlt);
    expect(_node(chart, 'M').shape, FlowNodeShape.asymmetric);
  });

  test('a node with no label carries its id', () {
    final chart = _chart('flowchart TD\nA --> B');
    expect(_node(chart, 'A').label, 'A');
  });

  test('edge spellings set the stroke and the caps', () {
    final chart = _chart(
      'flowchart TD\n'
      'A --> B\n'
      'B -.-> C\n'
      'C ==> D\n'
      'D --x E\n'
      'E o-- F\n'
      'F === G',
    );
    expect(chart.edges[0].style, FlowEdgeStyle.solid);
    expect(chart.edges[0].end, FlowEdgeEnd.arrow);
    expect(chart.edges[1].style, FlowEdgeStyle.dotted);
    expect(chart.edges[2].style, FlowEdgeStyle.thick);
    expect(chart.edges[3].end, FlowEdgeEnd.cross);
    expect(chart.edges[4].start, FlowEdgeEnd.circle);
    expect(chart.edges[5].end, FlowEdgeEnd.none);
  });

  test('a double circle and an invisible link are read', () {
    final chart = _chart(
      'flowchart LR\n'
      'A(((Twice))) ~~~ B\n'
      'B ~~~~ C((Once))',
    );
    expect(_node(chart, 'A').shape, FlowNodeShape.doubleCircle);
    expect(_node(chart, 'A').label, 'Twice');
    expect(_node(chart, 'C').shape, FlowNodeShape.circle);
    expect(chart.edges.map((edge) => edge.style), [
      FlowEdgeStyle.invisible,
      FlowEdgeStyle.invisible,
    ]);
    expect(chart.edges.first.end, FlowEdgeEnd.none);
    expect(chart.edges.first.label, isNull);
  });

  test('labels are read inline and in pipes', () {
    final chart = _chart(
      'flowchart TD\n'
      'A -- yes --> B\n'
      'B -->|no| C',
    );
    expect(chart.edges[0].label, 'yes');
    expect(chart.edges[1].label, 'no');
  });

  test('& fans an edge out to several nodes', () {
    final chart = _chart('flowchart TD\nA --> B & C\nB --> D');
    expect(chart.edges.map((e) => '${e.from}->${e.to}'), [
      'A->B',
      'A->C',
      'B->D',
    ]);
  });

  test('a subgraph gathers its nodes', () {
    final chart = _chart(
      'flowchart TD\n'
      'subgraph one [Group]\n'
      'A --> B\n'
      'end\n'
      'C --> A',
    );
    expect(chart.subgraphs, hasLength(1));
    expect(chart.subgraphs.first.title, 'Group');
    expect(chart.subgraphs.first.nodeIds, ['A', 'B']);
    expect(chart.nodes.map((n) => n.id), ['A', 'B', 'C']);
  });

  test('a dangling edge names the line and the suggestions', () {
    expect(
      () => parseMermaid('flowchart TD\nA -- B'),
      throwsA(
        isA<MermaidParseException>()
            .having((e) => e.line, 'line', 2)
            .having((e) => e.message, 'message', contains('after "--"'))
            .having((e) => e.message, 'message', contains('-->')),
      ),
    );
  });

  test('an unclosed subgraph is an error', () {
    expect(
      () => parseMermaid('flowchart TD\nsubgraph s\nA --> B'),
      throwsA(
        isA<MermaidParseException>().having(
          (e) => e.message,
          'message',
          contains('missing "end"'),
        ),
      ),
    );
  });

  test('an unsupported diagram type is refused, not mis-drawn', () {
    expect(
      () => parseMermaid('zenuml\n  Alice->Bob: hi'),
      throwsA(
        isA<MermaidParseException>().having(
          (e) => e.message,
          'message',
          contains('unsupported diagram type'),
        ),
      ),
    );
  });

  test('comments are skipped, and directives name no node', () {
    final chart = _chart(
      'flowchart TD\n'
      '%% a comment\n'
      'classDef red fill:#f00\n'
      'A --> B %% trailing',
    );
    expect(chart.nodes.map((n) => n.id), ['A', 'B']);
    expect(chart.edges, hasLength(1));
  });

  test('the reported line is the diagram source line', () {
    expect(
      () => parseMermaid('flowchart TD\nA[ok]\nB --> C\nD -- E'),
      throwsA(isA<MermaidParseException>().having((e) => e.line, 'line', 4)),
    );
  });

  test('a bare mention keeps the shape and label the node was given', () {
    final chart = _chart('flowchart TD\nA[Start] --> B{Decide}\nB --> C');
    expect(_node(chart, 'B').shape, FlowNodeShape.diamond);
    expect(_node(chart, 'B').label, 'Decide');
    // A later declaration with a shape of its own still wins.
    final redrawn = _chart('flowchart TD\nA --> B\nB((Round))');
    expect(_node(redrawn, 'B').shape, FlowNodeShape.circle);
    expect(_node(redrawn, 'B').label, 'Round');
  });

  test('a node mentioned in a subgraph joins it, wherever it was first', () {
    final chart = _chart(
      'flowchart TD\nA --> B\nsubgraph S\nA\nB\nend\nA --> C',
    );
    expect(chart.subgraphs.single.nodeIds, ['A', 'B']);
  });

  test('a node another subgraph already holds stays in that one', () {
    // Mermaid's makeUniq: X3 is S3's; S4 only names it in an edge. Drawn
    // round X3 as well, S4's box lay over S3's.
    final chart = _chart(
      'flowchart TB\nsubgraph S3\nI4 --> X3\nend\n'
      'subgraph S4\nX3 --> X4\nend',
    );
    final [s3, s4] = chart.subgraphs;
    expect(s3.nodeIds, ['I4', 'X3']);
    expect(s4.nodeIds, ['X4']);
  });

  test('a subgraph keeps the nodes of the subgraphs written inside it', () {
    final chart = _chart(
      'flowchart TB\nsubgraph O\nsubgraph I\na --> b\nend\nb --> c\nend',
    );
    final inner = chart.subgraphs.firstWhere((s) => s.id == 'I');
    final outer = chart.subgraphs.firstWhere((s) => s.id == 'O');
    expect(inner.nodeIds, ['a', 'b']);
    expect(outer.nodeIds, ['a', 'b', 'c']);
  });

  test('an apostrophe is a letter, not a quote', () {
    final chart = _chart("flowchart TD\nA[Don't stop] --> B(l'utente)");
    expect(_node(chart, 'A').label, "Don't stop");
    expect(_node(chart, 'B').label, "l'utente");
    // Double quotes still keep a bracket inside a label.
    expect(_node(_chart('flowchart TD\nA["a ] b"]'), 'A').label, 'a ] b');
  });

  test('a semicolon ends a statement', () {
    final chart = _chart(
      'graph TD;\nA-->B;\nsubgraph S;\nC;D-->E;\nend;\nF["a;b"] --> G',
    );
    expect(chart.nodes.map((n) => n.id), ['A', 'B', 'C', 'D', 'E', 'F', 'G']);
    expect(chart.edges, hasLength(3));
    expect(chart.subgraphs.single.nodeIds, ['C', 'D', 'E']);
    expect(_node(chart, 'F').label, 'a;b');
  });

  test('%% inside quotes is text, not a comment', () {
    final chart = _chart('flowchart TD\nA["50%% done"] --> B %% note');
    expect(_node(chart, 'A').label, '50%% done');
    expect(chart.edges, hasLength(1));
  });

  test('a longer run is a longer link of the same edge', () {
    final chart = _chart(
      'flowchart TD\nA ---> B\nB ===> C\nC -..-> D\nD ---- E\nE -.- F',
    );
    expect(chart.edges, hasLength(5));
    expect(chart.edges[0].style, FlowEdgeStyle.solid);
    expect(chart.edges[0].end, FlowEdgeEnd.arrow);
    expect(chart.edges[1].style, FlowEdgeStyle.thick);
    expect(chart.edges[1].end, FlowEdgeEnd.arrow);
    expect(chart.edges[2].style, FlowEdgeStyle.dotted);
    expect(chart.edges[2].end, FlowEdgeEnd.arrow);
    expect(chart.edges[3].end, FlowEdgeEnd.none);
    expect(chart.edges[4].style, FlowEdgeStyle.dotted);
  });

  test('a dotted edge carries its label inside', () {
    final chart = _chart(
      'flowchart TD\nA -. maybe .-> B\nB -. "x" .- C\nC --xenon--> D',
    );
    expect(chart.edges[0].style, FlowEdgeStyle.dotted);
    expect(chart.edges[0].label, 'maybe');
    expect(chart.edges[0].end, FlowEdgeEnd.arrow);
    expect(chart.edges[1].label, 'x');
    expect(chart.edges[1].end, FlowEdgeEnd.none);
    // An x straight before a letter is the label's, not a cross.
    expect(chart.edges[2].label, 'xenon');
    expect(chart.edges[2].end, FlowEdgeEnd.arrow);
  });

  test('a node may be named like a directive', () {
    final chart = _chart(
      'flowchart TD\nClass --> Student\nlink --> page\nclick --> B\n'
      'class Student red\nstyle page fill:#f00\nclick B callback',
    );
    expect(chart.nodes.map((n) => n.id), [
      'Class',
      'Student',
      'link',
      'page',
      'click',
      'B',
    ]);
    expect(chart.edges, hasLength(3));
  });

  test('quotes around a title or a piped label are not part of it', () {
    final chart = _chart(
      'flowchart TD\nsubgraph s1["My group"]\nA -->|"yes"| B\nend',
    );
    expect(chart.subgraphs.single.title, 'My group');
    expect(chart.edges.single.label, 'yes');
  });

  test('a node may carry a :::class, not part of its id', () {
    final chart = _chart(
      'flowchart TD\nA:::warn --> B[Box]:::ok-class\nB:::x-->C',
    );
    expect(chart.nodes.map((n) => n.id), ['A', 'B', 'C']);
    expect(_node(chart, 'B').label, 'Box');
    expect(chart.edges, hasLength(2));
  });

  test('front matter, comments and directives come before any header', () {
    const preamble = '---\ntitle: A map\n---\n%%{init: {}}%%\n%% note\n';
    expect(parseMermaid('${preamble}mindmap\n  root'), isA<MermaidFlowchart>());
    expect(_chart('${preamble}flowchart LR\nA --> B').nodes, hasLength(2));
    expect(
      () => parseMermaid('%% note\nzenuml\n  Alice->Bob: hi'),
      throwsA(
        isA<MermaidParseException>().having(
          (e) => e.message,
          'message',
          contains('unsupported diagram type "zenuml"'),
        ),
      ),
    );
  });

  test('a subgraph of the same name inside another is another one', () {
    // Following its parents never ended, and froze the app.
    final chart = _chart(
      'flowchart TD\nsubgraph S\nA\nsubgraph S\nB\nend\nsubgraph T\n'
      'subgraph S\nC\nend\nend\nend\nsubgraph S\nT\nA --> D\nend\n'
      'style S fill:#f00\nD --> S',
    );
    expect(chart.subgraphs.map((s) => s.title), ['S', 'S', 'T', 'S', 'S']);
    expect(chart.subgraphs.map((s) => s.id).toSet(), hasLength(5));
    expect(chart.subgraphs.map((s) => s.nodeIds), [
      ['B'],
      ['C'],
      ['C'],
      ['A', 'B', 'C'],
      ['D'],
    ]);
    expect(chart.subgraphs.every((s) => s.style != null), isFalse);
    expect(layoutFlowchart(chart, const DiagramStyle()).nodes, hasLength(4));
  });

  test('a click before its node is one that meets nobody', () {
    final chart = _chart(
      'flowchart TD\nclick A "x.md"\nA\nclick A,B "x.md"\nB\nclick B "x.md"',
    );
    expect(chart.unmet, ['click A "x.md"', 'click A,B "x.md"']);
    expect(chart.skipped, hasLength(3));
  });

  test('a quoted subgraph title is text, whatever is in it', () {
    final chart = _chart(
      'flowchart TD\nsubgraph "Two words"\nA\nend\n'
      'subgraph S["a [b] c"]\nB\nend\nsubgraph "[x]"\nC\nend',
    );
    expect(chart.subgraphs.map((s) => s.title), [
      'Two words',
      'a [b] c',
      '[x]',
    ]);
  });

  test('a subgraph inside another names it as its parent', () {
    final chart = _chart(
      'flowchart TD\nsubgraph outer\nsubgraph inner\nA-->B\nend\nC\nend',
    );
    expect(chart.subgraphs.map((s) => s.id), ['inner', 'outer']);
    expect(chart.subgraphs.first.parent, 'outer');
    expect(chart.subgraphs.last.parent, isNull);
  });

  test('an edge naming a subgraph joins its box, not a node of that name', () {
    final chart = _chart(
      'flowchart TD\nA --> S1\nsubgraph S1\nB --> C\nend\nS1 --> S2\n'
      'subgraph S2\nD\nend',
    );
    expect(chart.nodes.map((n) => n.id), ['A', 'B', 'C', 'D']);
    expect(chart.subgraphs.first.nodeIds, ['B', 'C']);
    expect(chart.edges.first.to, 'S1');
    expect(chart.edges.last.from, 'S1');
    expect(chart.edges.last.to, 'S2');
  });

  test('a node given a shape keeps the name a subgraph shares', () {
    final chart = _chart('flowchart TD\nS[Start] --> B\nsubgraph S\nB\nend');
    expect(_node(chart, 'S').label, 'Start');
  });
}
