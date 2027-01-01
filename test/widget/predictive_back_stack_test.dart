// Android's back gesture over a page that is not a route: the page shrinks as
// the finger goes, shows what is under it, and letting go is a plain Back.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/ui/predictive_back_stack.dart';

void main() {
  final under = find.text('under');
  final over = find.text('over');

  /// One message of the gesture, as Android sends it.
  Future<void> gesture(
    WidgetTester tester,
    String method, [
    double? progress,
  ]) async {
    await tester.binding.defaultBinaryMessenger.handlePlatformMessage(
      SystemChannels.backGesture.name,
      const StandardMethodCodec().encodeMethodCall(
        MethodCall(
          method,
          progress == null
              ? null
              : <String, Object?>{
                  'touchOffset': <double>[5, 300],
                  'progress': progress,
                  'swipeEdge': 0,
                },
        ),
      ),
      (_) {},
    );
    await tester.pump();
  }

  Future<void> pumpPage(WidgetTester tester, {bool closes = true}) async {
    var open = true;
    await tester.pumpWidget(
      MaterialApp(
        home: StatefulBuilder(
          builder: (context, setState) => PopScope(
            canPop: !open,
            onPopInvokedWithResult: (didPop, _) {
              if (!didPop && closes) setState(() => open = false);
            },
            child: PredictiveBackStack(
              follows: open,
              hidesUnder: open,
              under: const Text('under'),
              over: open ? const Text('over') : const SizedBox.shrink(),
            ),
          ),
        ),
      ),
    );
  }

  testWidgets('the page follows the finger, and letting go is a Back', (
    tester,
  ) async {
    await pumpPage(tester);
    expect(under, findsNothing);
    final whole = tester.getRect(over).width;

    await gesture(tester, 'startBackGesture', 0);
    await gesture(tester, 'updateBackGestureProgress', 0.5);
    expect(under, findsOne);
    expect(tester.getRect(over).width, closeTo(whole * 0.95, 0.01));

    await gesture(tester, 'commitBackGesture');
    await tester.pumpAndSettle();
    expect(over, findsNothing);
    expect(under, findsOne);
  });

  testWidgets('a gesture taken back, or one the page keeps for itself, leaves '
      'it whole', (tester) async {
    await pumpPage(tester, closes: false);
    final whole = tester.getRect(over).width;
    for (final end in ['cancelBackGesture', 'commitBackGesture']) {
      await gesture(tester, 'startBackGesture', 0);
      await gesture(tester, 'updateBackGestureProgress', 0.5);
      await gesture(tester, end);
      await tester.pumpAndSettle();
      expect(tester.getRect(over).width, whole, reason: end);
      expect(under, findsNothing, reason: end);
    }
  });
}
