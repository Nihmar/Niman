// #266: the tour's step list — what it points at, and when a step is left
// out.
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:niman/src/ui/tour/tour_steps.dart';

void main() {
  List<String?> targets({required bool wide, bool switchEditor = true}) => [
    for (final step in tourSteps(canSwitchEditor: switchEditor, wide: wide))
      step.target,
  ];

  test('every step points at a target the app registers', () {
    for (final wide in [true, false]) {
      final steps = tourSteps(canSwitchEditor: true, wide: wide);
      expect(steps, isNotEmpty);
      for (final step in steps) {
        final target = step.target;
        if (target == null) continue;
        expect(
          TourTargets.all,
          contains(target),
          reason: '$target is not a target any widget registers',
        );
      }
    }
  });

  test('the modes step goes when the source editor is off', () {
    for (final wide in [true, false]) {
      final withSwitch = targets(wide: wide);
      final without = targets(wide: wide, switchEditor: false);

      expect(withSwitch, contains(TourTargets.modeSwitch));
      expect(without, isNot(contains(TourTargets.modeSwitch)));
      expect(without, hasLength(withSwitch.length - 1));
    }
  });

  test("a wide window's walk is the rail, the column and the dock", () {
    expect(
      targets(wide: true),
      containsAllInOrder([
        TourTargets.library,
        TourTargets.nav,
        TourTargets.column,
        TourTargets.search,
        TourTargets.create,
        TourTargets.note,
        TourTargets.toolbar,
        TourTargets.dock,
        TourTargets.cheatsheet,
      ]),
    );
    expect(
      targets(wide: true),
      isNot(anyOf(contains(TourTargets.more), contains(TourTargets.tree))),
    );
  });

  test("a phone's walk is the bar, More, the + and Search, with no dock", () {
    expect(
      targets(wide: false),
      containsAllInOrder([
        TourTargets.tree,
        TourTargets.create,
        TourTargets.search,
        TourTargets.nav,
        TourTargets.more,
        TourTargets.note,
        TourTargets.toolbar,
        TourTargets.cheatsheet,
      ]),
    );
    expect(
      targets(wide: false),
      isNot(
        anyOf(
          contains(TourTargets.dock),
          contains(TourTargets.library),
          contains(TourTargets.column),
        ),
      ),
    );
  });

  test('the + says what the New sheet is on a phone, New on a wide window', () {
    String create({required bool wide}) => tourSteps(
      canSwitchEditor: true,
      wide: wide,
    ).firstWhere((s) => s.target == TourTargets.create).body;

    expect(create(wide: false), AppStrings.tourCreatePhoneBody);
    expect(create(wide: true), AppStrings.tourCreateBody);
    expect(create(wide: false), isNot(create(wide: true)));
  });

  test('the last step hands the tour over to the cheatsheet', () {
    for (final wide in [true, false]) {
      final steps = tourSteps(canSwitchEditor: true, wide: wide);
      expect(steps.last.target, TourTargets.cheatsheet);
      expect(steps.last.action, TourAction.cheatsheet);
    }
  });

  test('every step says something, and every id is used', () {
    final used = <String>{};
    for (final wide in [true, false]) {
      for (final step in tourSteps(canSwitchEditor: true, wide: wide)) {
        expect(step.title, isNotEmpty);
        expect(step.body, isNotEmpty);
        if (step.target case final target?) used.add(target);
      }
    }
    expect(used, TourTargets.all);
  });
}
