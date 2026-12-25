// T-M3-05 AC: debounced (~150 ms) query box, ranked results with path +
// highlighted snippet, paging, superseded queries dropped, click opens the
// note, and the Words/Contains toggle (which is T-M3-08's UI surface).
import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/core/settings/features.dart';
import 'package:niman/src/core/settings/library_features.dart';
import 'package:niman/src/search/passage_needle.dart';
import 'package:niman/src/search/passage_set.dart';
import 'package:niman/src/search/query/query_parser.dart';
import 'package:niman/src/search/query/search_order.dart';
import 'package:niman/src/search/query/search_query.dart';
import 'package:niman/src/search/replace.dart';
import 'package:niman/src/search/search_repo.dart';
import 'package:niman/src/search/task_events.dart';
import 'package:niman/src/search/vocab/suggestion.dart';
import 'package:niman/src/todo/parser.dart';
import 'package:niman/src/todo/todo_store.dart';
import 'package:niman/src/ui/app_shortcuts.dart';
import 'package:niman/src/ui/palette/palette_choice.dart';
import 'package:niman/src/ui/palette/palette_command.dart';
import 'package:niman/src/ui/palette/palette_ranking.dart';
import 'package:niman/src/ui/palette/palette_setting.dart';
import 'package:niman/src/ui/search_passage_reads.dart';
import 'package:niman/src/ui/search_phone/search_phone_actions.dart';
import 'package:niman/src/ui/search_phone/search_phone_host.dart';
import 'package:niman/src/ui/search_phone/search_phone_toolbar.dart';
import 'package:niman/src/ui/search_query_bar.dart';
import 'package:niman/src/ui/search_request.dart';
import 'package:niman/src/ui/search_results_list.dart';
import 'package:niman/src/ui/search_screen.dart';
import 'package:niman/src/ui/search_task_events.dart';
import 'package:niman/src/ui/settings_areas.dart';
import 'package:niman/src/ui/strings.dart';

import '../fakes/fake_library_session.dart';
import '../fakes/fake_note_menu.dart';
import '../fakes/fake_replace_source.dart';
import '../fakes/fake_search_source.dart';
import '../fakes/shell_harness.dart';

SearchHit _hit(String path, {String? title, String? snippet}) => SearchHit(
  noteId: 0,
  path: path,
  title: title ?? path,
  snippet: snippet ?? '',
);

