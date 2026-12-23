// #1064: the tree reads each folder once per revision, and in pages. Opening
// a folder reads that folder, closing one reads nothing, and a big folder
// reads a page until the list scrolls to the end of it.
//
// #1200: the pages are the tree's `TreePages` now, which replaced
// `TreeChildCache`, and the claims are held over the rows read, whether by
// keyset (`pageCalls`) or by position (`atCalls`). What changed on purpose:
// a folder closed lets go of its pages, so opening it again reads one page
// where it read none (the counts, which are small, are still held); and a
// page left behind by the scroll is dropped, so a list scrolled to its end
// holds the window and not the pages passed.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/ui/tree.dart';
import 'package:niman/src/ui/tree_marks.dart';

import '../fakes/fake_library_session.dart';

void main() {
  late FakeLibrarySession controller;

  setUp(() async {
    controller = FakeLibrarySession();
    await controller.open('/lib', create: false);
  });

  tearDown(() async {
    await controller.close();
    await controller.dispose();
  });

  /// How many pages of rows were read, by keyset or by position.
  int rowReads() => controller.pageCalls + controller.atCalls;

  /// A tree whose open folders are [expanded], and whose pages are
  /// [pageSize] children.
  Widget tree(ValueNotifier<Set<String>> expanded, {int pageSize = 2000}) {
    return MaterialApp(
      home: Scaffold(
        body: ValueListenableBuilder<Set<String>>(
          valueListenable: expanded,
          builder: (context, open, _) => NoteTree(
            controller: controller,
            selectedPath: null,
            expanded: open,
            pageSize: pageSize,
            onToggle: (_) {},
            onSelect: (_) {},
          ),
        ),
      ),
    );
  }

  testWidgets('opening a folder reads it alone, closing one reads nothing', (
    tester,
  ) async {
    await controller.createFolder(parentPath: '', name: 'docs');
    await controller.createFolder(parentPath: '', name: 'other');
    await controller.createNote(parentPath: 'docs', name: 'inside');
    await controller.createNote(parentPath: 'other', name: 'beside');
    final expanded = ValueNotifier<Set<String>>(const {});
    addTearDown(expanded.dispose);
    await tester.pumpWidget(tree(expanded));
    await tester.pumpAndSettle();
    expect(rowReads(), 1, reason: 'the root');

    expanded.value = {'docs'};
    await tester.pumpAndSettle();
    expect(find.text('inside.md'), findsOneWidget);
    expect(rowReads(), 2, reason: 'docs alone, not the root again');

    expanded.value = {'docs', 'other'};
    await tester.pumpAndSettle();
    expect(find.text('beside.md'), findsOneWidget);
    expect(rowReads(), 3, reason: 'other alone');

    expanded.value = {'other'};
    await tester.pumpAndSettle();
    expect(find.text('inside.md'), findsNothing);
    expect(rowReads(), 3, reason: 'closing reads nothing');

    // Opened again: its page was let go when it closed, so it is read again —
    // one page, and not its count, which was held.
    final counted = controller.countCalls;
    expanded.value = {'docs', 'other'};
    await tester.pumpAndSettle();
    expect(find.text('inside.md'), findsOneWidget);
    expect(rowReads(), 4, reason: "docs's page, once");
    expect(controller.countCalls, counted, reason: 'the counts were held');
  });

  testWidgets('a change reads the open folders again, once', (tester) async {
    await controller.createFolder(parentPath: '', name: 'docs');
    await controller.createNote(parentPath: 'docs', name: 'inside');
    final expanded = ValueNotifier<Set<String>>(const {'docs'});
    addTearDown(expanded.dispose);
    await tester.pumpWidget(tree(expanded));
    await tester.pumpAndSettle();
    final before = rowReads();

    await controller.createNote(parentPath: 'docs', name: 'fresh');
    await tester.pumpAndSettle();

    expect(find.text('fresh.md'), findsOneWidget);
    expect(rowReads() - before, 2, reason: 'the root and docs');
  });

  testWidgets('a note saved in place reads its own folder again, alone', (
    tester,
  ) async {
    // #1132: a title typed into a note's frontmatter re-read every open
    // folder after each save. The save says which folder it moved rows in.
    await controller.createFolder(parentPath: '', name: 'docs');
    await controller.createFolder(parentPath: '', name: 'other');
    await controller.createNote(parentPath: 'docs', name: 'inside');
    await controller.createNote(parentPath: 'other', name: 'beside');
    final expanded = ValueNotifier<Set<String>>(const {'docs', 'other'});
    addTearDown(expanded.dispose);
    await tester.pumpWidget(tree(expanded));
    await tester.pumpAndSettle();
    final before = rowReads();

    await controller.saveNote(
      'docs/inside.md',
      '---\ntitle: Renamed by its title\n---\n',
    );
    await tester.pumpAndSettle();

    expect(find.text('Renamed by its title'), findsOneWidget);
    expect(find.text('beside.md'), findsOneWidget);
    expect(rowReads() - before, 1, reason: 'docs alone');
  });

  // A conversion writes its files into a folder while the pages it reads are
  // still marked: each file asked the index after every mark, and read every
  // open folder again.
  testWidgets('files made in a folder read it alone, and ask of no mark', (
    tester,
  ) async {
    await controller.createFolder(parentPath: '', name: 'books');
    await controller.createFolder(parentPath: '', name: 'pages');
    for (var i = 0; i < 5; i++) {
      await controller.createNote(parentPath: 'pages', name: 'page$i');
    }
    final marks = TreeMarks();
    addTearDown(marks.dispose);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: NoteTree(
            controller: controller,
            selectedPath: null,
            expanded: const {'books', 'pages'},
            marks: marks,
            onToggle: (_) {},
            onSelect: (_) {},
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    marks.addAll([for (var i = 0; i < 5; i++) 'pages/page$i.md']);
    final books = (await controller.ops!.find('books'))!.id;
    // The first read after the marks were made asks after them.
    controller.bumpTree(folders: {books});
    await tester.pumpAndSettle();
    final reads = rowReads();
    final asked = controller.missingAsked.length;

    for (var i = 0; i < 4; i++) {
      controller.bumpTree(folders: {books});
      await tester.pumpAndSettle();
    }
    expect(controller.missingAsked.length, asked, reason: 'no row went');
    expect(rowReads() - reads, lessThanOrEqualTo(4), reason: 'books alone');
    expect(marks.length, 5);

    // A marked row that goes is still let go of.
    await controller.delete('pages/page3.md');
    await tester.pumpAndSettle();
    expect(marks.contains('pages/page3.md'), isFalse);
    expect(marks.length, 4);
  });

  testWidgets('a big folder is read a page at a time as the list scrolls', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 300);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    for (var i = 0; i < 100; i++) {
      await controller.createNote(
        parentPath: '',
        name: 'n${i.toString().padLeft(3, '0')}',
      );
    }
    final expanded = ValueNotifier<Set<String>>(const {});
    addTearDown(expanded.dispose);
    await tester.pumpWidget(tree(expanded, pageSize: 20));
    await tester.pumpAndSettle();

    expect(rowReads(), 1, reason: 'one page of twenty');
    expect(find.text('n000.md'), findsOneWidget);

    // Scroll to the end of what is loaded, and then of what comes.
    final list = find.byKey(const Key('note-tree-list'));
    for (var i = 0; i < 40; i++) {
      await tester.drag(list, const Offset(0, -400));
      await tester.pumpAndSettle();
    }

    expect(find.text('n099.md'), findsOneWidget);
    expect(rowReads(), 5, reason: 'five pages of twenty, no more');
  });
}
