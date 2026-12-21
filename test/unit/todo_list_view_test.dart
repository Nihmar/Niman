// #1003: the view state the shell shares between the Todo tab and the
// phone app bar.
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/core/settings/library_config.dart';
import 'package:niman/src/todo/todo_filter.dart';
import 'package:niman/src/todo/todo_list_view.dart';
import 'package:niman/src/todo/todo_sections.dart';

void main() {
  late TodoListView view;
  late int notifications;
  late List<Set<String>> saved;

  setUp(() {
    saved = <Set<String>>[];
    view = TodoListView(onCollapsedChanged: saved.add);
    notifications = 0;
    view.addListener(() => notifications++);
  });

  tearDown(() => view.dispose());

  group('filter', () {
    test('starts as everything, due soonest first', () {
      expect(view.filter, const TodoFilter());
      expect(view.activeFilterCount, 0);
      expect(view.hasActiveFilters, isFalse);
    });

    test('setDueRange, toggleToken and setSort edit one field each', () {
      view
        ..setDueRange(TodoDueRange.overdue)
        ..toggleToken('+home')
        ..setSort(TodoSort.priority);
      expect(
        view.filter,
        const TodoFilter(
          dueRange: TodoDueRange.overdue,
          tokens: {'+home'},
          sort: TodoSort.priority,
        ),
      );
      expect(notifications, 3);
    });

    test('toggleToken selects, then deselects', () {
      view
        ..toggleToken('@phone')
        ..toggleToken('+home');
      expect(view.filter.tokens, {'@phone', '+home'});
      view.toggleToken('@phone');
      expect(view.filter.tokens, {'+home'});
    });

    test('the filter never aliases a set a caller kept', () {
      view.toggleToken('+a');
      final before = view.filter.tokens;
      view.toggleToken('+b');
      expect(before, {'+a'});
    });

    test('a change that changes nothing notifies nobody', () {
      view
        ..setDueRange(TodoDueRange.all)
        ..setSort(TodoSort.due)
        ..clearFilters()
        ..pruneTokens({'+x'});
      expect(notifications, 0);
    });

    test('activeFilterCount is the tokens plus a due range', () {
      view
        ..toggleToken('+a')
        ..toggleToken('@b');
      expect(view.activeFilterCount, 2);
      view.setDueRange(TodoDueRange.noDate);
      expect(view.activeFilterCount, 3);
      expect(view.hasActiveFilters, isTrue);
      // The sort is not a filter.
      view.setSort(TodoSort.creation);
      expect(view.activeFilterCount, 3);
    });

    test('clearFilters resets the range and the tokens, not the sort', () {
      view
        ..setDueRange(TodoDueRange.today)
        ..toggleToken('#x')
        ..setSort(TodoSort.priority);
      notifications = 0;
      view.clearFilters();
      expect(view.filter, const TodoFilter(sort: TodoSort.priority));
      expect(view.activeFilterCount, 0);
      expect(notifications, 1);
    });

    test('pruneTokens drops the chips the file no longer carries', () {
      view
        ..toggleToken('+a')
        ..toggleToken('+b');
      notifications = 0;
      view.pruneTokens({'+b', '+c'});
      expect(view.filter.tokens, {'+b'});
      expect(notifications, 1);
    });

    test('setFilter replaces the whole filter', () {
      const next = TodoFilter(
        dueRange: TodoDueRange.next7,
        tokens: {'@x'},
        sort: TodoSort.creation,
      );
      view.setFilter(next);
      expect(view.filter, next);
      expect(notifications, 1);
    });

    test('a view can start from a filter', () {
      final started = TodoListView(filter: const TodoFilter(tokens: {'+a'}));
      addTearDown(started.dispose);
      expect(started.activeFilterCount, 1);
    });
  });

  group('the Todo column', () {
    test('a range row sets the range and clears the tokens, the sort kept', () {
      view
        ..toggleToken('+a')
        ..toggleToken('@b')
        ..setSort(TodoSort.priority)
        ..showRange(TodoDueRange.today);
      expect(
        view.filter,
        const TodoFilter(dueRange: TodoDueRange.today, sort: TodoSort.priority),
      );
    });

    test('a token row selects that token alone, at every date', () {
      view
        ..setDueRange(TodoDueRange.overdue)
        ..toggleToken('+a')
        ..setSort(TodoSort.creation)
        ..showToken('#x');
      expect(
        view.filter,
        const TodoFilter(tokens: {'#x'}, sort: TodoSort.creation),
      );
    });

    test('the selected row is the one the filter matches exactly', () {
      expect(view.showsRange(TodoDueRange.all), isTrue);
      expect(view.showsRange(TodoDueRange.today), isFalse);
      view.showRange(TodoDueRange.overdue);
      expect(view.showsRange(TodoDueRange.overdue), isTrue);
      expect(view.showsRange(TodoDueRange.all), isFalse);
      view.showToken('+home');
      expect(view.showsToken('+home'), isTrue);
      expect(view.showsToken('@home'), isFalse);
      expect(view.showsRange(TodoDueRange.all), isFalse);
      // The sort is not part of what a row means.
      view.setSort(TodoSort.priority);
      expect(view.showsToken('+home'), isTrue);
    });

    test('a combination of the toolbar is no row', () {
      view
        ..setDueRange(TodoDueRange.today)
        ..toggleToken('+home');
      expect(view.showsRange(TodoDueRange.today), isFalse);
      expect(view.showsToken('+home'), isFalse);
      view
        ..clearFilters()
        ..toggleToken('+home')
        ..toggleToken('@phone');
      expect(view.showsToken('+home'), isFalse, reason: 'two tokens');
      view
        ..clearFilters()
        ..toggleToken('+home')
        ..setDueRange(TodoDueRange.overdue);
      expect(view.showsToken('+home'), isFalse, reason: 'a range too');
    });

    test('a row asks for the top, even when it changes nothing', () {
      expect(view.topRequests, 0);
      view.showRange(TodoDueRange.today);
      expect(view.topRequests, 1);
      notifications = 0;
      view.showRange(TodoDueRange.today);
      expect(view.topRequests, 2);
      expect(notifications, 1, reason: 'the list is told to start over');
      view.setDueRange(TodoDueRange.noDate);
      expect(view.topRequests, 2, reason: 'the toolbar does not ask');
    });
  });

  group('collapsed sections', () {
    test('the fresh start is the settings default, and it folds Done '
        '(#1014)', () {
      // One spelling of what a fresh device folds: the settings layer owns
      // it, the view starts from it, and it is the Done section's id.
      expect(TodoListView().collapsed, defaultTodoCollapsedSections);
      expect(TodoListView().collapsed, {todoDoneSectionId});
    });

    test('Done starts folded, the rest open', () {
      expect(view.isCollapsed('done'), isTrue);
      expect(view.isCollapsed('due.today'), isFalse);
      expect(view.collapsed, {'done'});
    });

    test('toggleSection flips, notifies and reports the new set', () {
      view.toggleSection('done');
      expect(view.isCollapsed('done'), isFalse);
      view.toggleSection('due.later');
      expect(view.isCollapsed('due.later'), isTrue);
      expect(notifications, 2);
      expect(saved, [
        <String>{},
        {'due.later'},
      ]);
    });

    test('the reported set is a copy', () {
      view.toggleSection('priority.A');
      saved.single.add('stray');
      expect(view.isCollapsed('stray'), isFalse);
      expect(() => view.collapsed.add('stray'), throwsUnsupportedError);
    });

    test('a view starts from the sections it is given', () {
      final started = TodoListView(collapsed: {'due.none'});
      addTearDown(started.dispose);
      expect(started.isCollapsed('done'), isFalse);
      expect(started.isCollapsed('due.none'), isTrue);
    });

    test('restoreCollapsed takes the persisted set without reporting it', () {
      view.restoreCollapsed({'due.later', 'done'});
      expect(view.collapsed, {'due.later', 'done'});
      expect(notifications, 1);
      expect(saved, isEmpty);
      view.restoreCollapsed({'done', 'due.later'});
      expect(notifications, 1, reason: 'the same set is not a change');
    });

    test('a section toggled before the stored set arrives is kept', () {
      view
        ..toggleSection('priority.A')
        ..restoreCollapsed({'due.later'});
      expect(view.collapsed, {'done', 'priority.A'});
    });

    test('without a callback toggling still works', () {
      final bare = TodoListView();
      addTearDown(bare.dispose);
      bare.toggleSection('done');
      expect(bare.isCollapsed('done'), isFalse);
    });

    test('the filter does not touch the folded sections', () {
      view
        ..setDueRange(TodoDueRange.overdue)
        ..clearFilters();
      expect(view.collapsed, {'done'});
      expect(saved, isEmpty);
    });
  });
}