void main() {
  late FakeLibrarySession session;
  late FakeSearchSource source;
  final opened = <String>[];

  Widget buildApp(
    SearchSource searchSource, {
    ReplaceSource? replace,
    bool dense = false,
  }) {
    return MaterialApp(
      theme: dense ? ThemeData(visualDensity: VisualDensity.compact) : null,
      home: Scaffold(
        body: SearchScreen(
          controller: session,
          onOpenNote: opened.add,
          source: searchSource,
          replaceSource: replace,
        ),
      ),
    );
  }

  Widget searchWith(SearchCommands commands) => MaterialApp(
    home: Scaffold(
      body: SearchScreen(
        controller: session,
        onOpenNote: opened.add,
        source: source,
        commands: commands,
      ),
    ),
  );

  setUp(() {
    session = FakeLibrarySession();
    source = FakeSearchSource();
    opened.clear();
  });

  testWidgets('a right click on a hit opens its menu; its rows open the hit '
      'in a new tab, beside or in the tree (#712)', (tester) async {
    source.hits = [_hit('a.md'), _hit('b.md')];
    final asked = <String>[];
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(visualDensity: VisualDensity.compact),
        home: Scaffold(
          body: SearchScreen(
            controller: session,
            onOpenNote: opened.add,
            source: source,
            hitOpens: (
              newTab: (path) => asked.add('tab $path'),
              beside: (path) => asked.add('beside $path'),
              reveal: (path) => asked.add('reveal $path'),
            ),
          ),
        ),
      ),
    );
    await tester.enterText(find.byKey(const Key('search-query')), 'note');
    await tester.pump(const Duration(milliseconds: 200));
    await tester.pump();

    for (final action in ['newtab', 'beside', 'reveal', 'open']) {
      await tester.tap(
        find.byKey(const Key('search-hit-b.md')),
        buttons: kSecondaryButton,
      );
      await tester.pumpAndSettle();
      await session.editRecentSearches((_) => const []);
      await tester.tap(find.byKey(Key('search-hit-action-$action')));
      await tester.pumpAndSettle();
      // Opened any way, the search was meant; shown in the tree, not yet.
      expect(
        await session.recentSearches,
        action == 'newtab' ? ['note'] : anything,
        reason: action,
      );
    }
    expect(asked, ['tab b.md', 'beside b.md', 'reveal b.md']);
    expect(opened, ['b.md']);

    // A middle click opens in a new tab too.
    await tester.tap(
      find.byKey(const Key('search-hit-a.md')),
      buttons: kTertiaryButton,
    );
    await tester.pump();
    expect(asked.last, 'tab a.md');
  });

  testWidgets('a hit’s menu has the note actions of the tree row’s too '
      '(#1454)', (tester) async {
    source.hits = [_hit('Docs/b.md'), _hit('Docs/scan.pdf')];
    final noteMenu = FakeNoteMenu();
    tester.view.physicalSize = const Size(900, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SearchScreen(
            controller: session,
            onOpenNote: opened.add,
            source: source,
            noteMenu: noteMenu,
          ),
        ),
      ),
    );
    await tester.enterText(find.byKey(const Key('search-query')), 'note');
    await tester.pump(const Duration(milliseconds: 200));
    await tester.pump();

    Future<void> pick(String hit, String action) async {
      await tester.longPress(find.byKey(Key('search-hit-$hit')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(Key('search-hit-action-$action')));
      await tester.pumpAndSettle();
    }

    await pick('Docs/b.md', 'copypath');
    await pick('Docs/b.md', 'copywikilink');
    await pick('Docs/b.md', 'history');
    await pick('Docs/b.md', 'rename');
    await pick('Docs/b.md', 'convert');
    await pick('Docs/b.md', 'delete');
    expect(noteMenu.ran, [
      for (final value in [
        'copypath',
        'copywikilink',
        'history',
        'rename',
        'convert',
        'delete',
      ])
        ('Docs/b.md', value),
    ]);

    // A PDF has a path to copy, and no wikilink: it is not a note.
    await tester.longPress(find.byKey(const Key('search-hit-Docs/scan.pdf')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('search-hit-action-copypath')), findsOne);
    expect(
      find.byKey(const Key('search-hit-action-copywikilink')),
      findsNothing,
    );
    // The search's own entry stays with them.
    expect(find.byKey(const Key('replace-note-action')), findsOne);
    // And nothing that makes a note beside the hit.
    expect(find.byKey(const Key('search-hit-action-note')), findsNothing);
  });

  testWidgets('the arrows in the field mark a hit, Enter opens it (#712)', (
    tester,
  ) async {
    source.hits = [_hit('a.md'), _hit('b.md')];
    await tester.pumpWidget(buildApp(source));
    await tester.enterText(find.byKey(const Key('search-query')), 'note');
    await tester.pump(const Duration(milliseconds: 200));
    await tester.pump();

    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
    await tester.pump();
    expect(opened, isEmpty);
    ListTile tile(String path) =>
        tester.widget<ListTile>(find.byKey(Key('search-hit-$path')));
    expect(tile('a.md').selected, isTrue);
    expect(tile('b.md').selected, isFalse);

    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pump();
    expect(opened, ['a.md']);
  });

  testWidgets('no query: hint, no results', (tester) async {
    await tester.pumpWidget(buildApp(source));
    await tester.pump();
    expect(find.textContaining('Type to search the library'), findsOne);
  });

  testWidgets('a pointer gets words/contains as a field toggle (#712)', (
    tester,
  ) async {
    await tester.pumpWidget(buildApp(source, dense: true));
    await tester.pump();
    expect(find.byKey(const Key('search-mode')), findsNothing);
    final toggle = find.byKey(const Key('search-mode-toggle'));
    expect(toggle, findsOne);
    expect(tester.widget<IconButton>(toggle).isSelected, isFalse);
    await tester.tap(toggle);
    await tester.pump();
    expect(tester.widget<IconButton>(toggle).isSelected, isTrue);
    expect(find.byKey(const Key('search-mode')), findsNothing);
  });

  testWidgets('the words/contains toggle keeps its place when Clear comes '
      '(#782)', (tester) async {
    await tester.pumpWidget(buildApp(source, dense: true));
    await tester.pump();
    final toggle = find.byKey(const Key('search-mode-toggle'));
    final before = tester.getRect(toggle);

    await tester.enterText(find.byKey(const Key('search-query')), 'n');
    await tester.pump();
    final clear = find.byKey(const Key('search-clear'));
    expect(clear, findsOne);
    expect(tester.getRect(toggle), before);
    expect(tester.getRect(clear).right, lessThanOrEqualTo(before.left));

    await tester.tap(clear);
    await tester.pump();
    expect(clear, findsNothing);
    expect(tester.getRect(toggle), before);
    await tester.pump(const Duration(milliseconds: 500));
  });

  testWidgets('query debounces: one search per pause, results appear', (
    tester,
  ) async {
    source.hits = [_hit('Docs/Note One.md', title: 'Note One')];
    await tester.pumpWidget(buildApp(source));
    await tester.pump();

    await tester.enterText(find.byKey(const Key('search-query')), 'no');
    await tester.pump(const Duration(milliseconds: 50));
    await tester.enterText(find.byKey(const Key('search-query')), 'note');
    // Before the debounce window elapses, no query has run.
    expect(source.queries, isEmpty);
    await tester.pump(const Duration(milliseconds: 160));
    await tester.pump();
    // The source receives the built FTS expression (last
    // token prefixed), after the debounce window.
    expect(source.queries, ['"note"*']);
    expect(find.text('Note One'), findsOne);
    expect(find.text('Docs/Note One.md'), findsOne);
  });

  testWidgets('a superseded query does not replace the newer results', (
    tester,
  ) async {
    final slow = _SlowSource();
    await tester.pumpWidget(buildApp(slow));
    await tester.pump();

    // First query starts and stays pending; the second supersedes it, so
    // when both complete only the second one's results may render.
    await tester.enterText(find.byKey(const Key('search-query')), 'first');
    await tester.pump(const Duration(milliseconds: 160));
    await tester.enterText(find.byKey(const Key('search-query')), 'second');
    await tester.pump(const Duration(milliseconds: 160));
    expect(slow.started, 2);
    await tester.pump();
    await tester.pump();
    expect(find.text('Second hit'), findsOne);
    expect(find.text('First hit'), findsNothing);
  });

  testWidgets('clicking a result opens the note path', (tester) async {
    source.hits = [_hit('Folder/Clicky.md')];
    await tester.pumpWidget(buildApp(source));
    await tester.pump();
    await tester.enterText(find.byKey(const Key('search-query')), 'clicky');
    await tester.pump(const Duration(milliseconds: 160));
    await tester.pump();

    await tester.tap(find.byKey(const Key('search-hit-Folder/Clicky.md')));
    expect(opened, ['Folder/Clicky.md']);
  });

  testWidgets('snippet marks render highlighted text', (tester) async {
    source.hits = [
      _hit('a.md', title: 'A', snippet: 'before <mark>match</mark> after'),
    ];
    await tester.pumpWidget(buildApp(source));
    await tester.pump();
    await tester.enterText(find.byKey(const Key('search-query')), 'match');
    await tester.pump(const Duration(milliseconds: 160));
    await tester.pump();

    final rich = tester.widget<RichText>(
      find
          .descendant(
            of: find.byKey(const Key('search-hit-a.md')),
            matching: find.byType(RichText),
          )
          .last,
    );
    final marked = rich.text
        .toPlainText(); // spans concatenate: no mark tags left
    expect(marked, contains('match'));
    expect(marked, isNot(contains('<mark>')));
  });

  testWidgets('contains mode filters via the source and shows the mode', (
    tester,
  ) async {
    source.hits = [
      _hit('deep.md', title: 'Deep', snippet: 'the quick brown fox'),
      _hit('other.md', title: 'Other', snippet: 'nothing here'),
    ];
    await tester.pumpWidget(buildApp(source));
    await tester.pump();
    await tester.enterText(find.byKey(const Key('search-query')), 'quick');
    await tester.pump(const Duration(milliseconds: 160));
    await tester.pump();
    expect(find.text('Deep'), findsOne);
    expect(find.text('Other'), findsOne);

    await tester.tap(find.text('Contains'));
    await tester.pump(const Duration(milliseconds: 160));
    await tester.pump();
    expect(find.text('Deep'), findsOne);
    expect(find.text('Other'), findsNothing);
  });

  testWidgets('empty results show the no-matches state; clearing resets', (
    tester,
  ) async {
    source.hits = [];
    await tester.pumpWidget(buildApp(source));
    await tester.pump();
    await tester.enterText(find.byKey(const Key('search-query')), 'zzz');
    await tester.pump(const Duration(milliseconds: 160));
    await tester.pump();
    expect(find.text('No matches'), findsOne);

    await tester.tap(find.byKey(const Key('search-clear')));
    await tester.pump();
    expect(find.textContaining('Type to search the library'), findsOne);
  });

  testWidgets('paging: 50 hits per page, Show more reveals the rest', (
    tester,
  ) async {
    // A tall surface so every page's items (and the Show more slot) are
    // actually built by the lazy ListView.
    tester.view.physicalSize = const Size(1000, 8000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    source.hits = [for (var i = 0; i < 60; i++) _hit('n$i.md', title: 'n$i')];
    await tester.pumpWidget(buildApp(source));
    await tester.pump();
    await tester.enterText(find.byKey(const Key('search-query')), 'n1');
    await tester.pump(const Duration(milliseconds: 160));
    await tester.pump();

    expect(find.text('n0'), findsOne);
    expect(find.text('n49'), findsOne);
    expect(find.text('n50'), findsNothing);
    await tester.tap(find.byKey(const Key('search-load-more')));
    await tester.pump();
    expect(find.text('n50'), findsOne);
    expect(find.byKey(const Key('search-load-more')), findsNothing);
  });

  testWidgets('one-character queries are not issued; the box hints', (
    tester,
  ) async {
    // A one-character FTS prefix ("e"*) expands to every term starting
    // with that letter — multi-second MATCHes on a real library — so the
    // screen never issues them (T-M3-09 device report).
    await tester.pumpWidget(buildApp(source));
    await tester.pump();
    await tester.enterText(find.byKey(const Key('search-query')), 'e');
    await tester.pump(const Duration(milliseconds: 200));
    await tester.pump();
    expect(source.queries, isEmpty);
    expect(find.text('Type at least 2 characters'), findsOne);

    // Two characters search normally.
    await tester.enterText(find.byKey(const Key('search-query')), 'en');
    await tester.pump(const Duration(milliseconds: 200));
    await tester.pump();
    // The word search found nothing, so the same words ran inside words.
    expect(source.queries, ['"en"*', 'en']);
    expect(find.text('Type at least 2 characters'), findsNothing);
  });

  testWidgets('replace: results offer the action, in Words and in Contains', (
    tester,
  ) async {
    final replace = FakeReplaceSource();
    source.hits = [_hit('Docs/Note One.md', title: 'Note One')];
    await tester.pumpWidget(buildApp(source, replace: replace));
    await tester.pump();

    // Words mode with results: the replace action is present.
    await tester.enterText(find.byKey(const Key('search-query')), 'note');
    await tester.pump(const Duration(milliseconds: 160));
    await tester.pump();
    expect(find.byKey(const Key('search-replace')), findsOne);

    // Contains mode replaces too (#1463): any occurrence, inside words.
    await tester.tap(find.text('Contains'));
    await tester.pump(const Duration(milliseconds: 160));
    await tester.pump();
    expect(find.byKey(const Key('search-replace')), findsOne);

    // No results: nothing to replace into.
    await tester.tap(find.text('Words'));
    await tester.pump(const Duration(milliseconds: 160));
    await tester.pump();
    source.hits = const [];
    await tester.enterText(find.byKey(const Key('search-query')), 'zzz');
    await tester.pump(const Duration(milliseconds: 160));
    await tester.pump();
    expect(find.text('No matches'), findsOne);
    expect(find.byKey(const Key('search-replace')), findsNothing);
  });

  testWidgets('phone width: the mode row keeps both buttons inside', (
    tester,
  ) async {
    // Regression: at standard icon-button density the row overflowed a
    // 390 px surface by a few pixels with the replace and the tags
    // button both showing — a rendering error on a phone. Compact
    // density keeps it inside.
    setSurfaceSize(tester, const Size(390, 844));
    source.hits = [_hit('Note.md', title: 'Note')];
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SearchScreen(
            controller: session,
            onOpenNote: opened.add,
            source: source,
            onOpenTags: () {},
          ),
        ),
      ),
    );
    await tester.pump();

    await tester.enterText(find.byKey(const Key('search-query')), 'no');
    await tester.pump(const Duration(milliseconds: 160));
    await tester.pump();
    expect(find.byKey(const Key('search-replace')), findsOneWidget);
    expect(find.byKey(const Key('open-tags')), findsOneWidget);
  });

  testWidgets('replace: Contains and the regular-expression toggle read the '
      'term their way (#1463)', (tester) async {
    final replace = FakeReplaceSource()
      ..preview = const [
        ReplaceMatchNote(path: 'Docs/Note One.md', occurrences: 3, samples: []),
      ];
    source.hits = [_hit('Docs/Note One.md', title: 'Note One')];
    await tester.pumpWidget(buildApp(source, replace: replace));
    await tester.pump();
    await tester.enterText(find.byKey(const Key('search-query')), 'note(');
    await tester.pump(const Duration(milliseconds: 160));
    await tester.pump();
    await tester.tap(find.byKey(const Key('search-replace')));
    await tester.pumpAndSettle();
    expect(replace.previews.last.mode, ReplaceMode.words);
    expect(find.textContaining(AppStrings.replaceWholeWordsHint), findsOne);

    // `note(` is a word search, and no regular expression: the panel says so.
    await tester.tap(find.byKey(const Key('replace-regex')));
    await tester.pumpAndSettle();
    expect(replace.previews.last.mode, ReplaceMode.regex);
    expect(find.textContaining(AppStrings.replaceRegexHint), findsNothing);
    expect(find.textContaining('Not a valid expression'), findsOne);

    await tester.tap(find.byKey(const Key('replace-regex')));
    await tester.pumpAndSettle();
    expect(replace.previews.last.mode, ReplaceMode.words);
    expect(find.textContaining('Not a valid expression'), findsNothing);
  });

  testWidgets('replace: a regular expression that can match no text says so '
      '(#1463)', (tester) async {
    final replace = FakeReplaceSource();
    source.hits = [_hit('Docs/Note One.md', title: 'Note One')];
    await tester.pumpWidget(buildApp(source, replace: replace));
    await tester.pump();
    await tester.enterText(find.byKey(const Key('search-query')), 'x*');
    await tester.pump(const Duration(milliseconds: 160));
    await tester.pump();
    await tester.tap(find.byKey(const Key('search-replace')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('replace-regex')));
    await tester.pumpAndSettle();
    expect(find.text(AppStrings.replaceRegexEmpty), findsOne);
    expect(
      tester
          .widget<FilledButton>(find.byKey(const Key('replace-confirm')))
          .onPressed,
      isNull,
    );
  });

  testWidgets('replace: the preview is read with a progress bar, one read at a '
      'time, and says when it is capped (#1463)', (tester) async {
    final replace = FakeReplaceSource()
      ..previewGate = Completer<void>()
      ..previewCapped = true
      ..preview = const [
        ReplaceMatchNote(path: 'Docs/Note One.md', occurrences: 3, samples: []),
      ];
    source.hits = [_hit('Docs/Note One.md', title: 'Note One')];
    await tester.pumpWidget(buildApp(source, replace: replace));
    await tester.pump();
    await tester.enterText(find.byKey(const Key('search-query')), 'note');
    await tester.pump(const Duration(milliseconds: 160));
    await tester.pump();
    await tester.tap(find.byKey(const Key('search-replace')));
    await tester.pump();
    await tester.pump();

    // Being read: the bar, how far it has come, and Replace waits.
    expect(find.byKey(const Key('search-scan')), findsOneWidget);
    expect(find.byKey(const Key('search-stop')), findsOneWidget);
    expect(
      tester
          .widget<FilledButton>(find.byKey(const Key('replace-confirm')))
          .onPressed,
      isNull,
    );

    // Another toggle starts another read and ends the one running.
    await tester.tap(find.byKey(const Key('replace-case')));
    await tester.pump();
    await tester.pump();
    expect(replace.previews, hasLength(2));

    // Done at the limit: the panel says it stopped there, the count is a
    // lower bound.
    replace.previewGate!.complete();
    await tester.pumpAndSettle();
    // The first read, cancelled, ended without its last event.
    expect(replace.previewsCancelled, 1);
    expect(find.byKey(const Key('search-scan')), findsNothing);
    expect(
      find.textContaining(AppStrings.replaceScopeCapped(1)),
      findsOneWidget,
    );
    expect(find.textContaining('(3+)'), findsOneWidget);
  });

  testWidgets('replace: Stop ends the read and keeps what it found', (
    tester,
  ) async {
    final replace = FakeReplaceSource()..previewGate = Completer<void>();
    source.hits = [_hit('Docs/Note One.md', title: 'Note One')];
    await tester.pumpWidget(buildApp(source, replace: replace));
    await tester.pump();
    await tester.enterText(find.byKey(const Key('search-query')), 'note');
    await tester.pump(const Duration(milliseconds: 160));
    await tester.pump();
    await tester.tap(find.byKey(const Key('search-replace')));
    await tester.pump();
    await tester.pump();
    await tester.tap(find.byKey(const Key('search-stop')));
    await tester.pump();
    // The bar is gone at once; the read it stopped never reaches its end.
    expect(find.byKey(const Key('search-scan')), findsNothing);
    replace.previewGate!.complete();
    await tester.pumpAndSettle();
    expect(replace.previewsCancelled, 1);
    expect(find.byKey(const Key('search-scan')), findsNothing);
  });

  testWidgets('replace: whole-library flow previews inline and reports', (
    tester,
  ) async {
    final replace = FakeReplaceSource()
      ..preview = const [
        ReplaceMatchNote(
          path: 'Docs/Note One.md',
          occurrences: 3,
          samples: [
            ReplaceSample(before: 'see ', match: 'note', after: ' here.'),
          ],
        ),
        ReplaceMatchNote(path: 'Docs/Note Two.md', occurrences: 2, samples: []),
      ];
    source.hits = [_hit('Docs/Note One.md', title: 'Note One')];
    await tester.pumpWidget(buildApp(source, replace: replace));
    await tester.pump();
    await tester.enterText(find.byKey(const Key('search-query')), 'note');
    await tester.pump(const Duration(milliseconds: 160));
    await tester.pump();

    await tester.tap(find.byKey(const Key('search-replace')));
    await tester.pumpAndSettle();
    // The inline panel appears under the query box (no dialog) and the
    // preview lists the matching notes with counts.
    expect(find.byKey(const Key('replace-panel')), findsOne);
    expect(find.textContaining('in 2 notes'), findsOne);
    expect(find.textContaining('3 occurrences'), findsOne);
    expect(find.byKey(const Key('replace-note-Docs/Note One.md')), findsOne);
    expect(find.textContaining('No exact whole-word match'), findsNothing);

    // Typing the replacement renders the live → preview under the sample.
    await tester.enterText(find.byKey(const Key('replace-with')), 'label');
    await tester.pump();
    expect(
      find.textContaining('see label here.', findRichText: true),
      findsOne,
    );

    // The case toggle re-scans with the flag.
    await tester.tap(find.byKey(const Key('replace-case')));
    await tester.pumpAndSettle();
    expect(replace.previews, hasLength(2));
    expect(replace.previews.last.caseSensitive, isTrue);
    expect(replace.previews.last.term, 'note');
    expect(replace.previews.last.onlyPath, isNull);

    await tester.tap(find.byKey(const Key('replace-confirm')));
    await tester.pumpAndSettle();
    expect(replace.replaceRequests, hasLength(1));
    final request = replace.replaceRequests.single;
    expect(request.term, 'note');
    expect(request.replacement, 'label');
    expect(request.caseSensitive, isTrue);
    expect(request.only, isNull);
    // The panel closes and the outcome snackbar reports the run.
    expect(find.byKey(const Key('replace-panel')), findsNothing);
    expect(find.textContaining('Replaced 5 occurrence(s) of "note"'), findsOne);

    // The deferred results refresh fires once and does not leak.
    await tester.pump(const Duration(milliseconds: 900));
    await tester.pump(const Duration(milliseconds: 200));
    expect(source.queries.length, greaterThanOrEqualTo(2));
  });

  testWidgets('replace: zero-match term disables the confirm and explains', (
    tester,
  ) async {
    final replace = FakeReplaceSource(); // preview stays empty
    source.hits = [_hit('Docs/Note One.md', title: 'Note One')];
    await tester.pumpWidget(buildApp(source, replace: replace));
    await tester.pump();
    await tester.enterText(find.byKey(const Key('search-query')), 'envi');
    await tester.pump(const Duration(milliseconds: 160));
    await tester.pump();

    await tester.tap(find.byKey(const Key('search-replace')));
    await tester.pumpAndSettle();
    expect(
      find.textContaining('No exact whole-word match of "envi"'),
      findsOne,
    );
    final confirm = tester.widget<FilledButton>(
      find.byKey(const Key('replace-confirm')),
    );
    expect(confirm.onPressed, isNull);
  });

  testWidgets('replace: long-press a result scopes the run to that note', (
    tester,
  ) async {
    final replace = FakeReplaceSource()
      ..preview = [
        const ReplaceMatchNote(
          path: 'Docs/Note One.md',
          occurrences: 2,
          samples: [],
        ),
      ];
    source.hits = [_hit('Docs/Note One.md', title: 'Note One')];
    await tester.pumpWidget(buildApp(source, replace: replace));
    await tester.pump();
    await tester.enterText(find.byKey(const Key('search-query')), 'note');
    await tester.pump(const Duration(milliseconds: 160));
    await tester.pump();

    await tester.longPress(
      find.byKey(const Key('search-hit-Docs/Note One.md')),
    );
    await tester.pumpAndSettle();
    expect(find.text('Replace in this note…'), findsOne);
    await tester.tap(find.byKey(const Key('replace-note-action')));
    await tester.pumpAndSettle();

    // The inline panel scopes the preview scan to the long-pressed note.
    expect(find.byKey(const Key('replace-panel')), findsOne);
    expect(find.textContaining('in Docs/Note One.md'), findsOne);
    expect(replace.previews, hasLength(1));
    expect(replace.previews.single.onlyPath, 'Docs/Note One.md');

    await tester.enterText(find.byKey(const Key('replace-with')), 'label');
    await tester.tap(find.byKey(const Key('replace-confirm')));
    await tester.pumpAndSettle();

    expect(replace.replaceRequests, hasLength(1));
    final request = replace.replaceRequests.single;
    expect(request.term, 'note');
    expect(request.only, {'Docs/Note One.md'});
    expect(request.caseSensitive, isFalse);
    expect(find.byKey(const Key('replace-panel')), findsNothing);
    await tester.pump(const Duration(milliseconds: 900));
    await tester.pump();
  });

  testWidgets('replace: closing the panel restores the results', (
    tester,
  ) async {
    final replace = FakeReplaceSource();
    source.hits = [_hit('Docs/Note One.md', title: 'Note One')];
    await tester.pumpWidget(buildApp(source, replace: replace));
    await tester.pump();
    await tester.enterText(find.byKey(const Key('search-query')), 'note');
    await tester.pump(const Duration(milliseconds: 160));
    await tester.pump();
    await tester.tap(find.byKey(const Key('search-replace')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('replace-panel')), findsOne);

    await tester.tap(find.byKey(const Key('replace-close')));
    await tester.pump();
    expect(find.byKey(const Key('replace-panel')), findsNothing);
    expect(find.byKey(const Key('search-results')), findsOne);
  });

  testWidgets('contains mode also needs two characters', (tester) async {
    await tester.pumpWidget(buildApp(source));
    await tester.pump();
    await tester.tap(find.text('Contains'));
    await tester.pump();
    await tester.enterText(find.byKey(const Key('search-query')), 'x');
    await tester.pump(const Duration(milliseconds: 200));
    await tester.pump();
    expect(source.queries, isEmpty);
    expect(find.text('Type at least 2 characters'), findsOne);

    await tester.enterText(find.byKey(const Key('search-query')), 'xy');
    await tester.pump(const Duration(milliseconds: 200));
    await tester.pump();
    expect(source.queries, ['xy']);
  });

  testWidgets('a pending query superseded by a too-short term never lands', (
    tester,
  ) async {
    final hang = _HangingSource();
    await tester.pumpWidget(buildApp(hang));
    await tester.pump();

    // The first query starts and stays pending...
    await tester.enterText(find.byKey(const Key('search-query')), 'first');
    await tester.pump(const Duration(milliseconds: 160));
    expect(hang.started, 1);
    // ...then the user deletes down to a single character: the in-flight
    // query is superseded so its late results cannot replace the hint.
    await tester.enterText(find.byKey(const Key('search-query')), 'f');
    await tester.pump();
    expect(find.text('Type at least 2 characters'), findsOne);
    hang.complete();
    await tester.pump();
    await tester.pump();
    expect(find.text('First hit'), findsNothing);
    expect(find.text('Type at least 2 characters'), findsOne);
  });

  // #712: the shell steps the sidebar's hits with F4/Shift+F4 and focuses
  // the field with Ctrl+Shift+F; the screen owns both, so the asks come
  // through SearchCommands. The current hit stays marked.
  testWidgets('F4/Shift+F4 step the hits, the current one marked (#712)', (
    tester,
  ) async {
    final commands = SearchCommands();
    addTearDown(commands.dispose);
    source.hits = [_hit('a.md'), _hit('b.md'), _hit('c.md')];
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SearchScreen(
            controller: session,
            onOpenNote: opened.add,
            source: source,
            commands: commands,
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.enterText(find.byKey(const Key('search-query')), 'xy');
    await settle(tester);

    bool marked(String path) =>
        tester.widget<ListTile>(find.byKey(Key('search-hit-$path'))).selected;

    // The first step opens the first hit; the next the one after it.
    commands.stepBy(1);
    await settle(tester);
    expect(opened, ['a.md']);
    expect(marked('a.md'), isTrue);

    commands.stepBy(1);
    await settle(tester);
    expect(opened, ['a.md', 'b.md']);
    expect(marked('b.md'), isTrue);
    expect(marked('a.md'), isFalse);

    commands.stepBy(-1);
    await settle(tester);
    expect(opened.last, 'a.md');
    expect(marked('a.md'), isTrue);

    // And it wraps: back from the first is the last.
    commands.stepBy(-1);
    await settle(tester);
    expect(opened.last, 'c.md');
    expect(marked('c.md'), isTrue);

    // A tap makes the same mark, so the steps continue from there.
    await tester.tap(find.byKey(const Key('search-hit-b.md')));
    await settle(tester);
    expect(opened.last, 'b.md');
    expect(marked('b.md'), isTrue);
  });

  testWidgets('the shell can give the query field the focus (#712)', (
    tester,
  ) async {
    final commands = SearchCommands();
    addTearDown(commands.dispose);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SearchScreen(
            controller: session,
            onOpenNote: opened.add,
            source: source,
            commands: commands,
          ),
        ),
      ),
    );
    await tester.pump();

    commands.focus();
    await tester.pump();
    final field = tester.widget<TextField>(
      find.byKey(const Key('search-query')),
    );
    expect(field.focusNode?.hasFocus, isTrue);
  });

  // #768: a step is an event. Ctrl+Shift+F after an F4 notified the
  // screen again, and the step it still held opened the next hit.
  testWidgets('a focus ask after a step opens no other hit (#768)', (
    tester,
  ) async {
    final commands = SearchCommands();
    addTearDown(commands.dispose);
    source.hits = [_hit('a.md'), _hit('b.md'), _hit('c.md')];
    await tester.pumpWidget(searchWith(commands));
    await tester.pump();
    await tester.enterText(find.byKey(const Key('search-query')), 'xy');
    await settle(tester);

    commands.stepBy(1);
    await settle(tester);
    expect(opened, ['a.md']);

    commands.focus();
    await settle(tester);
    expect(opened, ['a.md']);
    final field = tester.widget<TextField>(
      find.byKey(const Key('search-query')),
    );
    expect(field.focusNode?.hasFocus, isTrue);
  });

  // #768: a focus ask is answered once; a screen mounted later (the
  // sidebar rebuilt across the breakpoint) does not take the focus for it.
  testWidgets('a remount does not take the focus for an old ask (#768)', (
    tester,
  ) async {
    final commands = SearchCommands();
    addTearDown(commands.dispose);
    await tester.pumpWidget(searchWith(commands));
    await tester.pump();
    commands.focus();
    await tester.pump();

    await tester.pumpWidget(const MaterialApp(home: Scaffold()));
    await tester.pumpWidget(searchWith(commands));
    await tester.pump();
    await tester.pump();
    final field = tester.widget<TextField>(
      find.byKey(const Key('search-query')),
    );
    expect(field.focusNode?.hasFocus, isFalse);
  });

  // #768: a step to a hit whose row is not built (the last one, the
  // wrap back to the first, a row scrolled away) brings it into view.
  testWidgets('a step brings a row outside the built range into view (#768)', (
    tester,
  ) async {
    final commands = SearchCommands();
    addTearDown(commands.dispose);
    source.hits = [
      for (var i = 0; i < 120; i++) _hit('n$i.md', snippet: 'xy $i'),
    ];
    await tester.pumpWidget(searchWith(commands));
    await tester.pump();
    await tester.enterText(find.byKey(const Key('search-query')), 'xy');
    await settle(tester);

    Finder row(String path) => find.byKey(Key('search-hit-$path'));

    // Shift+F4 with no current hit: the last, past the page's cut.
    commands.stepBy(-1);
    await tester.pumpAndSettle();
    expect(opened.last, 'n119.md');
    expect(row('n119.md').hitTestable(), findsOne);

    // F4 from the last wraps to the first, far above.
    commands.stepBy(1);
    await tester.pumpAndSettle();
    expect(opened.last, 'n0.md');
    expect(row('n0.md').hitTestable(), findsOne);

    // F4 after scrolling the current row away: the next comes back.
    await tester.drag(
      find.byKey(const Key('search-results')),
      const Offset(0, -6000),
    );
    await tester.pumpAndSettle();
    expect(row('n1.md'), findsNothing);
    commands.stepBy(1);
    await tester.pumpAndSettle();
    expect(opened.last, 'n1.md');
    expect(row('n1.md').hitTestable(), findsOne);
  });

  // #1044
  testWidgets('a new result set starts at the top of the list', (tester) async {
    source.hits = [
      for (var i = 0; i < 40; i++) _hit('n$i.md', snippet: 'xy $i'),
    ];
    await tester.pumpWidget(buildApp(source));
    await tester.pump();
    await tester.enterText(find.byKey(const Key('search-query')), 'xy');
    await settle(tester);

    double offset() => tester
        .state<ScrollableState>(
          find.descendant(
            of: find.byKey(const Key('search-results')),
            matching: find.byType(Scrollable),
          ),
        )
        .position
        .pixels;

    await tester.drag(
      find.byKey(const Key('search-results')),
      const Offset(0, -1500),
    );
    await tester.pumpAndSettle();
    expect(offset(), greaterThan(500));

    source.hits = [
      for (var i = 0; i < 40; i++) _hit('m$i.md', snippet: 'xyz $i'),
    ];
    await tester.enterText(find.byKey(const Key('search-query')), 'xyz');
    await settle(tester);
    expect(offset(), 0);
    expect(find.byKey(const Key('search-hit-m0.md')), findsOne);
  });

  // #1044
  testWidgets('Enter in the field opens the first hit when none is marked', (
    tester,
  ) async {
    source.hits = [_hit('a.md'), _hit('b.md')];
    await tester.pumpWidget(buildApp(source));
    await tester.enterText(find.byKey(const Key('search-query')), 'note');
    await settle(tester);
    expect(opened, isEmpty);

    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pump();
    expect(opened, ['a.md']);

    // The search action of a touch keyboard does the same.
    opened.clear();
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pump();
    expect(opened, ['a.md']);
  });

  // #1038: a contains scan shows its progress and its first hits as they
  // come, says "no matches" only once it is over, and can be stopped.
  testWidgets('a contains scan streams progress and hits; Stop ends it', (
    tester,
  ) async {
    final events = source.containsEvents = StreamController<ContainsProgress>();
    addTearDown(events.close);
    await tester.pumpWidget(buildApp(source));
    await tester.tap(find.text('Contains'));
    await tester.pump();
    await tester.enterText(find.byKey(const Key('search-query')), 'quokka');
    await tester.pump(const Duration(milliseconds: 200));

    // Started, nothing read yet: a bar, no verdict.
    events.add(const ContainsProgress(hits: [], scanned: 0, total: 1000));
    await tester.pump();
    await tester.pump();
    expect(find.byKey(const Key('search-scan')), findsOne);
    expect(find.text('Searching… 0 of 1000 notes'), findsOne);
    expect(find.text('No matches'), findsNothing);

    // A step read, one hit found: it is on screen with the scan going on.
    events.add(
      ContainsProgress(
        hits: [_hit('q.md', snippet: 'a <mark>quokka</mark>')],
        scanned: 800,
        total: 1000,
      ),
    );
    await tester.pump();
    await tester.pump();
    expect(find.byKey(const Key('search-hit-q.md')), findsOne);
    expect(find.text('Searching… 800 of 1000 notes'), findsOne);

    // Stop keeps what was found and ends the scan.
    await tester.tap(find.byKey(const Key('search-stop')));
    await tester.pump();
    expect(find.byKey(const Key('search-scan')), findsNothing);
    expect(find.byKey(const Key('search-hit-q.md')), findsOne);
    expect(source.isCurrent(1), isFalse, reason: 'the scan was told to end');
  });

  testWidgets('a scan that finds nothing says so only when it is done', (
    tester,
  ) async {
    final events = source.containsEvents = StreamController<ContainsProgress>();
    addTearDown(events.close);
    await tester.pumpWidget(buildApp(source));
    await tester.tap(find.text('Contains'));
    await tester.pump();
    await tester.enterText(find.byKey(const Key('search-query')), 'quokka');
    await tester.pump(const Duration(milliseconds: 200));
    events.add(const ContainsProgress(hits: [], scanned: 500, total: 1000));
    await tester.pump();
    await tester.pump();
    expect(find.text('No matches'), findsNothing);

    events.add(
      const ContainsProgress(hits: [], scanned: 1000, total: 1000, done: true),
    );
    await tester.pump();
    await tester.pump();
    expect(find.text('No matches'), findsOne);
    expect(find.byKey(const Key('search-scan')), findsNothing);
  });

  // #1045: a hit opens at the words it matched.
  testWidgets('a hit opens with the words the query searched for', (
    tester,
  ) async {
    source.hits = [_hit('a.md', snippet: 're-read x1')];
    final at = <String>[];
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SearchScreen(
            controller: session,
            onOpenNote: opened.add,
            onOpenHit: (path, terms, [_]) => at.add('$path|${terms.join(',')}'),
            source: source,
          ),
        ),
      ),
    );
    await tester.enterText(find.byKey(const Key('search-query')), 're-read x1');
    await settle(tester);
    await tester.tap(find.byKey(const Key('search-hit-a.md')));
    await tester.pump();
    expect(at, ['a.md|re,read,x1']);
    expect(opened, isEmpty);

    // Contains mode: the string as typed.
    await tester.tap(find.text('Contains'));
    await settle(tester);
    await tester.tap(find.byKey(const Key('search-hit-a.md')));
    await tester.pump();
    expect(at.last, 'a.md|re-read x1');
  });

  // #1508: the forms are waited for a moment, not for ever.
  testWidgets('a slow passage read does not hold the open, and the last tap '
      'wins', (tester) async {
    source.hits = [_hit('a.md'), _hit('b.md')];
    for (final path in ['a.md', 'b.md']) {
      source.passageSets[path] = const PassageSet(
        passages: ['<mark>case</mark>'],
        count: 1,
        atLeast: false,
        forms: ['case'],
      );
    }
    final gate = source.passageGates['a.md'] = Completer<void>();
    final at = <String>[];
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SearchScreen(
            controller: session,
            onOpenNote: opened.add,
            onOpenHit: (path, terms, [_]) => at.add('$path|${terms.join(',')}'),
            source: source,
          ),
        ),
      ),
    );
    await tester.enterText(find.byKey(const Key('search-query')), 'casa');
    await settle(tester);

    // A: its read does not come. The tap is not dead: after the wait the note
    // opens at the words as typed.
    await tester.tap(find.byKey(const Key('search-hit-a.md')));
    await tester.pump(const Duration(milliseconds: 100));
    expect(at, isEmpty);
    await tester.pump(SearchPassageReads.openWait);
    expect(at, ['a.md|casa']);

    // A then B: A is still waiting when B is tapped; only B opens.
    at.clear();
    await tester.tap(find.byKey(const Key('search-hit-a.md')));
    await tester.pump(const Duration(milliseconds: 50));
    await tester.tap(find.byKey(const Key('search-hit-b.md')));
    await tester.pump();
    await tester.pump(SearchPassageReads.openWait);
    expect(at, ['b.md|casa,case']);
    gate.complete();
    await tester.pump();
  });

  // #1509: one CJK character is a word; the floor stays for the others.
  testWidgets('one CJK character is searched, one Latin letter is not', (
    tester,
  ) async {
    source.hits = [_hit('a.md')];
    await tester.pumpWidget(buildApp(source));
    await tester.enterText(find.byKey(const Key('search-query')), '天');
    await settle(tester);
    expect(find.byKey(const Key('search-hit-a.md')), findsOne);
    expect(find.text('Type at least 2 characters'), findsNothing);

    await tester.enterText(find.byKey(const Key('search-query')), 'a');
    await settle(tester);
    expect(find.byKey(const Key('search-hit-a.md')), findsNothing);
    expect(find.text('Type at least 2 characters'), findsOne);
  });

  // #1508: a note found by another form of the word opens at that form.
  testWidgets('a hit opens at the forms of the words its note holds', (
    tester,
  ) async {
    source.hits = [_hit('a.md'), _hit('b.md')];
    source.passageSets['a.md'] = const PassageSet(
      passages: ['le <mark>case</mark>'],
      count: 1,
      atLeast: false,
      forms: ['case', 'Casa'],
    );
    final at = <String>[];
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SearchScreen(
            controller: session,
            onOpenNote: opened.add,
            onOpenHit: (path, terms, [_]) => at.add('$path|${terms.join(',')}'),
            source: source,
          ),
        ),
      ),
    );
    await tester.enterText(find.byKey(const Key('search-query')), 'casa');
    await settle(tester);
    await tester.tap(find.byKey(const Key('search-hit-a.md')));
    await tester.pump();
    await tester.pump();
    // The word as typed first, the forms the note holds after it, once each.
    expect(at, ['a.md|casa,case']);
    // A note with no form is opened at the words alone.
    await tester.tap(find.byKey(const Key('search-hit-b.md')));
    await tester.pump();
    await tester.pump();
    expect(at.last, 'b.md|casa');
  });

  // #1038: the list on screen while a new query is out is the old one's:
  // it says so, and Enter and the arrows do not act on its rows.
  testWidgets('a pending query marks the old list stale; Enter waits', (
    tester,
  ) async {
    source.hits = [_hit('old.md')];
    await tester.pumpWidget(buildApp(source));
    await tester.enterText(find.byKey(const Key('search-query')), 'xy');
    await settle(tester);
    expect(find.byKey(const Key('search-busy')), findsNothing);

    source.hits = [_hit('new.md')];
    final gate = source.searchGate = Completer<void>();
    await tester.enterText(find.byKey(const Key('search-query')), 'xyz');
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.byKey(const Key('search-busy')), findsOne);

    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pump();
    expect(opened, isEmpty, reason: 'the old rows are not acted on');

    gate.complete();
    await tester.pump();
    await tester.pump();
    expect(find.byKey(const Key('search-busy')), findsNothing);
    expect(opened, ['new.md'], reason: 'Enter opened the fresh first hit');
  });

  // #1044
  testWidgets('a word hit keeps its height while its passage loads', (
    tester,
  ) async {
    source.hits = [_hit('a.md')];
    source.passageSets['a.md'] = const PassageSet(
      passages: ['one <mark>xy</mark> two'],
      count: 1,
      atLeast: false,
    );
    final gate = source.passageGates['a.md'] = Completer<void>();
    await tester.pumpWidget(buildApp(source));
    await tester.enterText(find.byKey(const Key('search-query')), 'xy');
    await settle(tester);

    final row = find.byKey(const Key('search-hit-a.md'));
    final before = tester.getSize(row).height;
    expect(find.byKey(const Key('search-excerpt-skeleton')), findsOne);

    gate.complete();
    await tester.pump();
    await tester.pump();
    expect(find.byKey(const Key('search-excerpt-skeleton')), findsNothing);
    expect(find.textContaining('one xy two', findRichText: true), findsOne);
    expect(tester.getSize(row).height, before);
  });
  // The Search column of a wide window heads itself: the replace and the
  // bookmark are in its header, with a ✕, and the query bar leaves them out.
  group('as the column', () {
    var closed = 0;

    Widget column() => MaterialApp(
      home: Scaffold(
        body: SearchScreen(
          controller: session,
          onOpenNote: opened.add,
          source: source,
          replaceSource: FakeReplaceSource(),
          column: (headerHeight: 38, onClose: () => closed++),
        ),
      ),
    );

    setUp(() => closed = 0);

    testWidgets('the replace is in the header, disabled until there is '
        'something to replace', (tester) async {
      source.hits = [_hit('a.md')];
      await tester.pumpWidget(column());
      final header = find.byKey(const Key('search-header'));
      final replace = find.byKey(const Key('search-replace'));
      expect(find.descendant(of: header, matching: replace), findsOne);
      expect(tester.widget<IconButton>(replace).onPressed, isNull);

      await tester.enterText(find.byKey(const Key('search-query')), 'alpha');
      await tester.pump(const Duration(milliseconds: 400));
      expect(tester.widget<IconButton>(replace).onPressed, isNotNull);
      // One button, in its place whether it works or not.
      expect(replace, findsOne);
    });

    testWidgets('the bookmark is in the header too, and the ✕ closes', (
      tester,
    ) async {
      await tester.pumpWidget(column());
      final header = find.byKey(const Key('search-header'));
      expect(
        find.descendant(
          of: header,
          matching: find.byKey(const Key('search-save')),
        ),
        findsOne,
      );
      await tester.tap(find.byKey(const Key('search-close')));
      expect(closed, 1);
    });

    testWidgets('Esc clears the text, and with none left closes the column', (
      tester,
    ) async {
      await tester.pumpWidget(column());
      final field = find.byKey(const Key('search-query'));
      await tester.enterText(field, 'alpha');
      await tester.pump();

      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pump();
      expect(tester.widget<TextField>(field).controller?.text, isEmpty);
      expect(closed, 0);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      expect(closed, 1);
    });

    testWidgets('a screen that is no column has no header, and Esc is left '
        'alone', (tester) async {
      await tester.pumpWidget(buildApp(source));
      expect(find.byKey(const Key('search-header')), findsNothing);
      await tester.enterText(find.byKey(const Key('search-query')), 'alpha');
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pump();
      expect(
        tester
            .widget<TextField>(find.byKey(const Key('search-query')))
            .controller
            ?.text,
        'alpha',
      );
      expect(find.byKey(const Key('search-save')), findsOne);
    });
  });

  group('as the phone page', () {
    late SearchPhoneToolbar toolbar;
    late SearchPhoneHost host;
    late ChangeNotifier changes;
    late List<TodoEntry> entries;
    final asked = <String>[];
    final choices = <PaletteChoice>[];
    final openedTasks = <TaskEventHit>[];
    var rankings = 0;
    var tags = 0;

    setUp(() {
      toolbar = SearchPhoneToolbar();
      changes = ChangeNotifier();
      entries = [
        TodoEntry(lineIndex: 0, task: parseTodoLine('Pay the budget invoice')),
        TodoEntry(
          lineIndex: 1,
          task: parseTodoLine('Budget review with Ann +work'),
        ),
        TodoEntry(lineIndex: 2, task: parseTodoLine('Buy milk')),
      ];
      asked.clear();
      choices.clear();
      openedTasks.clear();
      rankings = 0;
      tags = 0;
      host = SearchPhoneHost(
        toolbar: toolbar,
        ranking: (_) {
          rankings++;
          return PaletteRanking(
            commands: [
              PaletteCommand.of(AppCommand.newNote),
              PaletteCommand.of(AppCommand.quickNote),
            ],
            settings: () => [
              const PaletteSetting(
                title: 'New note folder',
                area: 'Library',
                target: (area: SettingsAreaId.editor, row: null),
              ),
            ],
          );
        },
        run: (_, choice) => choices.add(choice),
      );
    });

    tearDown(() => toolbar.dispose());

    Widget phone({
      bool shown = true,
      double scale = 1,
      double keyboard = 0,
      double barHeight = kToolbarHeight,
      List<TaskEventHit> group = const [],
    }) => MaterialApp(
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(
          textScaler: TextScaler.linear(scale),
          viewInsets: EdgeInsets.only(bottom: keyboard),
        ),
        child: child!,
      ),
      home: TickerMode(
        enabled: shown,
        child: Scaffold(
          appBar: AppBar(
            toolbarHeight: barHeight,
            actions: [SearchPhoneActions(toolbar: toolbar, onPalette: () {})],
          ),
          body: SearchScreen(
            controller: session,
            onOpenNote: opened.add,
            onOpenTags: () => tags++,
            source: source,
            replaceSource: FakeReplaceSource(),
            taskEvents: TaskEvents(
              hits: (_) => group,
              allOpenTasks: (text) {
                asked.add(text);
                return openTasksWith(text, tasks: entries, limit: null);
              },
              changes: changes,
            ),
            onOpenTaskEvent: openedTasks.add,
            phone: host,
          ),
        ),
      ),
    );

    Future<void> type(WidgetTester tester, String text) async {
      await tester.enterText(find.byKey(const Key('search-query')), text);
      await tester.pump(const Duration(milliseconds: 200));
      await tester.pump();
    }

    Finder chip(String name) => find.byKey(Key('search-phone-chip-$name'));
    Finder counted(String name, String count) =>
        find.descendant(of: chip(name), matching: find.text(count));
    Future<void> choose(WidgetTester tester, String name) async {
      await tester.ensureVisible(chip(name));
      await tester.tap(chip(name));
      await tester.pump();
    }

    void narrow(WidgetTester tester, Size size) {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
    }

    testWidgets('the chips, with the notes and the tasks counted once '
        'they are known, the notes chosen', (tester) async {
      source.hits = [_hit('a.md'), _hit('b.md')];
      await tester.pumpWidget(phone());
      await tester.pump();
      for (final name in ['notes', 'tasks', 'commands', 'filters']) {
        expect(chip(name), findsOne, reason: name);
      }
      expect(tester.widget<ChoiceChip>(chip('notes')).selected, isTrue);
      expect(counted('notes', '2'), findsNothing);

      await type(tester, 'budget');
      expect(counted('notes', '2'), findsOne);
      expect(counted('tasks', '2'), findsOne);
      expect(find.byKey(const Key('search-hit-a.md')), findsOne);
    });

    testWidgets('a chip keeps its place while the counts arrive', (
      tester,
    ) async {
      source.hits = [_hit('a.md'), _hit('b.md')];
      await tester.pumpWidget(phone());
      await tester.pump();
      Map<String, Rect> places() => {
        for (final name in ['notes', 'tasks', 'commands', 'filters'])
          name: tester.getRect(chip(name)),
      };
      final empty = places();

      source.searchGate = Completer<void>();
      await tester.enterText(find.byKey(const Key('search-query')), 'budget');
      await tester.pump(const Duration(milliseconds: 200));
      // The tasks are known, the notes are not.
      expect(counted('tasks', '2'), findsOne);
      expect(counted('notes', '2'), findsNothing);
      expect(places(), empty);

      source.searchGate!.complete();
      await tester.pump();
      await tester.pump();
      expect(counted('notes', '2'), findsOne);
      expect(places(), empty);
    });

    testWidgets('Tasks lists the open tasks holding the words, and a tap '
        'opens one', (tester) async {
      await tester.pumpWidget(phone());
      await tester.pump();
      await type(tester, 'budget');
      await choose(tester, 'tasks');

      expect(find.text('Pay the budget invoice'), findsOne);
      expect(find.text('Budget review with Ann +work'), findsOne);
      expect(find.text('Buy milk'), findsNothing);
      // The notes are put away, not gone.
      expect(find.byType(SearchResultsList), findsNothing);

      await tester.tap(find.byKey(const Key('search-task-event-task-1')));
      expect(openedTasks.single.lineIndex, 1);

      // The tasks follow the words typed and the file as it changes.
      await type(tester, 'milk');
      expect(find.text('Buy milk'), findsOne);
      expect(find.text('Pay the budget invoice'), findsNothing);
      entries.add(
        TodoEntry(lineIndex: 3, task: parseTodoLine('Oat milk order')),
      );
      changes.notifyListeners();
      await tester.pump();
      expect(find.text('Oat milk order'), findsOne);
      expect(counted('tasks', '2'), findsOne);
    });

    testWidgets('Tasks says so when none holds the words', (tester) async {
      await tester.pumpWidget(phone());
      await tester.pump();
      await type(tester, 'zebra');
      await choose(tester, 'tasks');
      expect(find.text(AppStrings.paletteNoResults), findsOne);
      expect(counted('tasks', '0'), findsOne);
    });

    testWidgets('Commands lists what the palette ranks, and a press runs it '
        'through the palette', (tester) async {
      await tester.pumpWidget(phone());
      await tester.pump();
      await type(tester, 'new');
      await choose(tester, 'commands');

      expect(find.byKey(const Key('search-phone-command-newNote')), findsOne);
      expect(
        find.byKey(const Key('search-phone-command-quickNote')),
        findsNothing,
      );
      expect(find.text('New note folder'), findsOne);
      expect(find.text(AppStrings.tabSettings.toUpperCase()), findsOne);

      await tester.tap(find.byKey(const Key('search-phone-command-newNote')));
      await tester.tap(find.text('New note folder'));
      expect(choices, hasLength(2));
      expect(
        (choices.first as PaletteCommandChoice).command,
        AppCommand.newNote,
      );
      expect(choices.last, isA<PaletteSettingChoice>());
    });

    testWidgets('a chip of Commands with nothing matching says so', (
      tester,
    ) async {
      await tester.pumpWidget(phone());
      await tester.pump();
      await type(tester, 'zebra');
      await choose(tester, 'commands');
      expect(find.text(AppStrings.paletteNoResults), findsOne);
    });

    testWidgets('a press on a chip builds none of the notes again: the list '
        'is the same widget, at the same place', (tester) async {
      source.hits = [for (var i = 0; i < 40; i++) _hit('n$i.md')];
      await tester.pumpWidget(phone());
      await tester.pump();
      await type(tester, 'budget');

      Finder scrollable() => find.descendant(
        of: find.byType(SearchResultsList),
        matching: find.byType(Scrollable),
      );
      await tester.drag(scrollable(), const Offset(0, -600));
      await tester.pump();
      final list = tester.widget(find.byType(SearchResultsList));
      final offset = tester
          .state<ScrollableState>(scrollable())
          .position
          .pixels;
      expect(offset, greaterThan(0));

      for (final name in ['tasks', 'commands', 'notes']) {
        await choose(tester, name);
        expect(
          tester.widget(find.byType(SearchResultsList, skipOffstage: false)),
          same(list),
          reason: name,
        );
      }
      expect(
        tester.state<ScrollableState>(scrollable()).position.pixels,
        offset,
      );
    });

    testWidgets('nothing is ranked for a chip that is not chosen, and the '
        'tasks are read once for a text', (tester) async {
      source.hits = [_hit('a.md')];
      await tester.pumpWidget(phone());
      await tester.pump();
      await type(tester, 'budget');
      await type(tester, 'budget invoice');
      expect(rankings, 0);
      // The count of the chip, once for each text.
      expect(asked, ['budget', 'budget invoice']);

      final searched = source.queries.length;
      await choose(tester, 'tasks');
      expect(asked, hasLength(2), reason: 'the list is the count');
      await choose(tester, 'commands');
      expect(rankings, 1);
      await type(tester, 'budget invoice now');
      expect(rankings, 1, reason: 'asked when its chip appears');
      await choose(tester, 'notes');
      expect(source.queries.length, searched + 1, reason: 'the typed text');
      await choose(tester, 'commands');
      expect(rankings, 2);
    });

    testWidgets('without the Todo feature there is no Tasks chip', (
      tester,
    ) async {
      session.features.value = const Features().withSwitch(
        LibraryFeature.todo,
        on: false,
      );
      await tester.pumpWidget(phone());
      await tester.pump();
      await type(tester, 'budget');
      expect(chip('tasks'), findsNothing);
      expect(chip('commands'), findsOne);

      // A chip chosen when its feature goes off gives way to the notes.
      session.features.value = const Features();
      await tester.pump();
      await choose(tester, 'tasks');
      session.features.value = const Features().withSwitch(
        LibraryFeature.todo,
        on: false,
      );
      await tester.pump();
      expect(find.byType(SearchResultsList), findsOne);
      expect(tester.widget<ChoiceChip>(chip('notes')).selected, isTrue);
    });

    testWidgets('the chip stays while the text changes, and a page shown '
        'again starts on the notes', (tester) async {
      await tester.pumpWidget(phone());
      await tester.pump();
      await type(tester, 'budget');
      await choose(tester, 'tasks');
      await type(tester, 'milk');
      expect(tester.widget<ChoiceChip>(chip('tasks')).selected, isTrue);
      expect(find.text('Buy milk'), findsOne);

      await tester.pumpWidget(phone(shown: false));
      await tester.pumpWidget(phone());
      await tester.pump();
      expect(tester.widget<ChoiceChip>(chip('notes')).selected, isTrue);
      expect(tester.widget<ChoiceChip>(chip('tasks')).selected, isFalse);
    });

    testWidgets('with the box empty the page lists the searches '
        'remembered, whatever the chip', (tester) async {
      await session.editRecentSearches((_) => ['older words']);
      await tester.pumpWidget(phone());
      await tester.pump();
      await choose(tester, 'commands');
      await tester.pump();
      expect(find.byKey(const Key('search-recent-older words')), findsOne);
      expect(find.byKey(const Key('search-phone-commands')), findsNothing);
      await type(tester, 'new');
      expect(find.byKey(const Key('search-phone-commands')), findsOne);
    });

    testWidgets('a lone +project keeps its group above the notes', (
      tester,
    ) async {
      source.hits = [_hit('a.md')];
      final group = taskEventHits('+work', tasks: entries, calendar: const []);
      await tester.pumpWidget(phone(group: group));
      await tester.pump();
      await type(tester, '+work');
      expect(find.byKey(const Key('search-task-event-task-1')), findsOne);
      expect(find.byKey(const Key('search-hit-a.md')), findsOne);
    });

    testWidgets('Filters opens the filter choice, and the accent says there '
        'is one in the box', (tester) async {
      await tester.pumpWidget(phone());
      await tester.pump();
      final scheme = Theme.of(tester.element(chip('filters'))).colorScheme;
      expect(
        tester.widget<Chip>(chip('filters')).side?.color,
        isNot(scheme.primary),
      );

      await type(tester, '#work budget');
      expect(tester.widget<Chip>(chip('filters')).side?.color, scheme.primary);

      await tester.tap(chip('filters'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('search-filter-hasLinks')));
      await tester.pumpAndSettle();
      final field = tester.widget<TextField>(
        find.byKey(const Key('search-query')),
      );
      expect(field.controller!.text, contains('has:link'));
      // Not twice on the page.
      expect(find.byKey(const Key('search-filters')), findsOne);
    });

    testWidgets('the box leaves out what the bar and the chips have, and its '
        '⋮ holds the order, the mode, Tags and the help', (tester) async {
      source.hits = [_hit('hello.md', title: 'hello'), _hit('other.md')];
      await tester.pumpWidget(phone());
      await tester.pump();
      await type(tester, 'ell');
      expect(find.byKey(const Key('search-mode')), findsNothing);
      expect(find.byKey(const Key('search-order')), findsNothing);
      expect(find.byKey(const Key('open-tags')), findsNothing);
      expect(find.byKey(const Key('search-replace')), findsOne);
      expect(find.byKey(const Key('search-save')), findsOne);
      expect(counted('notes', '2'), findsOne);

      await tester.tap(find.byKey(const Key('search-options')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('search-order-name')));
      await tester.pumpAndSettle();
      expect(source.orders.last, SearchOrder.name);

      await tester.tap(find.byKey(const Key('search-options')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('search-options-contains')));
      await tester.pumpAndSettle();
      await tester.pump(const Duration(milliseconds: 200));
      expect(counted('notes', '1'), findsOne, reason: 'Contains');

      await tester.tap(find.byKey(const Key('search-options')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('open-tags')));
      await tester.pumpAndSettle();
      expect(tags, 1);

      await tester.tap(find.byKey(const Key('search-options')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('search-help')));
      await tester.pumpAndSettle();
      expect(find.text(AppStrings.searchHelpTitle), findsWidgets);
    });

    testWidgets('Replace and the bookmark are the app bar’s, in their place '
        'whether they work or not', (tester) async {
      source.hits = [_hit('a.md')];
      await tester.pumpWidget(phone());
      await tester.pump();
      final replace = find.byKey(const Key('search-replace'));
      final save = find.byKey(const Key('search-save'));
      final inBar = find.descendant(of: find.byType(AppBar), matching: replace);
      expect(inBar, findsOne);
      expect(tester.widget<IconButton>(replace).onPressed, isNull);
      expect(tester.widget<IconButton>(save).onPressed, isNull);
      final places = (tester.getRect(replace), tester.getRect(save));

      await type(tester, 'budget');
      expect(tester.widget<IconButton>(replace).onPressed, isNotNull);
      expect(tester.widget<IconButton>(save).onPressed, isNotNull);
      expect((tester.getRect(replace), tester.getRect(save)), places);

      await tester.tap(save);
      await tester.pump();
      expect(tester.widget<IconButton>(save).isSelected, isTrue);
      expect(await session.savedSearches, hasLength(1));

      // Replace mode takes the page: the chips make way for the panel.
      await tester.tap(replace);
      await tester.pump();
      await tester.pump();
      expect(find.byKey(const Key('replace-panel')), findsOne);
      expect(chip('notes'), findsNothing);
    });

    testWidgets('a chip rebuilds the body alone: the page is not built '
        'again, so it makes no new query bar', (tester) async {
      source.hits = [_hit('a.md')];
      await tester.pumpWidget(phone());
      await tester.pump();
      await type(tester, 'budget');
      // Each build of the page makes a new query bar.
      final bar = tester.widget(find.byType(SearchQueryBar));

      for (final name in ['tasks', 'commands', 'notes']) {
        await choose(tester, name);
        expect(
          tester.widget(find.byType(SearchQueryBar)),
          same(bar),
          reason: name,
        );
      }
      // Typing, which is the page's, makes one.
      await type(tester, 'budget now');
      expect(tester.widget(find.byType(SearchQueryBar)), isNot(same(bar)));
    });

    testWidgets('thumb-sized, and whole at 320 px wide with the text twice '
        'as big and the keyboard up', (tester) async {
      source.hits = [_hit('a.md', snippet: 'a long line of text about it')];
      narrow(tester, const Size(320, 640));
      await tester.pumpWidget(phone(scale: 2, keyboard: 260));
      await tester.pump();
      await type(tester, 'budget');
      for (final name in ['notes', 'tasks', 'commands', 'filters']) {
        expect(
          tester.getSize(chip(name)).height,
          greaterThanOrEqualTo(48),
          reason: name,
        );
        await tester.ensureVisible(chip(name));
      }
      for (final key in ['search-options', 'search-save', 'search-replace']) {
        final size = tester.getSize(find.byKey(Key(key)));
        expect(size.shortestSide, greaterThanOrEqualTo(48), reason: key);
      }
      for (final name in ['tasks', 'commands', 'notes']) {
        await choose(tester, name);
      }
      expect(tester.takeException(), isNull);
    });

    testWidgets('and in landscape, under bars 48 high', (tester) async {
      source.hits = [_hit('a.md')];
      narrow(tester, const Size(800, 360));
      await tester.pumpWidget(phone(barHeight: 48));
      await tester.pump();
      await type(tester, 'budget');
      await choose(tester, 'tasks');
      await choose(tester, 'notes');
      expect(tester.takeException(), isNull);
      expect(find.byKey(const Key('search-hit-a.md')), findsOne);
    });
  });
}

