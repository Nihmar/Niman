// Two edits of a chapter over the same characters (#1534): no plan should
// make them, and if one does the chapter is refused, as any other chapter
// the write-back cannot write, not stopped by an error nobody expects.
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/epub/edit/chapter_failure.dart';
import 'package:niman/src/epub/edit/chapter_splice.dart';

void main() {
  final refused = throwsA(
    isA<ChapterWriteFailure>().having(
      (f) => f.reason,
      'reason',
      ChapterFailureReason.malformed,
    ),
  );

  test('edits that overlap are a failure of the chapter', () {
    final splices = Splices()
      ..replace(0, 4, 'a')
      ..replace(2, 6, 'b');
    expect(() => splices.applyTo('one two'), refused);
  });

  test('so is an edit outside the block it was made for', () {
    final splices = Splices()..replace(0, 4, 'a');
    expect(() => splices.applyWithin('one two', 2, 7), refused);
  });
}
