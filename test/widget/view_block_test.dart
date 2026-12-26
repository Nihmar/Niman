// #1599: a `view` fence drawn as the notes it asks for, in the read view and in
// `live`; a row that opens its note, a card moved to another column, the block
// following the index, and an error in the place of the answer.
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/markdown/read_parser.dart';
import 'package:niman/src/markdown/render/fence_scope.dart';
import 'package:niman/src/markdown/render/markdown_read_view.dart';
import 'package:niman/src/markdown/render/markdown_theme.dart';
import 'package:niman/src/markdown/source_buffer.dart';
import 'package:niman/src/markdown/surface.dart';
import 'package:niman/src/markdown/surface_controller.dart';
import 'package:niman/src/preview/math_cache.dart';
import 'package:niman/src/projects/built_in_types.dart';
import 'package:niman/src/projects/projects_state.dart';
import 'package:niman/src/ui/kinds/kanban/kanban_query_store.dart';
import 'package:niman/src/ui/projects/project_sheets.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:niman/src/ui/views/editor/view_editor.dart';
import 'package:niman/src/ui/views/note_view_blocks.dart';

import '../fakes/fake_library_session.dart';
import '../fakes/indexed_library.dart';
import '../fakes/shell_harness.dart';

String _note(String body) => 'Intro\n\n```view\n$body\n```\n\nTail\n';

