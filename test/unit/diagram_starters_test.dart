// The Diagram command's catalogue and starters (#1415): every kind of
// diagram the engine draws has a starter, and each one parses, lays out to
// finite geometry and holds the label the insert leaves selected.
import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/diagrams/diagram_result.dart';
import 'package:niman/src/diagrams/diagram_style.dart';
import 'package:niman/src/diagrams/mermaid_parser.dart';
import 'package:niman/src/editor/diagram_kind.dart';
import 'package:niman/src/editor/diagram_starters.dart';
import 'package:niman/src/editor/md_editing.dart';

/// What [parseMermaid] answers for a kind. A graph of boxes — a flowchart,
/// a mind map, a class, state or ER diagram — is one type for the engine, so
/// the header is what tells those apart.
Type _parsedAs(DiagramKind kind) => switch (kind) {
  DiagramKind.sequence => MermaidSequence,
  DiagramKind.pie => MermaidPie,
  DiagramKind.gantt => MermaidGantt,
  DiagramKind.timeline => MermaidTimeline,
  DiagramKind.journey => MermaidJourney,
  DiagramKind.gitGraph => MermaidGitGraph,
  DiagramKind.kanban => MermaidKanban,
  DiagramKind.quadrant => MermaidQuadrant,
  DiagramKind.xyChart => MermaidXyChart,
  DiagramKind.sankey => MermaidSankey,
  DiagramKind.block => MermaidBlock,
  DiagramKind.packet => MermaidPacket,
  DiagramKind.radar => MermaidRadar,
  DiagramKind.treemap => MermaidTreemap,
  DiagramKind.architecture => MermaidArchitecture,
  DiagramKind.flowchart ||
  DiagramKind.mindMap ||
  DiagramKind.classDiagram ||
  DiagramKind.stateDiagram ||
  DiagramKind.erDiagram ||
  DiagramKind.c4 ||
  DiagramKind.requirement => MermaidFlowchart,
};

void main() {
  test('the catalogue lists the 22 kinds, the common ones first', () {
    expect(DiagramKind.values, hasLength(22));
    expect(DiagramKind.commonKinds, [
      DiagramKind.flowchart,
      DiagramKind.sequence,
      DiagramKind.pie,
      DiagramKind.gantt,
      DiagramKind.mindMap,
      DiagramKind.timeline,
      DiagramKind.classDiagram,
      DiagramKind.stateDiagram,
    ]);
    expect(DiagramKind.values.take(8), DiagramKind.commonKinds);
  });

  test('every kind is named and hinted', () {
    for (final kind in DiagramKind.values) {
      expect(kind.label, isNotEmpty, reason: '$kind');
      expect(kind.hint, isNotEmpty, reason: '$kind');
    }
    expect({for (final k in DiagramKind.values) k.label}, hasLength(22));
  });

  group('the starter of', () {
    for (final kind in DiagramKind.values) {
      group(kind.name, () {
        final body = kind.starter;

        test("opens with the kind's header", () {
          expect(body.split('\n').first.split(' ').first, kind.header);
        });

        test('parses as the kind', () {
          expect(parseMermaid(body).runtimeType, _parsedAs(kind));
        });

        test('lays out to finite geometry', () {
          final size = layOutDiagram(body, const DiagramStyle()).size;
          expect(size.width.isFinite && size.width > 0, isTrue);
          expect(size.height.isFinite && size.height > 0, isTrue);
          expect(
            resolveDiagram(body, const DiagramStyle()),
            isA<DiagramReady>(),
          );
        });

        test('holds its first label', () {
          expect(kind.firstLabel, isNotEmpty);
          expect(body, contains(kind.firstLabel));
          expect(kind.firstLabel.contains('\n'), isFalse);
        });
      });
    }
  });

  test('the mind map template is the mind map starter in a fence', () {
    expect(
      mermaidMindMapTemplate,
      '```mermaid\n${DiagramKind.mindMap.starter}\n```',
    );
  });

  group('insertDiagramStarter', () {
    const kind = DiagramKind.pie;
    final fence = '```mermaid\n${kind.starter}\n```';
    final label = kind.firstLabel;

    /// The text the selection covers.
    String selected(MarkdownEdit edit) =>
        edit.text.substring(edit.selection.start, edit.selection.end);

    test('in an empty note writes the fence and selects the label', () {
      final edit = insertDiagramStarter(
        text: '',
        selection: const TextSelection.collapsed(offset: 0),
        kind: kind,
      );
      expect(edit.text, fence);
      expect(edit.selection.isCollapsed, isFalse);
      expect(selected(edit), label);
    });

    test('at the end of a paragraph goes below it, a blank line between', () {
      const text = 'Some words';
      final edit = insertDiagramStarter(
        text: text,
        selection: const TextSelection.collapsed(offset: text.length),
        kind: kind,
      );
      expect(edit.text, '$text\n\n$fence');
      expect(selected(edit), label);
    });

    test("mid-paragraph goes below the paragraph's line, the text whole", () {
      const text = 'Some words\nnext line';
      final edit = insertDiagramStarter(
        text: text,
        selection: const TextSelection.collapsed(offset: 5),
        kind: kind,
      );
      expect(edit.text, 'Some words\n\n$fence\n\nnext line');
      expect(selected(edit), label);
    });

    test('with a selection leaves the selected text where it is', () {
      const text = 'alpha beta\n';
      final edit = insertDiagramStarter(
        text: text,
        selection: const TextSelection(baseOffset: 0, extentOffset: 5),
        kind: kind,
      );
      expect(edit.text, contains('alpha beta'));
      expect(edit.text, contains(fence));
      expect(selected(edit), label);
    });

    test('on a blank line takes the line', () {
      const text = 'above\n\nbelow';
      final edit = insertDiagramStarter(
        text: text,
        selection: const TextSelection.collapsed(offset: 6),
        kind: kind,
      );
      expect(edit.text, 'above\n\n$fence\n\nbelow');
      expect(selected(edit), label);
    });

    test('selects the first label of every kind inside its fence', () {
      for (final kind in DiagramKind.values) {
        final edit = insertDiagramStarter(
          text: 'x',
          selection: const TextSelection.collapsed(offset: 1),
          kind: kind,
        );
        expect(selected(edit), kind.firstLabel, reason: '$kind');
        expect(edit.text, 'x\n\n```mermaid\n${kind.starter}\n```');
      }
    });
  });
}
