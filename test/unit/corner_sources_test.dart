// The interface's corners are Material's shape scale: 4, 8, 12, 16 and 28, and
// a pill. Nineteen different radii had grown in, two of them often in one row.
// 1 to 3 are for what is a few pixels tall: a bar, a swatch, a book's edge.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

void main() {
  test('no widget rounds a corner off the shape scale', () {
    const scale = {'1', '2', '3', '4', '8', '12', '16', '28', '999'};
    final radius = RegExp(r'Radius\.circular\((\d+(?:\.\d+)?)\)');
    final offenders = <String>[];
    final ui = Directory(p.join('lib', 'src', 'ui'));
    for (final entity in ui.listSync(recursive: true)) {
      if (entity is! File || !entity.path.endsWith('.dart')) continue;
      for (final (i, line) in entity.readAsLinesSync().indexed) {
        for (final match in radius.allMatches(line)) {
          if (!scale.contains(match[1])) {
            offenders.add('${entity.path}:${i + 1}');
          }
        }
      }
    }
    expect(offenders, isEmpty, reason: 'one of 4, 8, 12, 16, 28 or 999');
  });
}
