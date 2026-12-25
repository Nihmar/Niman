// What the phone's bar and More get from a navigation layout.
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/core/settings/features.dart';
import 'package:niman/src/core/settings/library_features.dart';
import 'package:niman/src/core/settings/navigation_layout.dart';
import 'package:niman/src/ui/phone/phone_plan.dart';
import 'package:niman/src/ui/shell_navigation.dart';

void main() {
  List<String> names(List<ShellDestination> list) => [
    for (final d in list) d.name,
  ];

  test('by default the bar holds the first four places, More the rest', () {
    final plan = phonePlan(const NavigationLayout());
    expect(names(plan.bar), ['home', 'files', 'todo', 'journal']);
    expect(names(plan.more), [
      'shelf',
      'study',
      'projects',
      'statistics',
      'settings',
    ]);
  });

  test('More holds all else that is shown, in order: Search, the quick note '
      'and Settings too', () {
    const layout = NavigationLayout(
      order: [
        'home',
        'files',
        'quicknote',
        'settings',
        'todo',
        'search',
        'journal',
        'shelf',
        'study',
        'projects',
        'statistics',
      ],
    );
    expect(names(phonePlan(layout).more), [
      'quicknote',
      'settings',
      'search',
      'shelf',
      'study',
      'projects',
      'statistics',
    ]);
    // Hidden, they are in neither; the quick note in the bar is only there.
    const other = NavigationLayout(
      order: ['files', 'quicknote', 'search', 'settings'],
      hidden: {'search'},
      bar: ['files', 'quicknote'],
    );
    expect(names(phonePlan(other).bar), ['files', 'quicknote']);
    expect(names(phonePlan(other).more), isNot(contains('quicknote')));
    expect(names(phonePlan(other).more), isNot(contains('search')));
  });

  test("the default bar follows the layout's order and what is shown", () {
    const layout = NavigationLayout(
      order: ['files', 'shelf', 'home', 'todo', 'journal', 'study'],
      hidden: {'home'},
    );
    final plan = phonePlan(layout);
    expect(names(plan.bar), ['files', 'shelf', 'todo', 'journal']);
    expect(names(plan.more), ['study', 'projects', 'statistics', 'settings']);
  });

  test('a feature that is off leaves the bar, and the next place fills in', () {
    final off = const Features().withSwitch(LibraryFeature.todo, on: false);
    final plan = phonePlan(const NavigationLayout(), features: off);
    expect(names(plan.bar), ['home', 'files', 'journal', 'shelf']);
    expect(names(plan.more), ['study', 'projects', 'statistics', 'settings']);
  });

  test("a chosen bar shows its names in the layout's order, not filled up", () {
    const layout = NavigationLayout(bar: ['study', 'files', 'todo']);
    final plan = phonePlan(layout);
    expect(names(plan.bar), ['files', 'todo', 'study']);
    expect(names(plan.more), [
      'home',
      'journal',
      'shelf',
      'projects',
      'statistics',
      'settings',
    ]);
  });

  test('a chosen name that is hidden or off is left out, and kept', () {
    final off = const Features().withSwitch(LibraryFeature.journal, on: false);
    const layout = NavigationLayout(
      hidden: {'todo'},
      bar: ['files', 'todo', 'journal', 'home'],
    );
    final plan = phonePlan(layout, features: off);
    expect(names(plan.bar), ['home', 'files']);
    expect(layout.bar, ['files', 'todo', 'journal', 'home']);
  });

  test("more than four chosen shows the first four in the layout's order", () {
    const layout = NavigationLayout(
      bar: ['study', 'shelf', 'journal', 'todo', 'files', 'home'],
    );
    expect(names(phonePlan(layout).bar), ['home', 'files', 'todo', 'journal']);
  });

  test('the quick note is a place of the bar only when it is chosen', () {
    expect(
      names(phonePlan(const NavigationLayout()).bar),
      isNot(contains('quicknote')),
    );
    const layout = NavigationLayout(bar: ['files', 'quicknote']);
    final plan = phonePlan(layout);
    expect(names(plan.bar), ['files', 'quicknote']);
    // The rail's own switch for it says nothing of the bar.
    const hidden = NavigationLayout(
      hidden: {'quicknote'},
      bar: ['files', 'quicknote'],
    );
    expect(names(phonePlan(hidden).bar), ['files', 'quicknote']);
    expect(names(phonePlan(hidden).more), isNot(contains('quicknote')));
    // Search and Settings are never in the bar, whatever the file says.
    final other = phonePlan(const NavigationLayout(bar: ['search', 'files']));
    expect(names(other.bar), ['files']);
  });

  test('a bar left with nothing falls back to Files', () {
    const layout = NavigationLayout(bar: ['unknown-name']);
    expect(names(phonePlan(layout).bar), ['files']);
  });

  test('the rail keeps what it showed: visibleDestinations is untouched', () {
    const layout = NavigationLayout(bar: ['files']);
    expect(
      names(visibleDestinations(layout)),
      names(visibleDestinations(const NavigationLayout())),
    );
  });
}
