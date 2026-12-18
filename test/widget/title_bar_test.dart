// T-PP-22: the app's own window title bar — the sidebar toggle, the drag
// area, and the window buttons over the seam (the close button goes
// through it, so it meets the unsaved-edits guard like the system one).
//
// #169 rides the same bar: where those buttons ended up goes to the window
// seam, which is what Windows hit-tests for Snap Layouts.
//
// #498 rides it too: the sidebar tooltip names the key bound now, not the
// shipped one.
//
// On a Mac the system draws the window's buttons, the traffic lights at the
// bar's left (docs/records/apple-platforms.md).
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/ui/app_shortcuts.dart';
import 'package:niman/src/ui/key_map.dart';
import 'package:niman/src/ui/marquee_text.dart';
import 'package:niman/src/ui/rail/rail_metrics.dart';
import 'package:niman/src/ui/search_box.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:niman/src/ui/title_bar.dart';

import '../fakes/fake_window_controller.dart';

Widget _host(
  FakeWindowController window, {
  bool sidebarVisible = true,
  VoidCallback? onToggle,
  RailMetrics rail = const RailMetrics(touch: false, labelled: true),
  Widget? history,
  OpenSearch? onOpenSearch,
  double tabsStart = 0,
  Widget? menu,
}) {
  return MaterialApp(
    home: Scaffold(
      body: AppTitleBar(
        title: 'Niman — note.md',
        sidebarVisible: sidebarVisible,
        onToggleSidebar: onToggle ?? () {},
        rail: rail,
        window: window,
        history: history,
        onOpenSearch: onOpenSearch,
        tabsStart: tabsStart,
        menu: menu,
        tabs: (drag) => Row(
          children: [
            const SizedBox(key: Key('first-tab'), width: 100, height: 30),
            Expanded(child: drag),
          ],
        ),
      ),
    ),
  );
}

