// The clock and the battery over a book in full screen (#1414): where the
// system's status bar is gone, the reader may keep both on the book, each
// picked on its own, and a device that cannot read a battery shows none.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/ui/epub_status_line.dart';

void main() {
  Future<void> show(
    WidgetTester tester, {
    bool clock = false,
    bool battery = false,
    DateTime Function()? now,
    EpubBatteryReading? readBattery,
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        home: MediaQuery(
          data: const MediaQueryData(alwaysUse24HourFormat: true),
          child: Scaffold(
            body: EpubStatusLine(
              clock: clock,
              battery: battery,
              now: now ?? () => DateTime(2026, 12, 4, 9, 41),
              readBattery: readBattery ?? () async => 73,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('shows the time and the battery as asked', (tester) async {
    await show(tester, clock: true, battery: true);
    expect(find.text('09:41'), findsOneWidget);
    expect(find.text('73%'), findsOneWidget);
    expect(find.byIcon(Icons.battery_5_bar), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('each is picked on its own', (tester) async {
    await show(tester, clock: true);
    expect(find.byKey(const Key('epub-status-clock')), findsOneWidget);
    expect(find.byKey(const Key('epub-status-battery')), findsNothing);

    await show(tester, battery: true);
    expect(find.byKey(const Key('epub-status-clock')), findsNothing);
    expect(find.byKey(const Key('epub-status-battery')), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('a battery that cannot be read is left out, the clock staying', (
    tester,
  ) async {
    await show(
      tester,
      clock: true,
      battery: true,
      readBattery: () async => throw UnsupportedError('no battery'),
    );
    expect(find.text('09:41'), findsOneWidget);
    expect(find.byKey(const Key('epub-status-battery')), findsNothing);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the clock moves on the minute', (tester) async {
    var now = DateTime(2026, 12, 4, 9, 41);
    await show(tester, clock: true, now: () => now);
    expect(find.text('09:41'), findsOneWidget);
    now = DateTime(2026, 12, 4, 9, 42);
    await tester.pump(const Duration(minutes: 1));
    expect(find.text('09:42'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });
}
