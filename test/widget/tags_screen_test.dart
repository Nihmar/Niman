// T-M3-06 AC: tag list with counts (frontmatter + inline sources), tap a
// tag → its notes in path order → open; normalization is the indexer's job
// (unit-covered), the screen shows the stored names.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/ui/search_request.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:niman/src/ui/tags_screen.dart';

import '../fakes/fake_library_session.dart';
import '../fakes/fake_tag_source.dart';

void main() {
  late FakeLibrarySession session;
  late FakeTagSource source;
  final opened = <String>[];

  Widget buildApp({bool tree = false}) {
    return MaterialApp(
      home: Scaffold(
        body: TagsScreen(
          controller: session,
          onOpenNote: opened.add,
          onBack: () {},
          sourceOverride: source,
          tree: tree,
        ),
      ),
    );
  }

  setUp(() {
    session = FakeLibrarySession();
    source = FakeTagSource(
      tags: {
        'work': ['Docs/a.md', 'b.md'],
        'ideas': ['Docs/a.md', 'Docs/b.md', 'c.md'],
        'solo': ['x.md'],
      },
    );
    opened.clear();
  });

  testWidgets('tag list shows counts, most used first', (tester) async {
    await tester.pumpWidget(buildApp());
    await tester.pump();
    await tester.pump();

    expect(find.byKey(const Key('tags-list')), findsOne);
    expect(find.text('#ideas'), findsOne);
    expect(find.text('#work'), findsOne);
    expect(find.text('#solo'), findsOne);
    // ideas (3) before work (2) before solo (1); the trailing count text.
    final ideasTile = tester.widget<ListTile>(find.byKey(const Key('tag-0')));
    expect((ideasTile.trailing! as Text).data, '3');
  });

  testWidgets('tapping a tag shows its notes in path order', (tester) async {
    await tester.pumpWidget(buildApp());
    await tester.pump();
    await tester.pump();

    await tester.tap(find.text('#work'));
    await tester.pump();
    await tester.pump();

    expect(find.byKey(const Key('tag-notes')), findsOne);
    final tiles = tester.widgetList<ListTile>(
      find.byWidgetPredicate(
        (w) => w is ListTile && w.key.toString().contains('tag-note-'),
      ),
    );
    final paths = [for (final tile in tiles) (tile.subtitle! as Text).data!];
    expect(paths, ['Docs/a.md', 'b.md']); // path order, not map order
  });

  testWidgets('tapping a note opens it; back returns to the tag list', (
    tester,
  ) async {
    await tester.pumpWidget(buildApp());
    await tester.pump();
    await tester.pump();

    await tester.tap(find.text('#solo'));
    await tester.pump();
    await tester.pump();
    await tester.tap(find.byKey(const Key('tag-note-x.md')));
    expect(opened, ['x.md']);

    await tester.tap(find.byKey(const Key('tags-back')));
    await tester.pump();
    expect(find.byKey(const Key('tags-list')), findsOne);
  });

  testWidgets('no tags: empty state', (tester) async {
    source.tags = {};
    await tester.pumpWidget(buildApp());
    await tester.pump();
    await tester.pump();
    expect(find.text('No tags yet — add a #tag or frontmatter tags'), findsOne);
  });

  testWidgets('wide: the tree nests tags and lists notes under them (#712)', (
    tester,
  ) async {
    source.tags = {
      'work': ['a.md'],
      'work/meetings': ['b.md', 'c.md'],
      'ideas': ['d.md'],
    };
    await tester.pumpWidget(buildApp(tree: true));
    await tester.pump();
    await tester.pump();

    expect(find.byKey(const Key('tags-tree')), findsOne);
    expect(find.byKey(const Key('tag-node-work')), findsOne);
    // The child starts hidden; opening the parent shows it and the
    // parent's own note, not the child's.
    expect(find.byKey(const Key('tag-node-work/meetings')), findsNothing);
    await tester.tap(find.byKey(const Key('tag-node-work')));
    await tester.pump();
    await tester.pump();
    expect(find.byKey(const Key('tag-node-work/meetings')), findsOne);
    expect(find.byKey(const Key('tag-note-a.md')), findsOne);
    expect(find.byKey(const Key('tag-note-b.md')), findsNothing);

    // Opening the child lists its notes; a note opens on tap.
    await tester.tap(find.byKey(const Key('tag-node-work/meetings')));
    await tester.pump();
    await tester.pump();
    expect(find.byKey(const Key('tag-note-b.md')), findsOne);
    await tester.tap(find.byKey(const Key('tag-note-c.md')));
    expect(opened, ['c.md']);
  });

  // #779: the sidebar stays mounted for the session; a tag open in the
  // tree follows the index as notes are tagged and deleted.
  testWidgets('wide: an open tag follows the index (#779)', (tester) async {
    source.tags = {
      'work': ['a.md', 'b.md'],
    };
    await tester.pumpWidget(buildApp(tree: true));
    await tester.pump();
    await tester.pump();
    await tester.tap(find.byKey(const Key('tag-node-work')));
    await tester.pump();
    await tester.pump();
    expect(find.byKey(const Key('tag-note-a.md')), findsOne);

    // A note tagged, another deleted: the index reports the change.
    source.tags = {
      'work': ['b.md', 'c.md'],
      'new': ['c.md'],
    };
    session.bumpContents();
    await tester.pump();
    await tester.pump();
    expect(find.byKey(const Key('tag-note-c.md')), findsOne);
    expect(find.byKey(const Key('tag-note-a.md')), findsNothing);
    expect(find.byKey(const Key('tag-node-new')), findsOne);
  });

  // #779: closing and opening a tag reads its notes again, as the
  // drill-down does on every visit.
  testWidgets('wide: opening a tag again reads its notes again (#779)', (
    tester,
  ) async {
    source.tags = {
      'work': ['a.md'],
    };
    await tester.pumpWidget(buildApp(tree: true));
    await tester.pump();
    await tester.pump();
    await tester.tap(find.byKey(const Key('tag-node-work')));
    await tester.pump();
    await tester.pump();
    expect(find.byKey(const Key('tag-note-a.md')), findsOne);
    await tester.tap(find.byKey(const Key('tag-node-work')));
    await tester.pump();

    source.tags = {
      'work': ['a.md', 'b.md'],
    };
    await tester.tap(find.byKey(const Key('tag-node-work')));
    await tester.pump();
    await tester.pump();
    expect(find.byKey(const Key('tag-note-b.md')), findsOne);
  });

  // #779: a tag asked for elsewhere opens with its ancestors, and each
  // lists its own notes rather than a loading row that never ends.
  testWidgets('wide: a requested tag opens its ancestors with notes (#779)', (
    tester,
  ) async {
    source.tags = {
      'work': ['a.md'],
      'work/meetings': ['b.md'],
    };
    final requests = ValueNotifier<SearchRequest?>(
      const SearchRequest.forTag('work/meetings'),
    );
    addTearDown(requests.dispose);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: TagsScreen(
            controller: session,
            onOpenNote: opened.add,
            onBack: () {},
            sourceOverride: source,
            requests: requests,
            tree: true,
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump();
    await tester.pump();
    expect(find.byKey(const Key('tag-note-b.md')), findsOne);
    expect(find.byKey(const Key('tag-note-a.md')), findsOne);
    expect(find.byType(CircularProgressIndicator), findsNothing);
  });

  testWidgets('a phone keeps the drill-down (#712)', (tester) async {
    await tester.pumpWidget(buildApp());
    await tester.pump();
    await tester.pump();
    expect(find.byKey(const Key('tags-list')), findsOne);
    expect(find.byKey(const Key('tags-tree')), findsNothing);
  });

  group('rename (#1459)', () {
    Future<void> openRenameDialog(WidgetTester tester) async {
      await session.open('/lib', create: true);
      await session.seedFile('a.md', content: 'A #work note\n');
      await session.seedFile('b.md', content: 'Another #work/x one\n');
      source = FakeTagSource(
        tags: {
          'work': ['a.md'],
          'work/x': ['b.md'],
          'job': ['c.md'],
        },
      );
      await tester.pumpWidget(buildApp());
      await tester.pump();
      await tester.pump();
      await tester.longPress(find.text('#work'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('tag-rename-item')));
      await tester.pumpAndSettle();
    }

    testWidgets('a long press offers it, with the count of notes', (
      tester,
    ) async {
      await openRenameDialog(tester);
      expect(find.byKey(const Key('tag-rename-field')), findsOne);
      // The tag and the tag nested under it.
      expect(find.text(AppStrings.tagRenameCount(2)), findsOne);
      expect(
        tester
            .widget<FilledButton>(find.byKey(const Key('tag-rename-confirm')))
            .onPressed,
        isNull,
        reason: "the name is still the tag's own",
      );
    });

    testWidgets('a name in use says it merges, and one that is no tag '
        'cannot be confirmed', (tester) async {
      await openRenameDialog(tester);
      await tester.enterText(find.byKey(const Key('tag-rename-field')), 'job');
      await tester.pump();
      expect(find.text(AppStrings.tagRenameMerge('job')), findsOne);
      expect(find.text(AppStrings.tagRenameMergeAction), findsOne);
      await tester.enterText(find.byKey(const Key('tag-rename-field')), 'a b');
      await tester.pump();
      expect(find.text(AppStrings.tagRenameInvalid), findsOne);
      expect(
        tester
            .widget<FilledButton>(find.byKey(const Key('tag-rename-confirm')))
            .onPressed,
        isNull,
      );
    });

    testWidgets('confirming rewrites the notes through the session', (
      tester,
    ) async {
      await openRenameDialog(tester);
      await tester.enterText(find.byKey(const Key('tag-rename-field')), 'Job');
      await tester.pump();
      await tester.runAsync(() async {
        await tester.tap(find.byKey(const Key('tag-rename-confirm')));
        await Future<void>.delayed(const Duration(milliseconds: 500));
      });
      await tester.pumpAndSettle();
      expect(session.rewrites.single, ['a.md', 'b.md']);
      expect(await session.readNote('a.md'), 'A #job note\n');
      expect(await session.readNote('b.md'), 'Another #job/x one\n');
      expect(find.text(AppStrings.tagRenameDone('job', 2)), findsOne);
    });
  });
}
