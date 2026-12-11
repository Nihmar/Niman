import 'package:flutter/material.dart';
import 'package:niman/src/ui/kinds/audio_clip_menu.dart';
import 'package:niman/src/ui/kinds/audio_description.dart';
import 'package:niman/src/ui/kinds/audio_progress_bar.dart';
import 'package:niman/src/ui/kinds/audio_waveform.dart';
import 'package:niman/src/ui/strings.dart';

/// A voice clip on the left of the chat: its title, a round play/pause
/// button with the progress track and times, its description, and the
/// progress of its transcription while one runs.
///
/// The per-clip actions (transcribe, title, description, copy, rename,
/// delete) live in the ⋮ menu ([AudioClipMenu]), which a long press or a
/// right click also opens, so the bubble
/// itself carries only what is read and played. Keys end with [suffix]:
/// `audio-play-0`, `audio-menu-0`, `audio-delete-0`, …
class AudioClipBubble extends StatefulWidget {
  /// Creates the bubble.
  const new({
    required this.suffix,
    required this.title,
    required this.fallbackTitle,
    required this.description,
    required this.fileName,
    required this.active,
    required this.playing,
    required this.position,
    required this.length,
    required this.onPlay,
    required this.onSeek,
    required this.speed,
    required this.onSpeed,
    required this.onEditTitle,
    required this.onEditDescription,
    required this.onDelete,
    this.onSeekTo,
    this.peaks,
    this.onCopy,
    this.onRename,
    this.onTranscribe,
    this.transcribeHint,
    this.onTrim,
    this.trimHint,
    this.onTranscriptNote,
    this.transcription,
    super.key,
  });

  /// The key suffix naming this clip among the note's clips.
  final String suffix;

  /// The clip title (may be empty).
  final String title;

  /// What stands in for an empty [title] (`Recording 2`).
  final String fallbackTitle;

  /// The clip description (may be empty).
  final String description;

  /// The audio file name, shown atop the menu.
  final String fileName;

  /// Whether the clip is loaded in the player (playing or paused).
  final bool active;

  /// Whether the clip is playing right now.
  final bool playing;

  /// The playback position (meaningful while [active]).
  final Duration position;

  /// The clip length, when known.
  final Duration? length;

  /// Plays, pauses or resumes the clip.
  final VoidCallback onPlay;

  /// Seeks the loaded clip to a fraction of its length.
  final ValueChanged<double> onSeek;

  /// How fast clips play (#1478), shown on a chip that [onSpeed] changes.
  final double speed;

  /// Goes to the next speed.
  final VoidCallback onSpeed;

  /// The clip's loudness along its length, drawn as its waveform; null where
  /// it is not known, and the plain track is drawn.
  final List<double>? peaks;

  /// Plays the clip from a time: a line of a timed transcript (#1477) was
  /// tapped. Null leaves the lines as text.
  final ValueChanged<Duration>? onSeekTo;

  /// Opens the title editor.
  final VoidCallback onEditTitle;

  /// Opens the description editor.
  final VoidCallback onEditDescription;

  /// Copies the clip's description; see [AudioClipMenu.onCopy].
  final VoidCallback? onCopy;

  /// Deletes the clip from the note.
  final VoidCallback onDelete;

  /// Renames the audio file; null hides the action.
  final VoidCallback? onRename;

  /// Transcribes the clip; see [AudioClipMenu.onTranscribe].
  final VoidCallback? onTranscribe;

  /// The line under "Transcribe"; null hides the action.
  final String? transcribeHint;

  /// Trims the clip (#1478); null leaves the entry off.
  final VoidCallback? onTrim;

  /// Why it cannot be, under the entry.
  final String? trimHint;

  /// Saves the description as a note (#1477); null leaves the entry off.
  final VoidCallback? onTranscriptNote;

  /// The transcription's progress strip, while one is on its way.
  final Widget? transcription;

  @override
  State<AudioClipBubble> createState() => _AudioClipBubbleState();
}

