// The wide layout's islands: the tree, the panes and the side panel are
// rounded islands on the chrome's base, a gap from the window's edges and
// from each other. The panes do not move when the tree or the panel comes
// and goes but by the edge that has to; Zen takes the window edge to edge;
// the phone has no islands at all.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/app.dart';
import 'package:niman/src/library/library_state.dart';
import 'package:niman/src/todo/todo_source.dart';
import 'package:niman/src/ui/hidden_slot.dart';
import 'package:niman/src/ui/island.dart';
import 'package:niman/src/ui/marquee_text.dart';
import 'package:niman/src/ui/resize_divider.dart';
import 'package:niman/src/ui/window_controller.dart';

import '../fakes/fake_library_session.dart';
import '../fakes/fake_todo_source.dart';
import '../fakes/fake_window_controller.dart';
import '../fakes/shell_harness.dart';

void main() {
  late FakeLibrarySession controller;
  late FakeFilePicker filePicker;

  setUp(() {
    controller = FakeLibrarySession();
    filePicker = useFakeFilePicker();
  });

  Future<void> pumpAt(WidgetTester tester, Size size) async {
    setSurfaceSize(tester, size);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          librarySessionProvider.overrideWithValue(controller),
          todoSourceFactoryProvider.overrideWithValue((_) => FakeTodoSource()),
          windowControllerProvider.overrideWithValue(
            FakeWindowController(customTitleBar: true),
          ),
        ],
        child: const NimanApp(),
      ),
    );
    await tester.pump();
    await openLibrary(tester, filePicker);
    await controller.createNote(parentPath: '', name: 'alpha');
    await settle(tester);
    await tester.tap(noteRow('alpha.md'));
    await settle(tester);
  }

  Future<void> press(WidgetTester tester, LogicalKeyboardKey key) async {
    await tester.sendKeyEvent(key);
    await settle(tester);
  }

  final panes = find.byKey(const Key('panes-island'));
  final tree = find.byKey(const Key('tree-island'));
  final dock = find.byKey(const Key('dock-island'));
  const size = Size(1400, 900);
  const gap = Island.gap;

  /// Where the panels start: past the rail and the base's gap.
  double panelStart(WidgetTester tester) =>
      tester.getSize(find.byKey(const Key('shell-rail'))).width + gap;

  /// The clip [island] puts around what it holds.
  ClipRRect clipOf(WidgetTester tester, Finder island) => tester.widget(
    find.descendant(of: island, matching: find.byType(ClipRRect)).first,
  );

  testWidgets('the tree, the panes and the side panel float on the base, '
      'rounded and a gap apart', (tester) async {
    await pumpAt(tester, size);
    final bar = tester.getRect(find.byKey(const Key('title-bar')));
    final treeRect = tester.getRect(tree);
    final panesRect = tester.getRect(panes);
    final dockRect = tester.getRect(dock);

    // The gap around: the title bar sits on the islands (#749), the rail
    // and the window's right and bottom edges keep the gap.
    for (final rect in [treeRect, panesRect, dockRect]) {
      expect(rect.top, bar.bottom);
      expect(rect.bottom, size.height - gap);
    }
    expect(treeRect.left, panelStart(tester));
    expect(dockRect.right, size.width - gap);
    // The rail's buttons stand off the tree by the islands' gap, the same
    // they keep from the window's left edge: the glyph sits in the middle
    // between the edge and the panel (#749).
    final button = tester.getRect(find.byKey(const Key('rail-files')));
    expect(treeRect.left - button.right, gap);
    expect(button.left, gap);
    // The dividers are the base between two islands.
    expect(panesRect.left, treeRect.right + ResizeDivider.width);
    expect(dockRect.left, panesRect.right + ResizeDivider.width);
    // Drawing nothing, they still take the islands' full height to grab.
    for (final divider in ['tree-divider', 'dock-divider']) {
      expect(tester.getRect(find.byKey(Key(divider))).height, panesRect.height);
    }

    for (final island in [tree, panes, dock]) {
      final clip = clipOf(tester, island);
      expect(clip.borderRadius, BorderRadius.circular(Island.radius));
      expect(clip.clipBehavior, Clip.antiAlias);
    }

    // The base is the title bar's color, the island the note's ground.
    final scheme = Theme.of(tester.element(panes)).colorScheme;
    expect(
      tester
          .widget<Scaffold>(
            find.ancestor(of: panes, matching: find.byType(Scaffold)).first,
          )
          .backgroundColor,
      scheme.surfaceContainer,
    );
    final ground = tester.widget<Material>(
      find.descendant(of: panes, matching: find.byType(Material)).first,
    );
    expect(ground.color, scheme.surface);
  }, variant: desktopDensity);

  testWidgets("a divider is grabbed over the islands' edges, not only in "
      'the gap (#786)', (tester) async {
    await pumpAt(tester, size);
    final treeRect = tester.getRect(tree);
    final dockRect = tester.getRect(dock);
    for (final (divider, gapLeft) in [
      ('tree-divider', treeRect.right),
      ('dock-divider', dockRect.left - ResizeDivider.width),
    ]) {
      final grab = tester.getRect(find.byKey(Key(divider)));
      expect(grab.width, ResizeDivider.grabWidth);
      expect(grab.left, gapLeft - ResizeDivider.overhang);
    }

    // A drag that starts on the tree island's last pixel and on the side
    // panel's first one moves the edge, as one in the gap does.
    final y = treeRect.center.dy;
    await tester.dragFrom(Offset(treeRect.right - 1, y), const Offset(40, 0));
    await settle(tester);
    expect(tester.getRect(tree).width, treeRect.width + 40);

    await tester.dragFrom(Offset(dockRect.left + 1, y), const Offset(-40, 0));
    await settle(tester);
    expect(tester.getRect(dock).width, dockRect.width + 40);
  }, variant: desktopDensity);

  testWidgets(
    'the tabs start at the panes island with the tree, and past the history '
    'arrows without it',
    (tester) async {
      await pumpAt(tester, size);
      Rect tab() => tester.getRect(find.byKey(const Key('note-tab-0')));
      expect(tab().left, tester.getRect(panes).left);

      // The tree gone, the panes start under the toggle and the arrows beside
      // it, which have the bar's left: the tabs follow them.
      await tester.tap(find.byKey(const Key('toggle-sidebar')));
      await settle(tester);
      expect(tree, findsNothing);
      final arrows = tester.getRect(find.byKey(const Key('title-forward')));
      expect(tab().left, greaterThan(arrows.right));
      expect(tab().left, lessThan(arrows.right + 8));
    },
    // A desktop draws the bar's toggle at its own density: on a phone's
    // the tabs lined up while a desktop put them 6 px left. A Mac's bar
    // starts past the traffic lights (the test after the next).
    variant: const TargetPlatformVariant({
      TargetPlatform.linux,
      TargetPlatform.windows,
    }),
  );

  testWidgets(
    "the bar's toggle stands over the rail's glyphs, its name after the "
    'history arrows beside it',
    (tester) async {
      // #708: the toggle stood 3 px left of the column of icons under it,
      // the library's name 6 px left of the panel.
      await pumpAt(tester, size);
      final toggle = tester.getRect(find.byKey(const Key('toggle-sidebar')));
      final rail = tester.getRect(find.byKey(const Key('rail-files')));
      expect(toggle.center.dx, rail.center.dx);
      final title = find
          .descendant(
            of: find.byKey(const Key('title-bar')),
            matching: find.byType(MarqueeText),
          )
          .first;
      // The history's arrows are beside the toggle, over the tree's edge: the
      // name starts after them.
      final arrows = tester.getRect(find.byKey(const Key('title-forward')));
      expect(arrows.left, greaterThan(toggle.right));
      expect(tester.getRect(title).left, arrows.right + 8);
    },
    variant: const TargetPlatformVariant({
      TargetPlatform.linux,
      TargetPlatform.windows,
    }),
  );

  testWidgets(
    'on a Mac the bar starts past the traffic lights, and the tabs keep the '
    "tree's edge while there is one",
    (tester) async {
      // docs/records/apple-platforms.md: the system draws the window's
      // buttons at the bar's left, so the toggle cannot stand over the rail.
      await pumpAt(tester, size);
      Rect tab() => tester.getRect(find.byKey(const Key('note-tab-0')));
      Rect toggle() => tester.getRect(find.byKey(const Key('toggle-sidebar')));
      expect(toggle().left, greaterThanOrEqualTo(70));
      expect(tab().left, tester.getRect(panes).left);

      // With the tree gone the island starts under the lights: the tabs
      // follow the toggle and the history's arrows instead.
      await tester.tap(find.byKey(const Key('toggle-sidebar')));
      await settle(tester);
      expect(tree, findsNothing);
      final arrows = tester.getRect(find.byKey(const Key('title-forward')));
      expect(arrows.left, greaterThan(toggle().right));
      expect(tab().left, greaterThan(arrows.right));
      expect(tab().left, lessThan(arrows.right + 8));
    },
    variant: TargetPlatformVariant.only(TargetPlatform.macOS),
  );

  testWidgets('the tree and the side panel come and go, and the panes keep '
      'every other edge', (tester) async {
    await pumpAt(tester, size);
    final before = tester.getRect(panes);

    await tester.tap(find.byKey(const Key('toggle-sidebar')));
    await settle(tester);
    expect(tree, findsNothing);
    final noTree = tester.getRect(panes);
    expect(noTree.left, panelStart(tester));
    expect(noTree.top, before.top);
    expect(noTree.right, before.right);
    expect(noTree.bottom, before.bottom);

    await tester.tap(find.byKey(const Key('dock-toggle')));
    await settle(tester);
    expect(dock, findsNothing);
    final alone = tester.getRect(panes);
    expect(alone.left, noTree.left);
    expect(alone.top, before.top);
    expect(alone.right, size.width - gap);
  }, variant: desktopDensity);

  testWidgets('Zen takes the window edge to edge, square', (tester) async {
    await pumpAt(tester, size);
    await press(tester, LogicalKeyboardKey.f11);
    final zenBar = tester.getRect(find.byKey(const Key('zen-title-bar')));
    final rect = tester.getRect(panes);
    expect(rect.left, 0);
    expect(rect.right, size.width);
    expect(rect.top, zenBar.bottom);
    expect(rect.bottom, size.height);
    final clip = clipOf(tester, panes);
    expect(clip.borderRadius, BorderRadius.zero);
    expect(clip.clipBehavior, Clip.none);

    await press(tester, LogicalKeyboardKey.f11);
    expect(clipOf(tester, panes).clipBehavior, Clip.antiAlias);
    expect(tester.getRect(panes).left, greaterThan(gap));
  });

  // #712: Todo is a content destination now, not an island of its own: it
  // opens in the panes, with its own column in the left island. The dock
  // belongs to the notes: it gives up its room while the page covers the
  // pane, and has it again with the notes.
  testWidgets('a content tab keeps the island and the panes, the dock gives '
      'way', (tester) async {
    await pumpAt(tester, size);
    await tester.tap(find.byKey(const Key('rail-todo')));
    await settle(tester);

    expect(tree.hitTestable(), findsOne);
    expect(find.byKey(const Key('todo-header')), findsOne);
    expect(panes.hitTestable(), findsOne);
    expect(dock.hitTestable(), findsNothing);
    expect(
      tester
          .widget<HiddenSlot>(find.byKey(const Key('content-pane-todo')))
          .hidden,
      isFalse,
    );

    await tester.tap(find.byKey(const Key('rail-files')));
    await settle(tester);
    expect(dock.hitTestable(), findsOne);
    // A desktop's: a tablet lays the tree over a page (#1266).
  }, variant: desktopDensity);

  testWidgets('the phone has no islands', (tester) async {
    await pumpAt(tester, const Size(400, 800));
    expect(find.byType(Island, skipOffstage: false), findsNothing);
  });
}
