// A transcript with the times of its segments (#1477): the lines it is
// written as, read back, and the line a clip is playing.
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/transcription/timed_transcript.dart';
import 'package:niman/src/ui/kinds/audio_chat.dart';

TranscriptSegment _at(int seconds, String text) => TranscriptSegment(
  from: Duration(seconds: seconds),
  to: Duration(seconds: seconds + 2),
  text: text,
);

void main() {
  group('the time of a line', () {
    test('is minutes and seconds, hours from the first', () {
      expect(formatTranscriptTime(Duration.zero), '0:00');
      expect(formatTranscriptTime(const Duration(seconds: 65)), '1:05');
      expect(
        formatTranscriptTime(const Duration(minutes: 59, seconds: 59)),
        '59:59',
      );
      expect(
        formatTranscriptTime(const Duration(hours: 1, minutes: 2, seconds: 5)),
        '1:02:05',
      );
      expect(formatTranscriptTime(const Duration(milliseconds: 4999)), '0:04');
    });
  });

  group('writing the segments', () {
    test('is a stamped line each, cleaned', () {
      expect(
        timedTranscript([
          _at(0, ' Hello  there. '),
          _at(5, '[Music]'),
          _at(70, ' Bye [laughs] now. '),
        ]),
        '[0:00] Hello there.\n\n[1:10] Bye now.',
      );
    });

    test('is empty when nothing was said', () {
      expect(timedTranscript([_at(0, '[BLANK_AUDIO]'), _at(3, '  ')]), isEmpty);
      expect(timedTranscript(const []), isEmpty);
    });
  });

  group('reading a line back', () {
    test('finds its time and its words', () {
      expect(parseTranscriptLine('[1:05] Next point.'), (
        at: const Duration(minutes: 1, seconds: 5),
        text: 'Next point.',
      ));
      expect(parseTranscriptLine('[1:02:05] Late.'), (
        at: const Duration(hours: 1, minutes: 2, seconds: 5),
        text: 'Late.',
      ));
    });

    test('takes a line that has no time for all text', () {
      for (final line in [
        'Just words.',
        '',
        '[note] not a time',
        '[1:5] seconds need two digits',
        'a [1:05] time not at the start',
      ]) {
        expect(parseTranscriptLine(line), (at: null, text: line), reason: line);
      }
    });

    test('is what writing made', () {
      final written = timedTranscript([_at(125, 'Round trip.')]);
      expect(parseTranscriptLine(written), (
        at: const Duration(minutes: 2, seconds: 5),
        text: 'Round trip.',
      ));
    });
  });

  group('the line being played', () {
    final times = <Duration?>[
      const Duration(seconds: 2),
      null,
      const Duration(seconds: 10),
      const Duration(seconds: 30),
    ];

    test('is the last that started', () {
      expect(transcriptLineAt(times, const Duration(seconds: 1)), -1);
      expect(transcriptLineAt(times, const Duration(seconds: 2)), 0);
      expect(transcriptLineAt(times, const Duration(seconds: 12)), 2);
      expect(transcriptLineAt(times, const Duration(minutes: 5)), 3);
    });

    test('is none where no line has a time', () {
      expect(transcriptLineAt([null, null], const Duration(seconds: 9)), -1);
    });
  });

  group('kept in the note', () {
    const note = '---\ntype: audio\n---\n![](assets/a.wav)\n';

    AudioChatMessage vocal(String text) =>
        parseAudioChat(text).whereType<AudioChatMessage>().single;

    test('is a block quote of paragraphs, not of one run of lines', () {
      final written = timedTranscript([_at(2, 'First.'), _at(10, 'Second.')]);
      final kept = setClipDescription(note, vocal(note).clip, written);
      expect(
        kept,
        '---\ntype: audio\n---\n![](assets/a.wav)\n'
        '> [0:02] First.\n'
        '> \n'
        '> [0:10] Second.\n',
      );
      // The blank quote line is what keeps a Markdown reader from joining the
      // two segments into one paragraph.
      expect(vocal(kept).description, written);
    });

    test('is read from a note kept without the blank lines too', () {
      const old =
          '---\ntype: audio\n---\n![](assets/a.wav)\n'
          '> [0:02] First.\n'
          '> [0:10] Second.';
      final lines = [
        for (final line in vocal(old).description.split('\n'))
          parseTranscriptLine(line),
      ];
      expect(lines.map((line) => line.at), [
        const Duration(seconds: 2),
        const Duration(seconds: 10),
      ]);
      expect(lines.map((line) => line.text), ['First.', 'Second.']);
    });
  });
}