/// A source whose searches complete only after a microtask — for the
/// supersede assertion (the late query must win over the earlier,
/// still-pending one).
final class _SlowSource implements SearchSource {
  @override
  Future<List<({String? value, int count})>> tally(
    SearchQuery query,
    String key, {
    int limit = 50,
  }) async => const [];

  int _id = 0;
  int started = 0;

  @override
  int begin() => ++_id;

  @override
  bool isCurrent(int id) => id == _id;

  @override
  Future<List<SearchHit>> search(
    SearchQuery query, {
    required int? id,
    int limit = 200,
    SearchOrder order = SearchOrder.relevance,
    SearchHit? after,
  }) {
    started++;
    final queryAtStart = query.text.trim();
    return Future<List<SearchHit>>.delayed(
      Duration.zero,
      () => id == null || isCurrent(id)
          ? [
              _hit(
                queryAtStart == 'first' ? 'first.md' : 'second.md',
                title: queryAtStart == 'first' ? 'First hit' : 'Second hit',
              ),
            ]
          : const [],
    );
  }

  @override
  Future<int?> count(SearchQuery query, {required int? id}) async => 0;

  @override
  Future<Set<String>> fieldKeys() async => const {};

  @override
  Future<List<SearchHit>> searchContains(
    String pattern, {
    required int id,
    int limit = 200,
    SearchOrder order = SearchOrder.relevance,
    SearchQuery? within,
  }) {
    return search(parseQuery(pattern), id: id, limit: limit);
  }

