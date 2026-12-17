// Where the text is on screen, piece by piece, for the tests that scroll a
// page and ask whether what is read moved by the scroll and nothing else.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

/// The first word of each piece of text drawn on the screen that [mark]
/// matches, with where its top is.
Map<String, double> textTops(WidgetTester tester, Pattern mark) {
  final screen = tester.view.physicalSize.height / tester.view.devicePixelRatio;
  final tops = <String, double>{};
  for (final element in find.byType(RichText).evaluate()) {
    final text = (element.widget as RichText).text.toPlainText();
    final name = mark.allMatches(text).firstOrNull?.group(0);
    final box = element.renderObject;
    if (name == null || box is! RenderBox || !box.attached) continue;
    final top = box.localToGlobal(Offset.zero).dy;
    if (top + box.size.height > 0 && top < screen) tops[name] = top;
  }
  return tops;
}

/// Expects every piece of [before] still on screen to have moved by [by],
/// and at least one to be.
void expectMovedBy(
  Map<String, double> before,
  Map<String, double> after,
  double by, {
  String? reason,
}) {
  final still = before.keys.where(after.containsKey).toList();
  expect(still, isNotEmpty, reason: 'another page altogether ($reason)');
  for (final name in still) {
    expect(
      after[name]! - before[name]!,
      closeTo(by, 0.5),
      reason: '$name ($reason)',
    );
  }
}
