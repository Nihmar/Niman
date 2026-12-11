/// A clip's description (#1477): plain text, or, where it is a timed
/// transcript, its lines each a way to the place in the clip they were said.
library;

import 'package:flutter/material.dart';
import 'package:niman/src/transcription/timed_transcript.dart';

/// The description of a clip.
///
/// A description with lines that open with a time (`[1:05] Words said.`, see
/// `timedTranscript`) is drawn a line at a time; a tap on one plays the clip
/// from it, and the line being played is marked while the clip plays. Any
/// other description is the text it was.
final class AudioDescription extends StatelessWidget {
  /// Draws [description] in [style]. [onSeekTo] plays the clip from a time;
  /// [position] is where the clip is, null when it is not the one playing.
  const new({
    required this.description,
    required this.style,
    this.onSeekTo,
    this.position,
    super.key,
  });

  /// The text.
  final String description;

  /// The text's style.
  final TextStyle? style;

  /// Plays the clip from a time; null leaves the lines as text.
  final ValueChanged<Duration>? onSeekTo;

  /// Where the clip is, while it plays.
  final Duration? position;

  @override
  Widget build(BuildContext context) {
    final seek = onSeekTo;
    final lines = [
      for (final line in description.split('\n')) parseTranscriptLine(line),
    ];
    if (seek == null || lines.every((line) => line.at == null)) {
      return Text(description, style: style);
    }
    final theme = Theme.of(context);
    final playing = position == null
        ? -1
        : transcriptLineAt([for (final line in lines) line.at], position!);
    return Column(
      key: const Key('audio-timed-description'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final (index, line) in lines.indexed)
          if (line.at case final at?)
            InkWell(
              key: Key('audio-line-$index'),
              borderRadius: BorderRadius.circular(6),
              onTap: () => seek(at),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 2, horizontal: 4),
                decoration: BoxDecoration(
                  color: index == playing
                      ? theme.colorScheme.primary.withValues(alpha: 0.14)
                      : null,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text: '${formatTranscriptTime(at)} ',
                        style: TextStyle(
                          color: theme.colorScheme.primary,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                      TextSpan(text: line.text),
                    ],
                  ),
                  style: style,
                ),
              ),
            )
          else if (line.text.trim().isNotEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 2, horizontal: 4),
              child: Text(line.text, style: style),
            ),
      ],
    );
  }
}