void main() {
  // One index a test: two pumps are two libraries.
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  late FakeLibrarySession session;
  late IndexedLibrary index;
  late ProjectSheets sheets;
  late List<String> opened;

  Finder key(String name) => find.byKey(Key(name));

  /// Pumps [surface] over a library of four scenes of the project Tides.
  Future<void> pump(
    WidgetTester tester,
    Widget Function(MarkdownTheme theme) surface,
  ) async {
    session = FakeLibrarySession();
    await session.open('/library', create: true);
    await ensureProjectType(session, AppStrings.novelType);
    final _ = await session.ensureFolder('Tides');
    for (final MapEntry(key: name, value: text) in {
      'Tides': '---\ntype: project\nproject: ${AppStrings.novelType}\n---\n',
      'Fog': '---\ntype: scene\nstatus: Draft\n---\n',
      'Lamp': '---\ntype: scene\nstatus: Idea\n---\n',
      'Salt': '---\ntype: scene\nstatus: Idea\nwhen: 312-08-17\n---\n',
      'Never': '---\ntype: scene\nstatus: [Idea, Draft]\n---\n',
    }.entries) {
      await session.createNote(parentPath: 'Tides', name: name, content: text);
    }
    index = IndexedLibrary(session);
    await index.reindex();
    opened = [];
    final state = ProjectsState(session);
    sheets = ProjectSheets(
      state: state,
      pickLink: (_, _, _) async => null,
      make: (_, _, _, _) async => null,
      linkTo: (path) async => '[[$path]]',
      openNote: opened.add,
    );
    final (library, read, shown) = (session, index, sheets);
    addTearDown(() async {
      shown.dispose();
      state.dispose();
      await read.db.close();
      await library.dispose();
    });
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          kanbanQueryStoreProvider.overrideWithValue(
            SessionQueryStore(session),
          ),
        ],
        child: MaterialApp(
          home: Scaffold(
            body: FenceScope(
              builders: {
                'view': NoteViewBlocks(
                  sheets: sheets,
                  notePath: 'Tides/Tides.md',
                ),
              },
              child: Builder(
                builder: (context) => surface(markdownThemeOf(context)),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> pumpRead(WidgetTester tester, String body) => pump(
    tester,
    (_) => MarkdownReadView(
      buffer: SourceBuffer.fromText(_note(body)),
      parser: ReadParser(),
      mathCache: MathCache(),
    ),
  );

  testWidgets('a table, whose rows open their notes', (tester) async {
    await pumpRead(
      tester,
      'find: type:scene\nfields: title, when, status\nsort: when\n'
      'group: status',
    );
    expect(find.textContaining('${AppStrings.novelScene} · 4'), findsOneWidget);
    expect(find.text('August 17, 312'), findsOneWidget);
    expect(find.text('Idea · 3'), findsOneWidget);
    expect(find.text('Draft · 2'), findsOneWidget);
    expect(find.textContaining('type:scene'), findsNothing);
    await tester.tap(key('view-row-Tides/Fog.md'));
    expect(opened, ['Tides/Fog.md']);

    // It follows the index.
    await session.createNote(
      parentPath: 'Tides',
      name: 'New',
      content: '---\ntype: scene\n---\n',
    );
    await index.reindex();
    session.notify();
    await tester.pumpAndSettle();
    expect(find.text('New'), findsOneWidget);
    expect(find.textContaining('${AppStrings.novelScene} · 5'), findsOneWidget);
  });

  testWidgets('columns, and a card moved writes the field', (tester) async {
    await pumpRead(tester, 'find: type:scene\nshow: columns');
    Finder column(String name) => key('view-column-$name');
    Finder card(String name) => find.descendant(
      of: column(name),
      matching: key('view-card-Tides/Fog.md'),
    );
    expect(card(AppStrings.novelDraft), findsOneWidget);
    // A value of the type that no scene has is a column too.
    expect(column(AppStrings.novelRevision), findsOneWidget);

    await tester.tap(key('view-move-Tides/Fog.md'));
    await tester.pumpAndSettle();
    await tester.tap(key('view-move-to-${AppStrings.novelIdea}'));
    await tester.pumpAndSettle();
    // The index has not read it again: the card is where it was put.
    expect(card(AppStrings.novelIdea), findsOneWidget);
    expect(
      await session.readNote('Tides/Fog.md'),
      contains('status: ${AppStrings.novelIdea}'),
    );
    await index.reindex();
    session.notify();
    await tester.pumpAndSettle();
    expect(card(AppStrings.novelIdea), findsOneWidget);

    final drag = await tester.startGesture(tester.getCenter(find.text('Fog')));
    await tester.pump(const Duration(seconds: 1));
    await drag.moveTo(tester.getCenter(column(AppStrings.novelDraft)));
    await tester.pump();
    await drag.up();
    await tester.pumpAndSettle();
    expect(card(AppStrings.novelDraft), findsOneWidget);
    // One with two values is in both, and only the one it is taken from goes.
    Finder never(String name) => find.descendant(
      of: column(name),
      matching: key('view-card-Tides/Never.md'),
    );
    expect(key('view-card-Tides/Never.md'), findsNWidgets(2));
    await tester.tap(
      find.descendant(
        of: column(AppStrings.novelIdea),
        matching: key('view-move-Tides/Never.md'),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(key('view-move-to-${AppStrings.novelRevision}'));
    await tester.pumpAndSettle();
    expect(never(AppStrings.novelIdea), findsNothing);
    expect(never(AppStrings.novelRevision), findsOneWidget);
    expect(never(AppStrings.novelDraft), findsOneWidget);
    expect(
      await session.readNote('Tides/Never.md'),
      contains('status: [${AppStrings.novelRevision}, Draft]'),
    );
  }, variant: const TargetPlatformVariant({TargetPlatform.linux}));

  testWidgets('cards and counts', (tester) async {
    await pumpRead(tester, 'find: type:scene\nshow: cards\nfields: status');
    expect(key('view-card-Tides/Salt.md'), findsOneWidget);
    await pumpRead(tester, 'find: type:scene\nshow: counts');
    expect(
      find.descendant(
        of: key('view-count-${AppStrings.novelIdea}'),
        matching: find.text('3'),
      ),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('a line it cannot read is told in its place', (tester) async {
    await pumpRead(tester, 'find: type:scene\nfeilds: title');
    expect(key('todo-block-error-2'), findsOneWidget);
    expect(find.textContaining('fields'), findsOneWidget);
    expect(key('view-row-Tides/Fog.md'), findsNothing);
  });

  testWidgets('in live it is drawn, and its source is there with the caret in '
      'it', (tester) async {
    const body = 'find: type:scene';
    final buffer = SourceBuffer.fromText(_note(body));
    final surface = MarkdownSurfaceController(buffer);
    await pump(
      tester,
      (theme) => MarkdownSurface(
        buffer: buffer,
        mode: MarkdownSurfaceMode.live,
        theme: theme,
        showLineNumbers: false,
        mathCache: MathCache(),
        surface: surface,
      ),
    );
    expect(key('view-row-Tides/Fog.md'), findsOneWidget);
    await tester.tap(key('todo-block-head'));
    await tester.pumpAndSettle();
    expect(key('view-row-Tides/Fog.md'), findsNothing);
    expect(find.textContaining(body, findRichText: true), findsOneWidget);
    expect(buffer.text, _note(body));
  });

  group('its editor', () {
    late String? made;
    late int asText;

    /// Opens it on [source] over a window of [size].
    Future<void> open(
      WidgetTester tester,
      String? source, {
      Size size = const Size(1200, 900),
    }) async {
      setSurfaceSize(tester, size);
      (made, asText) = ('nothing', 0);
      await pump(
        tester,
        (_) => Builder(
          builder: (context) => TextButton(
            onPressed: () async => made = await showViewEditor(
              context,
              sheets: sheets,
              notePath: 'Tides/Tides.md',
              source: source,
              onShowText: source == null ? null : () => asText++,
            ),
            child: const Text('open'),
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
    }

    Future<void> tap(WidgetTester tester, String name) async {
      await tester.ensureVisible(key(name));
      await tester.pumpAndSettle();
      await tester.tap(key(name));
      await tester.pumpAndSettle();
    }

    testWidgets('makes a block, and shows it meanwhile', (tester) async {
      await open(tester, null);
      expect(find.text(AppStrings.viewInsert), findsOneWidget);
      await tap(tester, 'view-kind-scene');
      expect(key('view-row-Tides/Fog.md'), findsOneWidget);
      expect(key('view-row-Tides/Tides.md'), findsNothing);

      // A condition with nothing to compare with yet asks nothing.
      await tap(tester, 'view-condition-add');
      await tap(tester, 'view-condition-0-key');
      await tap(tester, 'view-condition-key-status');
      await tap(tester, 'view-condition-0-test');
      await tap(tester, 'view-condition-test-equals');
      expect(key('view-row-Tides/Fog.md'), findsOneWidget);
      await tap(tester, 'view-condition-0-value');
      await tap(tester, 'view-condition-value-${AppStrings.novelIdea}');
      expect(key('view-row-Tides/Fog.md'), findsNothing);
      expect(key('view-row-Tides/Salt.md'), findsOneWidget);

      await tap(tester, 'view-field-add');
      await tap(tester, 'view-field-add-when');
      expect(find.text('August 17, 312'), findsOneWidget);
      await tap(tester, 'view-show-cards');
      expect(key('view-card-Tides/Salt.md'), findsOneWidget);
      expect(find.text(AppStrings.viewHintCards), findsOneWidget);

      await tap(tester, 'view-sort');
      await tap(tester, 'view-sort-when');
      await tap(tester, 'view-sort-down');
      await tap(tester, 'view-limit');
      await tap(tester, 'view-limit-8');
      // A step goes back, and on again.
      await tap(tester, 'builder-undo');
      await tap(tester, 'builder-redo');
      await tap(tester, 'view-editor-save');
      expect(
        made,
        'find: type:scene status:${AppStrings.novelIdea}\nshow: cards\n'
        'fields: title, when\nsort: -when\nlimit: 8',
      );
    });

    testWidgets('opens one with a wrong line, to say it again', (tester) async {
      await open(tester, 'find: type:scene fog\nfeilds: when\nsort: when');
      expect(key('todo-block-error-2'), findsOneWidget);
      expect(
        tester.widget<TextField>(key('view-rest')).controller!.text,
        'fog',
      );
      await tap(tester, 'view-field-add');
      await tap(tester, 'view-field-add-when');
      await tap(tester, 'view-field-remove-title');
      await tap(tester, 'view-editor-save');
      expect(made, 'find: type:scene fog\nfields: when\nsort: when');
    });

    testWidgets('is a page on a phone, and asks before it gives up', (
      tester,
    ) async {
      await open(tester, 'show: checks', size: const Size(400, 800));
      expect(key('view-editor-dialog'), findsNothing);
      expect(key('view-kind-scene'), findsNothing);
      await tap(tester, 'view-editor-text');
      expect((made, asText), (null, 1));

      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      await tap(tester, 'view-show-timeline');
      await tap(tester, 'view-editor-close');
      await tap(tester, 'view-editor-discard');
      expect(made, isNull);

      // Nothing changed is nothing to write.
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      made = 'nothing';
      await tap(tester, 'view-editor-save');
      expect(made, isNull);
      expect(tester.takeException(), isNull);
    });
  });
}
