// T-TB-01/02: the toolbar catalogue and the layout the user's order and
// hidden buttons are stored as.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/editor/toolbar_item.dart';
import 'package:niman/src/editor/toolbar_layout.dart';

/// The ids of the toolbar's buttons before the format panel (#1413), in
/// the order they were shown — and the diagram picker (#1415), which shipped
/// on `main` before the panel did and keeps its place on the row.
const List<String> _shipped = [
  'bold',
  'italic',
  'strikethrough',
  'highlight',
  'superscript',
  'underline',
  'link',
  'code',
  'image',
  'table',
  'columns',
  'diagram',
  'heading',
  'list',
  'ordered_list',
  'checklist',
  'quote',
  'outdent',
  'indent',
  'tools',
];

void main() {
  group('ToolbarItem', () {
    test('ids and widget keys are unique, and ids round-trip', () {
      final ids = <String>{};
      final keys = <Key>{};
      for (final item in ToolbarItem.values) {
        expect(ids.add(item.id), isTrue, reason: 'duplicate id ${item.id}');
        expect(keys.add(item.widgetKey), isTrue, reason: '${item.id} key');
        expect(ToolbarItem.fromId(item.id), item);
      }
      expect(ToolbarItem.fromId('marquee'), isNull);
    });

    test('every button has a name', () {
      for (final item in ToolbarItem.values) {
        expect(item.label, isNotEmpty, reason: item.id);
      }
    });

    test('ids are snake_case, and the stored ones did not change', () {
      for (final item in ToolbarItem.values) {
        expect(item.id, matches(RegExp(r'^[a-z][a-z0-9]*(_[a-z0-9]+)*$')));
      }
      for (final id in _shipped) {
        expect(ToolbarItem.fromId(id), isNotNull, reason: id);
      }
    });

    test('the buttons added for the format panel start hidden', () {
      final added = [
        for (final item in ToolbarItem.values)
          if (!_shipped.contains(item.id)) item,
      ];
      expect(added.map((item) => item.id), [
        'subscript',
        'inline_code',
        'inline_math',
        'embed_note',
        'view',
        'eisenhower',
        'math_block',
        'footnote',
        'rule',
        'body',
        'heading_1',
        'heading_2',
        'heading_3',
        'heading_4',
        'heading_5',
        'heading_6',
      ]);
      expect(ToolbarItem.startHidden, added.toSet());
      for (final item in ToolbarItem.values) {
        expect(item.shownByDefault, !added.contains(item), reason: item.id);
      }
    });

    test('a heading button knows its level', () {
      for (var level = 1; level <= 6; level++) {
        final item = ToolbarItem.headingOf(level)!;
        expect(item.headingLevel, level);
      }
      expect(ToolbarItem.headingOf(0), isNull);
      expect(ToolbarItem.headingOf(7), isNull);
      expect(ToolbarItem.heading.headingLevel, isNull);
      expect(ToolbarItem.body.headingLevel, isNull);
    });
  });

  group('ToolbarLayout', () {
    test('the default is every button, in catalogue order, the new ones '
        'hidden', () {
      expect(ToolbarLayout.defaults.order, ToolbarItem.values);
      expect(ToolbarLayout.defaults.hidden, ToolbarItem.startHidden);
      // The toolbar row is what it has always been.
      expect(ToolbarLayout.defaults.visible.map((item) => item.id), _shipped);
    });

    test('an empty or absent value is the default', () {
      expect(
        ToolbarLayout.parse(null).encode(),
        ToolbarLayout.defaults.encode(),
      );
      expect(ToolbarLayout.parse('').encode(), ToolbarLayout.defaults.encode());
      expect(
        ToolbarLayout.parse('   ').encode(),
        ToolbarLayout.defaults.encode(),
      );
    });

    test('order and hidden survive a round trip', () {
      const stored = 'link,-bold,italic';
      final layout = ToolbarLayout.parse(stored);
      expect(layout.order.take(3), [
        ToolbarItem.link,
        ToolbarItem.bold,
        ToolbarItem.italic,
      ]);
      expect(layout.hidden, {ToolbarItem.bold, ...ToolbarItem.startHidden});
      expect(layout.visible.take(2), [ToolbarItem.link, ToolbarItem.italic]);
      expect(layout.encode().startsWith(stored), isTrue);
      expect(ToolbarLayout.parse(layout.encode()).encode(), layout.encode());
    });

    test("a newer build's button lands beside the one it follows", () {
      // A layout stored before the checkbox list (#263): everything else,
      // in the catalogue's order.
      final stored = [
        for (final item in ToolbarItem.values)
          if (item != ToolbarItem.checklist) item.id,
      ].join(',');
      final order = ToolbarLayout.parse(stored).order;
      expect(
        order.indexOf(ToolbarItem.checklist),
        order.indexOf(ToolbarItem.orderedList) + 1,
      );
    });

    test('an unknown id is dropped and a missing one is added, shown unless '
        'it starts hidden', () {
      final layout = ToolbarLayout.parse('marquee,-bold');
      expect(layout.order.first, ToolbarItem.bold);
      expect(layout.order.length, ToolbarItem.values.length);
      expect(layout.hidden, {ToolbarItem.bold, ...ToolbarItem.startHidden});
      // Everything the stored value never mentioned is as it starts.
      for (final item in ToolbarItem.values) {
        if (item == ToolbarItem.bold) continue;
        expect(layout.isVisible(item), item.shownByDefault, reason: item.id);
      }
    });

    test('a layout stored before the format panel keeps its toolbar', () {
      // Reordered, one hidden, none of the new buttons mentioned.
      final layout = ToolbarLayout.parse('tools,indent,-bold,italic,link');
      expect(layout.order.take(5).map((item) => item.id), [
        'tools',
        'indent',
        'bold',
        'italic',
        'link',
      ]);
      expect(layout.hidden, {ToolbarItem.bold, ...ToolbarItem.startHidden});
      expect(layout.order.length, ToolbarItem.values.length);
      expect(
        layout.visible.map((item) => item.id).toSet(),
        _shipped.toSet()..remove('bold'),
      );
    });

    test('a new button the user showed stays shown', () {
      final layout = ToolbarLayout.parse('heading_1,-bold,inline_code');
      expect(layout.isVisible(ToolbarItem.heading1), isTrue);
      expect(layout.isVisible(ToolbarItem.inlineCode), isTrue);
      expect(layout.isVisible(ToolbarItem.heading2), isFalse);
      expect(ToolbarLayout.parse(layout.encode()).encode(), layout.encode());
    });

    test('a duplicated id is kept once', () {
      final layout = ToolbarLayout.parse('bold,bold,italic');
      expect(layout.order.where((i) => i == ToolbarItem.bold).length, 1);
      expect(layout.order.length, ToolbarItem.values.length);
    });

    test('hiding and showing a button leaves its place alone', () {
      final hidden = ToolbarLayout.defaults.withVisible(
        ToolbarItem.italic,
        visible: false,
      );
      expect(hidden.visible.contains(ToolbarItem.italic), isFalse);
      expect(hidden.order, ToolbarLayout.defaults.order);

      final shown = hidden.withVisible(ToolbarItem.italic, visible: true);
      expect(shown.visible, ToolbarLayout.defaults.visible);
    });

    test('reordering moves one button', () {
      final moved = ToolbarLayout.defaults.reorderedItem(0, 2);
      expect(moved.order[0], ToolbarItem.italic);
      expect(moved.order[1], ToolbarItem.strikethrough);
      expect(moved.order[2], ToolbarItem.bold);
      expect(moved.order.length, ToolbarItem.values.length);
    });
  });
}
