// 0.0.8 test round: a narrow pane (a split window at 960 px) cut the
// tabs' names at the start and let the status row paint over the pane
// beside it; with the tree hidden, the first tab stuck to the sidebar
// toggle.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/ui/note_tab_bar.dart';
import 'package:niman/src/ui/note_view_chrome.dart';
import 'package:niman/src/ui/rail/rail_metrics.dart';
import 'package:niman/src/ui/shell_preview_actions.dart';
import 'package:niman/src/ui/title_bar.dart';
import 'package:niman/src/workspace/workspace_tab.dart';

import '../fakes/fake_window_controller.dart';

Widget _in(double width, Widget child) => MaterialApp(
  home: Scaffold(
    body: Align(
      alignment: Alignment.topLeft,
      child: SizedBox(width: width, height: 60, child: child),
    ),
  ),
);

NoteTabBar _tabs(List<String> paths) => NoteTabBar(
  tabs: [for (final path in paths) WorkspaceTab(path)],
  active: 0,
  unsaved: const {},
  onActivate: (_) {},
  onClose: (_) {},
  onNew: () {},
);

NoteStatusRow _status() => NoteStatusRow(
  loading: false,
  showPreview: false,
  showWysiwyg: false,
  showSpellCheck: true,
  canSwitchEditorKind: true,
  wordCount: 1234,
  statusText: 'Saved',
  previewToggle: PreviewToggleAction(previewVisible: false, onToggle: () {}),
  onOutline: (_) async {},
  onFind: () {},
  onSpellCheck: () async {},
  onToggleEditorKind: () {},
  onToggleTypewriter: () {},
);

void main() {
  testWidgets('in a narrow pane the tabs shrink, their names cut at the '
      'end, not the start', (tester) async {
    await tester.pumpWidget(
      _in(260, _tabs(['a-rather-long-name.md', 'another-long-one.md'])),
    );
    await tester.pumpAndSettle();
    final bar = tester.getRect(find.byType(NoteTabBar));
    for (final label in ['a-rather-long-name', 'another-long-one']) {
      final text = tester.getRect(find.text(label));
      expect(text.left, greaterThanOrEqualTo(bar.left), reason: label);
    }
    final strip = tester.state<ScrollableState>(find.byType(Scrollable));
    expect(strip.position.pixels, 0, reason: 'nothing scrolled away');
  });

  testWidgets('with no room even for the narrowest tabs, the row scrolls', (
    tester,
  ) async {
    await tester.pumpWidget(
      _in(260, _tabs([for (var i = 0; i < 8; i++) 'note$i.md'])),
    );
    await tester.pumpAndSettle();
    final strip = tester.state<ScrollableState>(find.byType(Scrollable));
    expect(strip.position.maxScrollExtent, greaterThan(0));
  });

  testWidgets('a status row too wide for its pane stays inside it', (
    tester,
  ) async {
    await tester.pumpWidget(_in(220, _status()));
    await tester.pumpAndSettle();
    // A Row painting past its box raises an overflow in tests.
    expect(tester.takeException(), isNull);
    final row = tester.getRect(find.byKey(const Key('status-row')));
    expect(row.width, lessThanOrEqualTo(220));
  });

  testWidgets('with room, the readings still sit at the right end', (
    tester,
  ) async {
    await tester.pumpWidget(_in(900, _status()));
    await tester.pumpAndSettle();
    final saved = tester.getRect(find.text('Saved'));
    expect(saved.right, greaterThan(700));
  });

  testWidgets("a pointer's row is a thin bar: what the note is at the left, "
      'its ways to show at the right, in one click each', (tester) async {
    final calls = <String>[];
    Widget bar({required bool preview, required bool wysiwyg}) => MaterialApp(
      theme: ThemeData(platform: TargetPlatform.linux),
      home: Scaffold(
        body: Align(
          alignment: Alignment.topLeft,
          child: NoteStatusRow(
            loading: false,
            showPreview: preview,
            showWysiwyg: wysiwyg,
            showSpellCheck: false,
            canSwitchEditorKind: true,
            wordCount: 12,
            statusText: 'Saved',
            previewToggle: PreviewToggleAction(
              previewVisible: preview,
              onToggle: () => calls.add('preview'),
            ),
            onOutline: (_) async {},
            onFind: () {},
            onSpellCheck: () async {},
            onToggleEditorKind: () => calls.add('kind'),
          ),
        ),
      ),
    );
    Finder mode(String id) => find.byKey(Key('note-mode-$id'));
    await tester.pumpWidget(bar(preview: false, wysiwyg: false));
    final row = find.byKey(const Key('status-row'));
    expect(tester.getSize(row).height, lessThanOrEqualTo(30));
    expect(tester.getRect(find.text('Saved')).right, lessThan(200));
    expect(
      tester.getRect(mode('read')).right,
      greaterThan(tester.getSize(row).width - 20),
    );
    // The one on is no switch.
    await tester.tap(mode('source'));
    expect(calls, isEmpty);
    await tester.tap(mode('live'));
    expect(calls, ['kind']);

    // From the read view to the editor that was not the note's: both.
    calls.clear();
    final live = tester.getRect(mode('live'));
    await tester.pumpWidget(bar(preview: true, wysiwyg: false));
    expect(tester.getTopLeft(mode('live')).dy, live.top);
    expect(
      tester.getTopLeft(mode('live')).dx,
      moreOrLessEquals(live.left, epsilon: 2),
      reason: 'the word that is on is a little heavier, and that is all',
    );
    await tester.tap(mode('live'));
    expect(calls, ['kind', 'preview']);
    calls.clear();
    await tester.tap(mode('source'));
    expect(calls, ['preview']);
  });

  testWidgets('with the tree hidden, the first tab keeps off the toggle '
      'and over the panel', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: AppTitleBar(
            title: 'Niman',
            sidebarVisible: false,
            onToggleSidebar: () {},
            rail: _rail,
            window: FakeWindowController(customTitleBar: true),
            // The panes' island with the tree hidden: the rail, the base's
            // pixel and the islands' gap.
            tabsStart: _panesStart,
            tabs: (drag) => _tabs(['alpha.md']),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final toggle = tester.getRect(find.byKey(const Key('toggle-sidebar')));
    // The tab's own box, its outline included, not the name inside it.
    final tab = tester.getRect(
      find.ancestor(of: find.text('alpha'), matching: find.byType(InkWell)),
    );
    expect(tab.left, _panesStart, reason: 'over the panel, not past it');
    // Room still (0.0.8 test round): the chrome's own 4 px is the floor
    // now (#749), and the toggle centred on the rail's glyphs (#708)
    // leaves 6.
    expect(tab.left - toggle.right, greaterThanOrEqualTo(4));
  });
}

/// The rail with its names, under the title bar.
const RailMetrics _rail = RailMetrics(touch: false, labelled: true);

/// Where the panes' island starts with the tree hidden.
final double _panesStart = _rail.panelStart;
