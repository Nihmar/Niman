// A clip's description with timed lines (#1477): a tap on a line plays the
// clip from there, and the line being played is marked.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/ui/kinds/audio_description.dart';

void main() {
  const timed = '[0:02] Good morning.\n[0:10] Next point.\nA note of mine.';

  Future<void> pump(
    WidgetTester tester, {
    String description = timed,
    ValueChanged<Duration>? onSeekTo,
    Duration? position,
  }) => tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: AudioDescription(
          description: description,
          style: null,
          onSeekTo: onSeekTo,
          position: position,
        ),
      ),
    ),
  );

  testWidgets('a tap on a line plays the clip from its time', (tester) async {
    final seen = <Duration>[];
    await pump(tester, onSeekTo: seen.add);
    await tester.tap(find.byKey(const Key('audio-line-1')));
    expect(seen, [const Duration(seconds: 10)]);
    expect(find.text('A note of mine.'), findsOneWidget);
    // A line with no time is only read.
    expect(find.byKey(const Key('audio-line-2')), findsNothing);
  });

  testWidgets('reads the lines a blank line apart as well as the old ones '
      '(#1477)', (tester) async {
    final seen = <Duration>[];
    await pump(
      tester,
      description: '[0:02] Good morning.\n\n[0:10] Next point.\n\nMine.',
      onSeekTo: seen.add,
    );
    // The blank lines are not rows of their own.
    expect(find.byKey(const Key('audio-line-0')), findsOneWidget);
    expect(find.byKey(const Key('audio-line-2')), findsOneWidget);
    await tester.tap(find.byKey(const Key('audio-line-2')));
    expect(seen, [const Duration(seconds: 10)]);
    expect(find.text('Mine.'), findsOneWidget);
  });

  testWidgets('marks the line being played', (tester) async {
    await pump(tester, onSeekTo: (_) {}, position: const Duration(seconds: 12));
    BoxDecoration? decoration(int line) =>
        tester
                .widget<Container>(
                  find.descendant(
                    of: find.byKey(Key('audio-line-$line')),
                    matching: find.byType(Container),
                  ),
                )
                .decoration
            as BoxDecoration?;
    expect(decoration(0)?.color, isNull);
    expect(decoration(1)?.color, isNotNull);
  });

  testWidgets('is plain text with no timed line, or nothing to seek', (
    tester,
  ) async {
    await pump(tester, description: 'Only words.', onSeekTo: (_) {});
    expect(find.byKey(const Key('audio-timed-description')), findsNothing);
    expect(find.text('Only words.'), findsOneWidget);
    await pump(tester);
    expect(find.byKey(const Key('audio-timed-description')), findsNothing);
    expect(find.textContaining('[0:02]'), findsOneWidget);
  });
}