void main() {
  testWidgets('shows the title and calls the sidebar toggle', (tester) async {
    var toggles = 0;
    final window = FakeWindowController();
    await tester.pumpWidget(_host(window, onToggle: () => toggles++));

    expect(find.text('Niman — note.md'), findsOne);
    await tester.tap(find.byKey(const Key('toggle-sidebar')));
    expect(toggles, 1);
  });

  testWidgets('the window buttons go through the controller', (tester) async {
    final window = FakeWindowController();
    await tester.pumpWidget(_host(window));

    await tester.tap(find.byKey(const Key('window-minimize')));
    await tester.tap(find.byKey(const Key('window-maximize')));
    await tester.tap(find.byKey(const Key('window-close')));
    await tester.pump();

    expect(window.minimizeCalls, 1);
    expect(window.maximizeCalls, 1);
    expect(window.closeCalls, 1);
  });

  testWidgets('the maximize button follows the window state', (tester) async {
    final window = FakeWindowController();
    await tester.pumpWidget(_host(window));
    expect(find.byIcon(Icons.crop_square), findsOne);

    window.maximized.value = true;
    await tester.pump();
    expect(find.byIcon(Icons.filter_none), findsOne);
  });

  testWidgets('the sidebar tooltip follows the keys bound now (#498)', (
    tester,
  ) async {
    final previous = AppKeyMap.current.value;
    addTearDown(() => AppKeyMap.current.value = previous);

    final window = FakeWindowController();
    await tester.pumpWidget(_host(window));
    expect(_sidebarTooltip(tester), contains('F9'));

    // The key is remapped (#159): the tooltip has to move with it, or it
    // points at a key that does nothing.
    AppKeyMap.current.value = previous.withBinding(
      AppCommand.toggleSidebar,
      const SingleActivator(LogicalKeyboardKey.keyB, alt: true),
    );
    await tester.pump();
    expect(_sidebarTooltip(tester), contains('Alt+B'));
  });

  // The toggle sits over the rail's glyphs and the title over the
  // panel, with the names under the rail's icons and without them.
  for (final labelled in [true, false]) {
    testWidgets('the toggle is centred on the rail, '
        '${labelled ? 'with' : 'without'} the names', (tester) async {
      final rail = RailMetrics(touch: false, labelled: labelled);
      await tester.pumpWidget(_host(FakeWindowController(), rail: rail));

      final toggle = tester.getCenter(find.byKey(const Key('toggle-sidebar')));
      expect(toggle.dx, rail.glyphCentre);
      final title = tester.getTopLeft(find.byType(MarqueeText).first);
      expect(title.dx, rail.panelStart);
    });
  }

  testWidgets('tells the window where the caption buttons are (#169)', (
    tester,
  ) async {
    // The report is in physical pixels; at ratio 1 it is the drawn
    // rectangle itself, so the two can be compared as they stand.
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final window = FakeWindowController();
    await tester.pumpWidget(_host(window));
    await tester.pump();

    final reported = window.captionButtons.last;
    expect(reported.minimize, _drawnRect(tester, 'window-minimize'));
    expect(reported.maximize, _drawnRect(tester, 'window-maximize'));
    expect(reported.close, _drawnRect(tester, 'window-close'));
  });

  testWidgets('reports the buttons in physical pixels (#169)', (tester) async {
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);

    final window = FakeWindowController();
    await tester.pumpWidget(_host(window));
    await tester.pump();

    expect(
      window.captionButtons.last.close,
      _scaled(_drawnRect(tester, 'window-close'), 2),
    );
  });

  testWidgets('the rectangles follow the bar as it lays out again (#169)', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(800, 600);
    addTearDown(tester.view.reset);

    final window = FakeWindowController();
    await tester.pumpWidget(_host(window));
    final narrow = window.captionButtons.last.close;

    // A wider window moves the buttons to its right edge; the platform has
    // to be told again, or it hit-tests where they used to be.
    tester.view.physicalSize = const Size(1200, 800);
    await tester.pump();

    final wide = window.captionButtons.last.close;
    expect(wide.right, greaterThan(narrow.right));
    expect(wide, _drawnRect(tester, 'window-close'));
  });

  testWidgets('on a Mac the bar leaves the buttons to the traffic lights', (
    tester,
  ) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
    try {
      await tester.pumpWidget(_host(FakeWindowController()));

      expect(find.byKey(const Key('window-minimize')), findsNothing);
      expect(find.byKey(const Key('window-close')), findsNothing);
      // The toggle starts past the lights, which sit at the bar's left.
      final toggle = tester.getTopLeft(find.byKey(const Key('toggle-sidebar')));
      expect(toggle.dx, greaterThanOrEqualTo(70));
    } finally {
      debugDefaultTargetPlatformOverride = null;
    }
  });

  // The box that stands for the palette, before the menu.
  group('the search box', () {
    final box = find.byKey(const Key('search-box'));
    const history = SizedBox(
      key: Key('arrows'),
      width: AppTitleBar.historyWidth,
      height: 30,
    );
    const menu = SizedBox(key: Key('menu'), width: 44, height: 38);

    Future<void> pumpAt(
      WidgetTester tester,
      double width, {
      OpenSearch? open,
      double tabsStart = 340,
    }) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = Size(width, 600);
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        _host(
          FakeWindowController(),
          history: history,
          menu: menu,
          onOpenSearch: open ?? (_) {},
          tabsStart: tabsStart,
        ),
      );
    }

    testWidgets('is 250 wide, outlined, before the menu', (tester) async {
      await pumpAt(tester, 1400);
      final rect = tester.getRect(box);
      // The box and the 4 px either side of it that keep it off its neighbours.
      expect(rect.width, SearchBox.fullWidth - 8);
      expect(
        rect.right + 4,
        tester.getRect(find.byKey(const Key('menu'))).left,
      );
      expect(find.text(AppStrings.searchBoxLabel), findsOne);
      expect(find.text('Ctrl+O'), findsOne);
    });

    testWidgets('opens the palette under its rectangle, and is no field', (
      tester,
    ) async {
      Rect? opened;
      await pumpAt(tester, 1400, open: (rect) => opened = rect);
      expect(find.byType(TextField), findsNothing);
      await tester.tap(box);
      expect(opened, tester.getRect(box));
    });

    testWidgets('shrinks to the magnifier where the tabs would give', (
      tester,
    ) async {
      // The tabs keep 480 px beside the whole box, and more than it.
      await pumpAt(tester, 1200);
      expect(tester.getSize(box).width, SearchBox.compactWidth - 8);
      expect(find.text(AppStrings.searchBoxLabel), findsNothing);
      expect(find.byIcon(Icons.search), findsOne);
      final tabs = tester.getRect(find.byKey(const Key('first-tab')));
      expect(tabs.left, 340, reason: 'the tabs start where the panes do');

      await pumpAt(tester, 1500);
      expect(tester.getSize(box).width, SearchBox.fullWidth - 8);
    });

    testWidgets('leaves the tabs the larger part, at any width', (
      tester,
    ) async {
      for (final width in [900.0, 1100.0, 1230.0, 1260.0, 1500.0, 1920.0]) {
        await pumpAt(tester, width);
        final size = tester.getSize(box);
        // From where the panes start to the box's own padding.
        final tabs = tester.getRect(box).left - 4 - 340;
        expect(tabs, greaterThan(size.width), reason: '$width');
        if (size.width > SearchBox.compactWidth) {
          expect(tabs, greaterThanOrEqualTo(480), reason: '$width');
        }
      }
    });

    testWidgets('shows the key of Go to note read from the map in force', (
      tester,
    ) async {
      final previous = AppKeyMap.current.value;
      addTearDown(() => AppKeyMap.current.value = previous);
      await pumpAt(tester, 1400);
      AppKeyMap.current.value = previous.withBinding(
        AppCommand.goToNote,
        const SingleActivator(LogicalKeyboardKey.keyK, control: true),
      );
      await tester.pump();
      expect(find.text('Ctrl+K'), findsOne);
      expect(find.text('Ctrl+O'), findsNothing);
    });

    testWidgets('is not drawn where nothing opens', (tester) async {
      await tester.pumpWidget(_host(FakeWindowController()));
      expect(box, findsNothing);
    });

    testWidgets('keeps the tabs where the panes start, the arrows beside the '
        'toggle', (tester) async {
      await pumpAt(tester, 1400);
      final toggle = tester.getRect(find.byKey(const Key('toggle-sidebar')));
      expect(tester.getTopLeft(find.byKey(const Key('first-tab'))).dx, 340);
      expect(
        tester.getRect(find.byKey(const Key('arrows'))).left,
        toggle.right,
      );
    });
  });
}

/// Where the button [label] was drawn, in the view's logical pixels.
Rect _drawnRect(WidgetTester tester, String label) =>
    tester.getRect(find.byKey(Key(label)));

/// The sidebar toggle's tooltip, as it stands.
String _sidebarTooltip(WidgetTester tester) =>
    tester
        .widget<IconButton>(find.byKey(const Key('toggle-sidebar')))
        .tooltip ??
    '';

/// [rect] scaled by [scale], the way a report scales drawn pixels.
Rect _scaled(Rect rect, double scale) => Rect.fromLTWH(
  rect.left * scale,
  rect.top * scale,
  rect.width * scale,
  rect.height * scale,
);