class _AudioClipBubbleState extends State<AudioClipBubble> {
  final GlobalKey<AudioClipMenuState> _menu = GlobalKey();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final length = widget.length;
    final hasTitle = widget.title.trim().isNotEmpty;
    final progress = widget.active && length != null && length > Duration.zero
        ? widget.position.inMicroseconds / length.inMicroseconds
        : 0.0;
    final timeStyle = theme.textTheme.bodySmall?.copyWith(
      color: colorScheme.onSurfaceVariant,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = (constraints.maxWidth * 0.85).clamp(0.0, 380.0);
        return Align(
          alignment: Alignment.centerLeft,
          child: GestureDetector(
            onLongPress: () => _menu.currentState?.show(),
            onSecondaryTap: () => _menu.currentState?.show(),
            child: Container(
              width: width,
              margin: const EdgeInsets.symmetric(vertical: 4),
              padding: const EdgeInsets.fromLTRB(12, 6, 4, 12),
              decoration: BoxDecoration(
                color: colorScheme.surfaceContainerHigh,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(18),
                  topRight: Radius.circular(18),
                  bottomRight: Radius.circular(18),
                  bottomLeft: Radius.circular(6),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          hasTitle ? widget.title : widget.fallbackTitle,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: hasTitle
                              ? theme.textTheme.titleSmall
                              : theme.textTheme.titleSmall?.copyWith(
                                  color: colorScheme.onSurfaceVariant,
                                  fontWeight: FontWeight.w400,
                                ),
                        ),
                      ),
                      AudioClipMenu(
                        key: _menu,
                        suffix: widget.suffix,
                        fileName: widget.fileName,
                        onEditTitle: widget.onEditTitle,
                        onEditDescription: widget.onEditDescription,
                        onCopy: widget.onCopy,
                        onDelete: widget.onDelete,
                        onRename: widget.onRename,
                        onTranscribe: widget.onTranscribe,
                        transcribeHint: widget.transcribeHint,
                        onTrim: widget.onTrim,
                        trimHint: widget.trimHint,
                        onTranscriptNote: widget.onTranscriptNote,
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Padding(
                    padding: const EdgeInsets.only(right: 12),
                    child: Row(
                      children: [
                        IconButton.filled(
                          key: ValueKey('audio-play-${widget.suffix}'),
                          iconSize: 26,
                          style: IconButton.styleFrom(
                            fixedSize: const Size(44, 44),
                            minimumSize: const Size(44, 44),
                          ),
                          tooltip: widget.playing
                              ? AppStrings.audioPause
                              : AppStrings.audioPlay,
                          onPressed: widget.onPlay,
                          icon: AnimatedSwitcher(
                            duration: const Duration(milliseconds: 150),
                            child: Icon(
                              widget.playing ? Icons.pause : Icons.play_arrow,
                              key: ValueKey(widget.playing),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (widget.peaks case final peaks?)
                                AudioWaveform(
                                  key: ValueKey(
                                    'audio-progress-${widget.suffix}',
                                  ),
                                  peaks: peaks,
                                  value: progress,
                                  active: widget.active,
                                  onSeek: widget.active && length != null
                                      ? widget.onSeek
                                      : null,
                                )
                              else
                                AudioProgressBar(
                                  key: ValueKey(
                                    'audio-progress-${widget.suffix}',
                                  ),
                                  value: progress,
                                  active: widget.active,
                                  onSeek: widget.active && length != null
                                      ? widget.onSeek
                                      : null,
                                ),
                              Row(
                                children: [
                                  Text(
                                    formatClipTime(
                                      widget.active
                                          ? widget.position
                                          : Duration.zero,
                                    ),
                                    style: timeStyle,
                                  ),
                                  const Spacer(),
                                  _SpeedChip(
                                    suffix: widget.suffix,
                                    speed: widget.speed,
                                    onTap: widget.onSpeed,
                                  ),
                                  const Spacer(),
                                  Text(
                                    length == null
                                        ? '--:--'
                                        : formatClipTime(length),
                                    key: ValueKey(
                                      'audio-length-${widget.suffix}',
                                    ),
                                    style: timeStyle,
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (widget.description.trim().isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(0, 8, 12, 0),
                      child: AudioDescription(
                        description: widget.description,
                        style: theme.textTheme.bodyMedium,
                        onSeekTo: widget.onSeekTo,
                        position: widget.active ? widget.position : null,
                      ),
                    ),
                  ?widget.transcription,
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

/// The speed clips play at, as a chip that goes to the next one (#1478).
final class _SpeedChip extends StatelessWidget {
  const new({required this.suffix, required this.speed, required this.onTap});

  final String suffix;
  final double speed;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Tooltip(
      message: AppStrings.audioSpeed,
      child: InkWell(
        key: ValueKey('audio-speed-$suffix'),
        borderRadius: BorderRadius.circular(8),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
          child: Text(
            '${_trim(speed)}\u00D7',
            style: theme.textTheme.labelSmall?.copyWith(
              color: speed == 1
                  ? theme.colorScheme.onSurfaceVariant
                  : theme.colorScheme.primary,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ),
      ),
    );
  }

  /// 1.25, 1.5, 2, 0.5: no trailing zero.
  static String _trim(double speed) =>
      speed == speed.roundToDouble() ? '${speed.toInt()}' : '$speed';
}
