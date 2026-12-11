import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/ui/theme/toast_width_scope.dart';

/// Shows a snackbar in a window [windowWidth] wide, under a theme whose
/// toast is [width] wide, and returns the width the snackbar is drawn at.
Future<double> _toastWidth(
  WidgetTester tester, {
  required double windowWidth,
  required double? width,
}) async {
  tester.view.physicalSize = Size(windowWidth, 600);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      theme: ThemeData(
        snackBarTheme: SnackBarThemeData(
          behavior: SnackBarBehavior.floating,
          width: width,
        ),
      ),
      builder: (context, child) => ToastWidthScope(child: child!),
      home: Scaffold(
        body: Builder(
          builder: (context) => TextButton(
            onPressed: () =>
                ScaffoldMessenger.of(context)
                    .showSnackBar(const SnackBar(content: Text('Exported'))),
            child: const Text('show'),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.text('show'));
  await tester.pumpAndSettle();
  // The SnackBar widget spans the window; the toast is its Material.
  return tester
      .getSize(
        find
            .descendant(
              of: find.byType(SnackBar),
              matching: find.byType(Material),
            )
            .first,
      )
      .width;
}

void main() {
  group('the desktop toast (#1499)', () {
    testWidgets('keeps its width in a window wide enough', (tester) async {
      expect(await _toastWidth(tester, windowWidth: 1200, width: 520), 520);
    });

    testWidgets('keeps a margin inside a narrower window', (tester) async {
      expect(
        await _toastWidth(tester, windowWidth: 400, width: 520),
        400 - 2 * ToastWidthScope.margin,
      );
    });

    testWidgets('leaves a theme without a width alone', (tester) async {
      // The Material bar spans the window less the theme's own insets.
      final drawn = await _toastWidth(tester, windowWidth: 400, width: null);
      expect(drawn, lessThan(400));
      expect(drawn, greaterThan(400 - 2 * ToastWidthScope.margin - 1));
    });
  });

  test('a cap never goes below zero', () {
    expect(ToastWidthScope.capped(520, 20), 0);
    expect(ToastWidthScope.capped(520, 1000), 520);
  });
}
