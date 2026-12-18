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
import 'package:niman/src/ui/title_bar.dart';

import '../fakes/fake_window_controller.dart';

Widget _host(
  FakeWindowController window, {
  bool sidebarVisible = true,
  VoidCallback? onToggle,
  RailMetrics rail = const RailMetrics(touch: false, labelled: true),
  Widget? history,
  double tabsStart = 0,
}) {
  // A desktop's own bar: its density is a pointer's.
  return MaterialApp(
    theme: ThemeData(visualDensity: VisualDensity.compact),
    home: Scaffold(
      body: AppTitleBar(
        title: 'Niman — note.md',
        sidebarVisible: sidebarVisible,
        onToggleSidebar: onToggle ?? () {},
        rail: rail,
        window: window,
        history: history,
        tabsStart: tabsStart,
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

  // The history's arrows stand beside the toggle, and the tabs keep where the
  // panes start.
  group('the history arrows', () {
    const arrows = SizedBox(
      key: Key('arrows'),
      width: AppTitleBar.historyWidth,
      height: 30,
    );

    Future<void> pumpAt(WidgetTester tester, {double tabsStart = 340}) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(1400, 600);
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        _host(FakeWindowController(), history: arrows, tabsStart: tabsStart),
      );
    }

    testWidgets('keep the tabs where the panes start, beside the toggle', (
      tester,
    ) async {
      await pumpAt(tester);
      final toggle = tester.getRect(find.byKey(const Key('toggle-sidebar')));
      expect(tester.getTopLeft(find.byKey(const Key('first-tab'))).dx, 340);
      expect(
        tester.getRect(find.byKey(const Key('arrows'))).left,
        toggle.right,
      );
    });

    testWidgets('push the tabs only where the panes would start under them', (
      tester,
    ) async {
      // The tree hidden: the panes start at the rail, under the arrows.
      await pumpAt(tester, tabsStart: 90);
      final arrowsRight = tester.getRect(find.byKey(const Key('arrows'))).right;
      expect(
        tester.getTopLeft(find.byKey(const Key('first-tab'))).dx,
        greaterThan(arrowsRight),
      );
    });

    testWidgets('give the name the room that is left, after them', (
      tester,
    ) async {
      await pumpAt(tester);
      final arrowsRight = tester.getRect(find.byKey(const Key('arrows'))).right;
      final title = tester.getTopLeft(find.byType(MarqueeText).first);
      expect(title.dx, greaterThanOrEqualTo(arrowsRight));
    });

    testWidgets('on a Mac follow the toggle past the lights', (tester) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
      try {
        await pumpAt(tester, tabsStart: 400);
        final toggle = tester.getRect(find.byKey(const Key('toggle-sidebar')));
        expect(toggle.left, greaterThanOrEqualTo(70));
        expect(
          tester.getRect(find.byKey(const Key('arrows'))).left,
          toggle.right,
        );
        expect(tester.getTopLeft(find.byKey(const Key('first-tab'))).dx, 400);
      } finally {
        debugDefaultTargetPlatformOverride = null;
      }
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
