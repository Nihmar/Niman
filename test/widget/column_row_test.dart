// The row of a place's column, which the Todo and Books columns share: its
// count is whole however long, and ends where a short one does.
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/ui/column_row.dart';

void main() {
  testWidgets('a count of four digits is whole, and a short one stays put', (
    tester,
  ) async {
    Future<RenderParagraph> count(int number) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Align(
              alignment: Alignment.topLeft,
              child: SizedBox(
                width: 260,
                child: ColumnRow(
                  icon: Icons.book_outlined,
                  label: 'All',
                  count: number,
                  height: 34,
                  selected: false,
                  onPressed: () {},
                ),
              ),
            ),
          ),
        ),
      );
      return tester.renderObject(find.text('$number'));
    }

    final short = await count(7);
    final end = short.localToGlobal(short.size.bottomRight(Offset.zero));
    for (final number in [6184, 123456]) {
      final long = await count(number);
      expect(long.didExceedMaxLines, isFalse, reason: '$number');
      expect(
        long.size.width,
        greaterThanOrEqualTo(long.getMaxIntrinsicWidth(double.infinity)),
        reason: '$number',
      );
      expect(long.localToGlobal(long.size.bottomRight(Offset.zero)), end);
    }
  });
}