  @override
  Stream<ContainsProgress> searchContainsStream(
    String pattern, {
    required int id,
    int limit = 200,
    SearchOrder order = SearchOrder.relevance,
    SearchQuery? within,
  }) async* {
    final hits = await searchContains(pattern, id: id, limit: limit);
    yield ContainsProgress(
      hits: hits,
      scanned: hits.length,
      total: hits.length,
      done: true,
    );
  }

  @override
  Future<PassageSet?> passages(
    SearchHit hit,
    List<PassageNeedle> needles,
  ) async => null;

  @override
  Stream<void> get changes => const Stream<void>.empty();

  @override
  Stream<ContainsProgress> searchInsideWords(
    SearchQuery query, {
    required int id,
    int limit = 200,
    SearchOrder order = SearchOrder.relevance,
  }) => Stream.value(
    const ContainsProgress(hits: [], scanned: 0, total: 0, done: true),
  );

  @override
  Future<List<Suggestion>> suggest(String word, {bool prefix = false}) async =>
      const [];
}

/// A source whose queries stay pending until [complete] — for the
/// supersede assertion on the too-short path (the late result must not
/// replace the hint).
final class _HangingSource implements SearchSource {
  @override
  Future<List<({String? value, int count})>> tally(
    SearchQuery query,
    String key, {
    int limit = 50,
  }) async => const [];

