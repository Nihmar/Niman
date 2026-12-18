// The Todo place's column: the five due ranges and the projects, contexts
// and tags of the open tasks, each with its count; a row sets the list's
// filter, and the selected row is the one the filter matches exactly. It
// stands before the file is read, and nothing in it moves as data lands.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/todo/todo_controller.dart';
import 'package:niman/src/todo/todo_filter.dart';
import 'package:niman/src/todo/todo_list_view.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:niman/src/ui/todo_column/todo_column.dart';
import 'package:niman/src/ui/todo_column/todo_column_row.dart';
import 'package:niman/src/ui/todo_tab.dart';

import '../fakes/fake_library_session.dart';
import '../fakes/fake_todo_source.dart';

void main() {
  DateTime clock() => DateTime(2026, 9, 7);

  late FakeLibrarySession session;
  late FakeTodoSource source;
  late TodoController controller;
  late TodoListView view;

  setUp(() async {
    session = FakeLibrarySession();
    await session.open('/fake', create: false);
  });

  tearDown(() => controller.dispose());

  /// The column, and the list beside it when [withList].
  Future<void> pumpColumn(
    WidgetTester tester, {
    List<String> todo = const [],
    bool read = true,
    bool pointer = true,
    bool withList = false,
  }) async {
    source = FakeTodoSource(todo: todo);
    controller = TodoController(
      session: session,
      clock: clock,
      refreshDebounce: const Duration(milliseconds: 1),
      sourceFactory: (_) => source,
    );
    view = TodoListView();
    addTearDown(view.dispose);
    tester.view.physicalSize = const Size(1000, 700);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(
          visualDensity: pointer
              ? VisualDensity.compact
              : VisualDensity.standard,
        ),
        home: Scaffold(
          body: Row(
            children: [
              SizedBox(
                width: 260,
                child: TodoColumn(
                  controller: controller,
                  view: view,
                  headerHeight: 38,
                  clock: clock,
                ),
              ),
              if (withList)
                Expanded(
                  child: TodoTab(
                    controller: controller,
                    view: view,
                    clock: clock,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
    if (read && !withList) await controller.open();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 20));
  }

  Finder row(String key) => find.byKey(Key('todo-column-$key'));
  TodoColumnRow rowOf(WidgetTester tester, String key) =>
      tester.widget<TodoColumnRow>(row(key));
  Finder countIn(String key) =>
      find.descendant(of: row(key), matching: find.byType(Text));

  const tasks = [
    'late due:2026-09-01 +home @phone',
    'now due:2026-09-07 +home #urgent',
    'edge due:2026-09-14 @phone',
    'undated +work',
  ];

  testWidgets('it is headed by the place, then the rows with their counts', (
    tester,
  ) async {
    await pumpColumn(tester, todo: tasks);
    expect(
      tester.widget<Text>(find.byKey(const Key('todo-header-title'))).data,
      AppStrings.todoTitle,
    );
    String label(String key) => tester.widget<TodoColumnRow>(row(key)).label;
    expect(label('all'), AppStrings.todoAllDates);
    expect(label('overdue'), AppStrings.todoDueOverdue);
    expect(label('today'), AppStrings.todoDueToday);
    expect(label('next7'), AppStrings.todoDueNext7);
    expect(label('noDate'), AppStrings.todoDueNoDate);
    expect(rowOf(tester, 'all').count, 4);
    expect(rowOf(tester, 'overdue').count, 1);
    expect(rowOf(tester, 'today').count, 1);
    expect(rowOf(tester, 'next7').count, 2);
    expect(rowOf(tester, 'noDate').count, 1);

    // The groups, each with its rows by name, the sign off.
    expect(find.text(AppStrings.todoColumnProjects), findsOne);
    expect(find.text(AppStrings.todoColumnContexts), findsOne);
    expect(find.text(AppStrings.todoColumnTags), findsOne);
    expect(rowOf(tester, '+home').label, 'home');
    expect(rowOf(tester, '+home').count, 2);
    expect(rowOf(tester, '@phone').count, 2);
    expect(rowOf(tester, '#urgent').count, 1);
    final top = tester.getTopLeft;
    expect(top(row('+home')).dy, lessThan(top(row('+work')).dy));
    expect(
      top(find.text(AppStrings.todoColumnProjects)).dy,
      lessThan(top(row('+home')).dy),
    );
    expect(
      top(row('+work')).dy,
      lessThan(top(find.text(AppStrings.todoColumnContexts)).dy),
    );
  });

  testWidgets('a range with no task shows no number', (tester) async {
    await pumpColumn(tester, todo: ['undated +work']);
    expect(rowOf(tester, 'overdue').count, 0);
    expect(
      tester.widget<Text>(countIn('overdue').last).data,
      isEmpty,
      reason: 'the place is there, the figure is not',
    );
    expect(tester.widget<Text>(countIn('all').last).data, '1');
  });

  testWidgets('a group with no token is not there', (tester) async {
    await pumpColumn(tester, todo: ['plain task', 'x done +gone']);
    expect(find.text(AppStrings.todoColumnProjects), findsNothing);
    expect(find.text(AppStrings.todoColumnContexts), findsNothing);
    expect(find.text(AppStrings.todoColumnTags), findsNothing);
    expect(row('+gone'), findsNothing);
  });

  testWidgets('the five ranges stand before the file is read, and nothing '
      'moves as the counts and the groups arrive', (tester) async {
    await pumpColumn(tester, todo: tasks, read: false);
    const keys = ['all', 'overdue', 'today', 'next7', 'noDate'];
    for (final key in keys) {
      expect(row(key), findsOne, reason: key);
      expect(rowOf(tester, key).count, isNull, reason: key);
    }
    expect(find.text(AppStrings.todoColumnProjects), findsNothing);
    final before = {for (final key in keys) key: tester.getRect(row(key))};
    final countPlace = tester.getRect(countIn('all').last);

    await controller.open();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 20));

    expect(rowOf(tester, 'all').count, 4);
    expect(find.text(AppStrings.todoColumnProjects), findsOne);
    for (final key in keys) {
      expect(tester.getRect(row(key)), before[key], reason: key);
    }
    expect(tester.getRect(countIn('all').last), countPlace);
  });

  testWidgets('a pointer gets 34 px rows, with a 6 px radius', (tester) async {
    await pumpColumn(tester, todo: tasks);
    expect(tester.getSize(row('all')).height, 34);
    expect(tester.getSize(row('+home')).height, 34);
    final ink = tester.widget<Material>(
      find.descendant(of: row('all'), matching: find.byType(Material)).first,
    );
    expect(ink.borderRadius, BorderRadius.circular(6));
  });

  testWidgets('a thumb gets 48 px rows', (tester) async {
    await pumpColumn(tester, todo: tasks, pointer: false);
    expect(tester.getSize(row('all')).height, 48);
    expect(tester.getSize(row('@phone')).height, 48);
  });

  group('a row sets the shared filter', () {
    testWidgets('a range row sets the range and clears the tokens, the sort '
        'kept', (tester) async {
      await pumpColumn(tester, todo: tasks);
      view
        ..toggleToken('+home')
        ..setSort(TodoSort.priority);
      await tester.pump();
      await tester.tap(row('today'));
      await tester.pump();
      expect(
        view.filter,
        const TodoFilter(dueRange: TodoDueRange.today, sort: TodoSort.priority),
      );
      expect(rowOf(tester, 'today').selected, isTrue);
      expect(rowOf(tester, 'all').selected, isFalse);
    });

    testWidgets('a token row selects only that token, at every date', (
      tester,
    ) async {
      await pumpColumn(tester, todo: tasks);
      view
        ..setDueRange(TodoDueRange.overdue)
        ..toggleToken('@phone');
      await tester.tap(row('+home'));
      await tester.pump();
      expect(view.filter, const TodoFilter(tokens: {'+home'}));
      expect(rowOf(tester, '+home').selected, isTrue);
      await tester.tap(row('#urgent'));
      await tester.pump();
      expect(view.filter.tokens, {'#urgent'});
      expect(rowOf(tester, '+home').selected, isFalse);
    });

    testWidgets('a combination of the toolbar leaves no row selected', (
      tester,
    ) async {
      await pumpColumn(tester, todo: tasks);
      expect(rowOf(tester, 'all').selected, isTrue, reason: 'the start');
      view
        ..setDueRange(TodoDueRange.today)
        ..toggleToken('+home');
      await tester.pump();
      for (final key in ['all', 'overdue', 'today', 'next7', 'noDate']) {
        expect(rowOf(tester, key).selected, isFalse, reason: key);
      }
      expect(rowOf(tester, '+home').selected, isFalse);
      view.clearFilters();
      await tester.pump();
      expect(rowOf(tester, 'all').selected, isTrue);
    });
  });

  testWidgets('a tag the edits add or take away does not scroll the column', (
    tester,
  ) async {
    await pumpColumn(tester, todo: [for (var i = 10; i < 50; i++) 'task +p$i']);
    ScrollPosition position() => tester
        .state<ScrollableState>(
          find.descendant(
            of: find.byKey(const Key('todo-column-list')),
            matching: find.byType(Scrollable),
          ),
        )
        .position;
    position().jumpTo(300);
    await tester.pump();
    expect(position().pixels, 300);
    final extent = position().maxScrollExtent;

    // The row is above the viewport, where a builder list holds none: the
    // list is a row longer, and where it stood it stands.
    await controller.add('new +a01');
    await tester.pump(const Duration(milliseconds: 20));
    expect(position().maxScrollExtent, closeTo(extent + 34, 1));
    expect(position().pixels, 300);

    await controller.add('last +zz9');
    await tester.pump(const Duration(milliseconds: 20));
    expect(position().pixels, 300);

    await controller.deleteTodo(controller.snapshot!.todo.last);
    await tester.pump(const Duration(milliseconds: 20));
    expect(row('+zz9'), findsNothing);
    expect(position().pixels, 300);
  });

  testWidgets('a row starts the list from its top and leaves its state', (
    tester,
  ) async {
    await pumpColumn(
      tester,
      todo: [for (var i = 0; i < 60; i++) 'task $i +p due:2026-09-07'],
      withList: true,
    );
    await tester.pump(const Duration(milliseconds: 50));
    ScrollPosition list() => tester
        .state<ScrollableState>(
          find.descendant(
            of: find.byKey(const Key('todo-list')),
            matching: find.byType(Scrollable),
          ),
        )
        .position;
    final tab = tester.state(find.byType(TodoTab));
    list().jumpTo(600);
    await tester.pump();
    expect(list().pixels, 600);

    await tester.tap(row('today'));
    await tester.pump();
    await tester.pump();
    expect(list().pixels, 0);
    expect(tester.state(find.byType(TodoTab)), same(tab));

    // A row that changes nothing starts it over all the same.
    list().jumpTo(300);
    await tester.pump();
    await tester.tap(row('today'));
    await tester.pump();
    await tester.pump();
    expect(list().pixels, 0);
  });
}
