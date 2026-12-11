/// A transcript with the times whisper gave its segments (#1477): one line a
/// segment, each opening with the time it starts at, `[1:05] Words said.`,
/// the lines a blank line apart: the description is a block quote of a
/// Markdown note, and lines one under the other would be read as one
/// paragraph by the read view, an export or another editor. A transcript
/// kept without the blank lines reads the same here ([parseTranscriptLine]
/// takes a line at a time).
///
/// The times are in the text, so they are kept where the transcript is (the
/// clip's description), synced and exported with it, and read by anything
/// that reads Markdown. A line that opens with one is what the audio note
/// turns into a way to the place in the clip.
library;

import 'package:flutter/foundation.dart';

/// A stretch of speech: where it starts and ends in the clip, and what was
/// said.
@immutable
final class TranscriptSegment {
  /// The words said in [from] to [to].
  const new({required this.from, required this.to, required this.text});

  /// Where it starts in the clip.
  final Duration from;

  /// Where it ends.
  final Duration to;

  /// What was said.
  final String text;

  @override
  bool operator ==(Object other) =>
      other is TranscriptSegment &&
      other.from == from &&
      other.to == to &&
      other.text == text;

  @override
  int get hashCode => Object.hash(from, to, text);
}

/// What a transcription gave: the text, and the segments it is made of when
/// the engine said where each begins.
@immutable
final class TranscriptResult {
  /// A result of [text], with its [segments] when there are any.
  const new(this.text, [this.segments = const []]);

  /// The text, as the engine wrote it.
  final String text;

  /// The speech in segments, in the order of the clip; empty when the engine
  /// gave none.
  final List<TranscriptSegment> segments;
}

/// [time] as `m:ss`, or `h:mm:ss` from the first hour: the form a line is
/// stamped with.
String formatTranscriptTime(Duration time) {
  final seconds = time.inSeconds < 0 ? 0 : time.inSeconds;
  final hours = seconds ~/ 3600;
  final minutes = (seconds % 3600) ~/ 60;
  final rest = (seconds % 60).toString().padLeft(2, '0');
  return hours > 0
      ? '$hours:${minutes.toString().padLeft(2, '0')}:$rest'
      : '$minutes:$rest';
}

/// The lines of [segments], a blank line apart: each stamped with where it
/// starts, its text cleaned of bracketed non-speech markers (`[Music]`) and
/// of the whitespace whisper puts round it; a segment left with nothing is
/// left out. Empty when none has anything.
String timedTranscript(Iterable<TranscriptSegment> segments) {
  final lines = <String>[];
  for (final segment in segments) {
    final text = segment.text
        .replaceAll(_marker, ' ')
        .replaceAll(_whitespace, ' ')
        .trim();
    if (text.isEmpty) continue;
    lines.add('[${formatTranscriptTime(segment.from)}] $text');
  }
  return lines.join('\n\n');
}

/// A line of a transcript read back: the time it is stamped with, null for a
/// line that has none, and the words.
typedef TranscriptLine = ({Duration? at, String text});

/// [line] read as a transcript's line (see [timedTranscript]); a line with no
/// stamp is all text.
TranscriptLine parseTranscriptLine(String line) {
  final match = _stamp.firstMatch(line);
  if (match == null) return (at: null, text: line);
  final hours = int.tryParse(match[1] ?? '0') ?? 0;
  final minutes = int.parse(match[2]!);
  final seconds = int.parse(match[3]!);
  return (
    at: Duration(hours: hours, minutes: minutes, seconds: seconds),
    text: line.substring(match.end),
  );
}

/// The index of the line of [times] the clip is playing at [position]: the
/// last one that starts at or before it; -1 before the first. [times] has a
/// null for a line with no stamp, which is never the one playing.
int transcriptLineAt(List<Duration?> times, Duration position) {
  var at = -1;
  Duration? latest;
  for (final (index, time) in times.indexed) {
    if (time == null || time > position) continue;
    if (latest == null || time >= latest) {
      latest = time;
      at = index;
    }
  }
  return at;
}

final RegExp _marker = RegExp(r'\[[^\]]*\]');
final RegExp _whitespace = RegExp(r'\s+');

/// `[1:05]` or `[1:02:05]`, then a space, at a line's start.
final RegExp _stamp = RegExp(r'^\[(?:(\d{1,3}):)?(\d{1,2}):(\d{2})\] ?');