  int _id = 0;
  int started = 0;
  final Completer<void> _gate = Completer<void>();

  @override
  int begin() => ++_id;

  @override
  bool isCurrent(int id) => id == _id;

  void complete() {
    if (!_gate.isCompleted) _gate.complete();
  }

  @override
  Future<List<SearchHit>> search(
    SearchQuery query, {
    required int? id,
    int limit = 200,
    SearchOrder order = SearchOrder.relevance,
    SearchHit? after,
  }) async {
    started++;
    await _gate.future;
    if (id != null && !isCurrent(id)) return const [];
    return [_hit('first.md', title: 'First hit')];
  }

  @override
  Future<int?> count(SearchQuery query, {required int? id}) async => 0;

  @override
  Future<Set<String>> fieldKeys() async => const {};

  @override
  Future<List<SearchHit>> searchContains(
    String pattern, {
    required int id,
    int limit = 200,
    SearchOrder order = SearchOrder.relevance,
    SearchQuery? within,
  }) {
    return search(parseQuery(pattern), id: id, limit: limit);
  }

  @override
  Stream<ContainsProgress> searchContainsStream(
    String pattern, {
    required int id,
    int limit = 200,
    SearchOrder order = SearchOrder.relevance,
    SearchQuery? within,
  }) async* {
    final hits = await searchContains(pattern, id: id, limit: limit);
    yield ContainsProgress(
      hits: hits,
      scanned: hits.length,
      total: hits.length,
      done: true,
    );
  }

  @override
  Future<PassageSet?> passages(
    SearchHit hit,
    List<PassageNeedle> needles,
  ) async => null;

  @override
  Stream<void> get changes => const Stream<void>.empty();

  @override
  Stream<ContainsProgress> searchInsideWords(
    SearchQuery query, {
    required int id,
    int limit = 200,
    SearchOrder order = SearchOrder.relevance,
  }) => Stream.value(
    const ContainsProgress(hits: [], scanned: 0, total: 0, done: true),
  );

  @override
  Future<List<Suggestion>> suggest(String word, {bool prefix = false}) async =>
      const [];
}
