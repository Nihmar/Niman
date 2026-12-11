/// Trimming a voice clip (#1478): the stretch to keep, picked on the clip's
/// waveform, and where to keep it.
library;

import 'package:flutter/material.dart';
import 'package:niman/src/ui/kinds/audio_progress_bar.dart';
import 'package:niman/src/ui/kinds/audio_waveform.dart';
import 'package:niman/src/ui/strings.dart';

/// Where the trimmed clip goes.
enum AudioTrimKeep {
  /// As a clip of its own, beside the original.
  copy,

  /// In the original's place, under its name, with the old one in the trash.
  replace,
}

/// What the reader asked of a clip: the stretch `start` to `end` kept, put
/// `how`.
typedef AudioTrim = ({Duration start, Duration end, AudioTrimKeep how});

/// The shortest stretch a trim keeps.
const Duration minTrimmed = Duration(milliseconds: 100);

/// Asks which stretch of a clip [length] long to keep, and where to keep it;
/// null when it is not asked for. The [peaks] draw its waveform where they
/// are known. [canReplace] says the original may be replaced: the library
/// keeps a trash to put it in.
Future<AudioTrim?> showAudioTrim(
  BuildContext context, {
  required Duration length,
  required bool canReplace,
  List<double>? peaks,
}) => showDialog<AudioTrim>(
  context: context,
  builder: (context) =>
      _TrimDialog(length: length, canReplace: canReplace, peaks: peaks),
);

final class _TrimDialog extends StatefulWidget {
  const new({required this.length, required this.canReplace, this.peaks});

  final Duration length;
  final bool canReplace;
  final List<double>? peaks;

  @override
  State<_TrimDialog> createState() => _TrimDialogState();
}

final class _TrimDialogState extends State<_TrimDialog> {
  late RangeValues _kept = RangeValues(0, widget.length.inMilliseconds + 0.0);

  Duration get _start => Duration(milliseconds: _kept.start.round());
  Duration get _end => Duration(milliseconds: _kept.end.round());

  /// Whether something is cut away, and something is kept.
  bool get _cuts =>
      _end - _start >= minTrimmed && _end - _start < widget.length;

  AudioTrim _keep(AudioTrimKeep how) => (start: _start, end: _end, how: how);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final total = widget.length.inMilliseconds.toDouble();
    final peaks = widget.peaks;
    return AlertDialog(
      key: const Key('audio-trim-dialog'),
      title: Text(AppStrings.audioTrim),
      content: SizedBox(
        width: 420,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (peaks != null)
              AudioWaveform(
                key: const Key('audio-trim-waveform'),
                peaks: peaks,
                value: 0,
                active: false,
                range: (start: _kept.start / total, end: _kept.end / total),
              ),
            RangeSlider(
              key: const Key('audio-trim-range'),
              values: _kept,
              max: total,
              onChanged: (values) => setState(() => _kept = values),
            ),
            Row(
              children: [
                Text(
                  '${AppStrings.ocrPagesFrom} ${formatClipTime(_start)}',
                  key: const Key('audio-trim-from'),
                  style: theme.textTheme.bodySmall,
                ),
                const Spacer(),
                Text(
                  '${AppStrings.ocrPagesTo} ${formatClipTime(_end)}',
                  key: const Key('audio-trim-to'),
                  style: theme.textTheme.bodySmall,
                ),
              ],
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(AppStrings.actionCancel),
        ),
        if (widget.canReplace)
          TextButton(
            key: const Key('audio-trim-replace'),
            onPressed: _cuts
                ? () => Navigator.of(context).pop(_keep(AudioTrimKeep.replace))
                : null,
            child: Text(AppStrings.pictureReplace),
          ),
        FilledButton(
          key: const Key('audio-trim-copy'),
          onPressed: _cuts
              ? () => Navigator.of(context).pop(_keep(AudioTrimKeep.copy))
              : null,
          child: Text(AppStrings.pictureSaveCopy),
        ),
      ],
    );
  }
}
