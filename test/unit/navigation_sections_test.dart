// Settings → Navigation's model: the sections of a layout, and what moving a
// destination makes of it, or why it is refused.
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/core/settings/features.dart';
import 'package:niman/src/core/settings/library_features.dart';
import 'package:niman/src/core/settings/navigation_layout.dart';
import 'package:niman/src/ui/navigation_sections.dart';
import 'package:niman/src/ui/phone/phone_plan.dart';
import 'package:niman/src/ui/settings_navigation_items.dart';
import 'package:niman/src/ui/shell_navigation.dart';

const NavigationSection _bar = NavigationSection.bar;
const NavigationSection _more = NavigationSection.more;
const NavigationSection _hidden = NavigationSection.hidden;

void main() {
  List<String> names(List<ShellDestination> list) => [
    for (final d in list) d.name,
  ];

  /// The sections as three lists of names.
  List<List<String>> sectionsOf(
    NavigationLayout layout, [
    Features features = const Features(),
  ]) {
    final s = NavigationSections.of(layout, features: features);
    return [names(s.bar), names(s.more), names(s.hidden)];
  }

  /// The layout [name]'s move makes, which must not be refused.
  NavigationLayout moved(
    NavigationLayout layout,
    String name,
    NavigationSection to, {
    int? index,
    Features features = const Features(),
  }) {
    final move = moveDestination(
      layout,
      name,
      to: to,
      index: index,
      features: features,
    );
    expect(move.refused, isNull);
    return move.layout;
  }

  final off = const Features().withSwitch(LibraryFeature.todo, on: false);

  group('the sections', () {
    test('of a library that chose nothing', () {
      expect(sectionsOf(const NavigationLayout()), [
        ['home', 'files', 'todo', 'journal'],
        ['shelf', 'study', 'projects', 'statistics', 'settings'],
        ['search', 'quicknote'],
      ]);
    });

    test('hold each destination once, whatever the layout', () {
      for (final layout in const [
        NavigationLayout(),
        NavigationLayout(bar: ['unknown']),
        NavigationLayout(hidden: {'files', 'home'}, bar: ['unknown']),
        NavigationLayout(hidden: {'quicknote'}, bar: ['quicknote', 'files']),
        NavigationLayout(
          bar: ['home', 'files', 'todo', 'journal', 'shelf', 'quicknote'],
        ),
      ]) {
        for (final features in [const Features(), off]) {
          final s = NavigationSections.of(layout, features: features);
          final all = names([...s.bar, ...s.more, ...s.hidden, ...s.off]);
          expect(all.toSet(), {for (final d in shellDestinations()) d.name});
          expect(all, hasLength(all.toSet().length), reason: '$all');
        }
      }
    });

    test('put a quick note of the bar there, whatever the rail does', () {
      const layout = NavigationLayout(
        hidden: {'quicknote', 'search'},
        order: ['files', 'quicknote', 'search'],
        bar: ['files', 'quicknote'],
      );
      final s = NavigationSections.of(layout);
      expect(names(s.bar), ['files', 'quicknote']);
      expect(names(s.hidden), ['search']);
    });

    test('leave out what has its feature off', () {
      final s = NavigationSections.of(const NavigationLayout(), features: off);
      expect(names(s.bar), ['home', 'files', 'journal', 'shelf']);
      expect(names(s.off), ['todo']);
      expect(s.sectionOf('todo'), isNull);
      expect(s.sectionOf('study'), _more);
    });
  });

  group('a move', () {
    test('out of the bar leaves it with three, written', () {
      final next = moved(const NavigationLayout(), 'journal', _more);
      expect(next.bar, ['home', 'files', 'todo']);
      expect(sectionsOf(next), [
        ['home', 'files', 'todo'],
        ['journal', 'shelf', 'study', 'projects', 'statistics', 'settings'],
        ['search', 'quicknote'],
      ]);
    });

    test('that hides a bar place moves no other one in', () {
      final next = moved(const NavigationLayout(), 'home', _hidden);
      expect(next.bar, ['files', 'todo', 'journal']);
      expect(sectionsOf(next), [
        ['files', 'todo', 'journal'],
        ['shelf', 'study', 'projects', 'statistics', 'settings'],
        ['home', 'search', 'quicknote'],
      ]);
      // And one shown again under More stays there.
      final back = moved(next, 'home', _more);
      expect(sectionsOf(back)[0], ['files', 'todo', 'journal']);
      expect(sectionsOf(back)[1], [
        'shelf',
        'study',
        'projects',
        'statistics',
        'home',
        'settings',
      ]);
    });

    test('goes to the index asked for, in any section', () {
      var next = moved(const NavigationLayout(), 'journal', _more, index: 2);
      expect(sectionsOf(next)[1], [
        'shelf',
        'study',
        'journal',
        'projects',
        'statistics',
        'settings',
      ]);
      next = moved(next, 'quicknote', _bar, index: 1);
      expect(sectionsOf(next)[0], ['home', 'quicknote', 'files', 'todo']);
      expect(next.hidden, {'search'});
      next = moved(next, 'settings', _more, index: 0);
      expect(sectionsOf(next)[1], [
        'settings',
        'shelf',
        'study',
        'journal',
        'projects',
        'statistics',
      ]);
      next = moved(next, 'search', _more, index: 99);
      expect(sectionsOf(next)[1].last, 'search');
      expect(sectionsOf(next)[2], isEmpty);
    });

    test('without an index lands where the menu says', () {
      const layout = NavigationLayout();
      expect(sectionsOf(moved(layout, 'todo', _more))[1].first, 'todo');
      expect(sectionsOf(moved(layout, 'todo', _hidden))[2].first, 'todo');
      expect(sectionsOf(moved(layout, 'search', _more))[1], [
        'shelf',
        'study',
        'projects',
        'statistics',
        'search',
        'settings',
      ]);
      final three = moved(layout, 'home', _more);
      expect(sectionsOf(moved(three, 'home', _bar))[0], [
        'files',
        'todo',
        'journal',
        'home',
      ]);
    });

    test('writes the order as the sections one after the other: the bar, '
        "More and the rail's", () {
      final next = moved(const NavigationLayout(), 'journal', _bar, index: 0);
      expect(next.order, [
        'journal',
        'home',
        'files',
        'todo',
        'shelf',
        'study',
        'projects',
        'statistics',
        'settings',
        'search',
        'quicknote',
      ]);
      expect(next.hidden, {'search', 'quicknote'});
      expect(names(visibleDestinations(next)), next.order.take(9));
      expect(names(phonePlan(next).bar), next.order.take(4));
    });

    test('that leaves the default bar writes no choice', () {
      // The order alone says it.
      final up = moved(const NavigationLayout(), 'journal', _bar, index: 0);
      expect(up.bar, isNull);
      expect(moved(up, 'study', _more, index: 0).bar, isNull);
      // Out and in again is the default once more.
      final out = moved(const NavigationLayout(), 'journal', _more);
      expect(out.bar, isNotNull);
      expect(moved(out, 'journal', _bar).bar, isNull);
      // The quick note is never in the default.
      final note = moved(out, 'quicknote', _bar);
      expect(note.bar, ['home', 'files', 'todo', 'quicknote']);
    });

    test('to where it stands is no edit', () {
      const layout = NavigationLayout();
      expect(identical(moved(layout, 'files', _bar, index: 1), layout), isTrue);
      expect(identical(moved(layout, 'files', _bar), layout), isTrue);
    });

    test('of what is off, or unknown, is no edit', () {
      const layout = NavigationLayout();
      for (final name in ['todo', 'future']) {
        final next = moved(layout, name, _hidden, features: off);
        expect(identical(next, layout), isTrue, reason: name);
      }
    });

    test('keeps the start', () {
      const layout = NavigationLayout(start: 'home');
      expect(moved(layout, 'home', _hidden).start, 'home');
    });
  });

  group('refused, the layout as it was', () {
    void refuses(
      NavigationLayout layout,
      String name,
      NavigationSection to,
      NavigationRefusal why,
    ) {
      final move = moveDestination(layout, name, to: to);
      expect(move.refused, why);
      expect(identical(move.layout, layout), isTrue);
    }

    test('a fifth in the bar', () {
      const layout = NavigationLayout();
      refuses(layout, 'study', _bar, NavigationRefusal.barFull);
      refuses(layout, 'quicknote', _bar, NavigationRefusal.barFull);
    });

    test('the last one out of the bar', () {
      const layout = NavigationLayout(bar: ['files']);
      refuses(layout, 'files', _more, NavigationRefusal.lastInBar);
      refuses(layout, 'files', _hidden, NavigationRefusal.lastInBar);
      // Another in, and it can go.
      final two = moved(layout, 'study', _bar);
      expect(sectionsOf(moved(two, 'files', _hidden))[0], ['study']);
    });

    test('Search and Settings in the bar, full or not', () {
      for (final layout in const [
        NavigationLayout(),
        NavigationLayout(bar: ['files']),
      ]) {
        for (final name in ['search', 'settings']) {
          refuses(layout, name, _bar, NavigationRefusal.notInBar);
        }
      }
    });

    test('Settings hidden', () {
      refuses(
        const NavigationLayout(),
        'settings',
        _hidden,
        NavigationRefusal.alwaysShown,
      );
    });
  });

  group('a layout saved before', () {
    test('with the quick note in the bar and off the rail keeps it so, until '
        'it is moved', () {
      const layout = NavigationLayout(
        order: ['home', 'files', 'quicknote', 'todo', 'search', 'settings'],
        hidden: {'quicknote', 'search'},
        bar: ['home', 'files', 'quicknote'],
      );
      final other = moved(layout, 'home', _bar, index: 1);
      expect(other.hidden, {'quicknote', 'search'});
      expect(names(phonePlan(other).bar), ['files', 'home', 'quicknote']);
      expect(names(visibleDestinations(other)), isNot(contains('quicknote')));
      final itself = moved(layout, 'quicknote', _bar, index: 0);
      expect(itself.hidden, {'search'});
    });

    test('with more than four chosen keeps the four that show', () {
      const layout = NavigationLayout(
        bar: ['home', 'files', 'todo', 'journal', 'shelf'],
      );
      final next = moved(layout, 'home', _more);
      expect(sectionsOf(next)[0], ['files', 'todo', 'journal']);
    });

    test('with a chosen place that is hidden does not bring it back in the '
        'bar by itself', () {
      const layout = NavigationLayout(
        order: ['home', 'files', 'todo'],
        hidden: {'todo'},
        bar: ['home', 'files', 'todo'],
      );
      final next = moved(layout, 'todo', _more);
      expect(sectionsOf(next)[0], ['home', 'files']);
      expect(sectionsOf(next)[1], contains('todo'));
    });

    test('with names this build does not know keeps them', () {
      const layout = NavigationLayout(
        order: ['future', 'home', 'files', 'todo', 'journal'],
        hidden: {'later'},
        bar: ['home', 'future', 'files'],
      );
      final next = moved(layout, 'todo', _bar);
      expect(next.order, contains('future'));
      expect(next.hidden, contains('later'));
      expect(next.bar, ['home', 'files', 'todo', 'future']);
    });
  });

  group('a feature that is off', () {
    test('keeps its place, its visibility and its choice of the bar', () {
      const layout = NavigationLayout(
        order: ['home', 'files', 'todo', 'journal'],
        bar: ['home', 'files', 'todo'],
      );
      final next = moved(layout, 'journal', _bar, features: off);
      expect(next.order.take(4), ['home', 'files', 'todo', 'journal']);
      expect(next.bar, ['home', 'files', 'journal', 'todo']);
      expect(next.hidden, isNot(contains('todo')));
      expect(sectionsOf(next)[0], ['home', 'files', 'todo', 'journal']);

      const hiding = NavigationLayout(
        order: ['home', 'files', 'todo'],
        hidden: {'todo'},
      );
      expect(
        moved(hiding, 'files', _bar, index: 0, features: off).hidden,
        contains('todo'),
      );
    });

    test('does not follow the place before it when that one moves', () {
      final next = moved(
        const NavigationLayout(),
        'files',
        _hidden,
        features: off,
      );
      expect(next.order.take(3), ['home', 'todo', 'journal']);
      final first = moved(
        const NavigationLayout(order: ['home', 'todo', 'files']),
        'home',
        _more,
        features: off,
      );
      expect(first.order.first, 'todo');
    });
  });

  group('a drop in the list', () {
    final items = navigationItems(
      NavigationSections.of(const NavigationLayout()),
    );
    int at(bool Function(NavigationItem) test) => items.indexWhere(test);
    int row(String name) =>
        at((i) => i is NavigationPlaceItem && i.destination.name == name);
    int title(NavigationSection section) =>
        at((i) => i is NavigationTitleItem && i.section == section);

    test('lands in the section of the title above it', () {
      final from = row('shelf');
      ({NavigationSection section, int index}) drop(int to) =>
          navigationDrop(items, from: from, to: to);
      expect(drop(0), (section: _bar, index: 0));
      expect(drop(row('home')), (section: _bar, index: 0));
      expect(drop(row('files')), (section: _bar, index: 1));
      // Just over the title of More is the end of the bar, under it is More.
      expect(drop(title(_more)), (section: _bar, index: 4));
      expect(drop(title(_more) + 1), (section: _more, index: 0));
      expect(drop(items.length - 1), (section: _hidden, index: 2));
    });

    test('is last among the hidden under what is off', () {
      final all = navigationItems(
        NavigationSections.of(const NavigationLayout(), features: off),
      );
      final from = all.indexWhere((i) => i is NavigationPlaceItem);
      expect(navigationDrop(all, from: from, to: all.length - 1), (
        section: _hidden,
        index: 2,
      ));
    });

    test('lands in an empty section on either side of its line', () {
      var layout = moved(const NavigationLayout(), 'search', _more);
      layout = moved(layout, 'quicknote', _more);
      final all = navigationItems(NavigationSections.of(layout));
      final empty = all.indexWhere((i) => i is NavigationEmptyItem);
      expect(empty, all.length - 1);
      for (final to in [empty - 1, empty]) {
        expect(navigationDrop(all, from: 1, to: to), (
          section: _hidden,
          index: 0,
        ));
      }
    });
  });
}
