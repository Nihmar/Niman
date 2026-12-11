/// Trimming a clip of an audio note (#1478): asking which stretch to keep,
/// writing it, and making the note and the player show the result.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:niman/src/core/logging.dart';
import 'package:niman/src/core/settings/library_settings.dart' show LinkType;
import 'package:niman/src/ui/kinds/audio_chat.dart';
import 'package:niman/src/ui/kinds/audio_clip.dart';
import 'package:niman/src/ui/kinds/audio_playback.dart';
import 'package:niman/src/ui/kinds/audio_trim_dialog.dart';
import 'package:niman/src/ui/kinds/audio_trimming.dart';
import 'package:niman/src/ui/strings.dart';

/// The trim of the clips of one open audio note.
final class AudioTrimFlow {
  /// The flow over [trimming] for the note [playback] plays. [context] is the
  /// note view's, [text] its text now and [onChanged] takes the text it
  /// becomes; [absoluteOf] says where a clip's target is on disk and
  /// [relearn] reads the length and the waveform of a file again.
  const new({
    required this.trimming,
    required this.playback,
    required this.context,
    required this.text,
    required this.linkType,
    required this.onChanged,
    required this.absoluteOf,
    required this.relearn,
  });

  static const AppLogger _log = AppLogger(name: 'audio');

  /// What writes the trimmed clip.
  final AudioTrimmer trimming;

  /// The player: a clip written anew is let go of in it.
  final AudioPlayback playback;

  /// The note view's context, null once it is gone.
  final BuildContext? Function() context;

  /// The note's text.
  final String Function() text;

  /// How the library writes links.
  final LinkType linkType;

  /// Takes the note's new text.
  final ValueChanged<String> onChanged;

  /// Where a clip's target is on disk.
  final String Function(String target) absoluteOf;

  /// Reads the length and the waveform of the file at an absolute path again.
  final void Function(String absolute) relearn;

  /// Trims [clip]: asks the stretch to keep and how, then does it. A clip
  /// whose length is not known yet is not asked about.
  Future<void> run(AudioClip clip) async {
    final absolute = absoluteOf(clip.target);
    final length = playback.lengthOf(absolute);
    final ask = context();
    if (length == null || ask == null) return;
    final canReplace = await trimming.canReplace();
    final dialog = context();
    if (dialog == null || !dialog.mounted) return;
    final choice = await showAudioTrim(
      dialog,
      length: length,
      canReplace: canReplace,
      peaks: playback.peaksOf(absolute),
    );
    if (choice == null) return;
    try {
      switch (choice.how) {
        case AudioTrimKeep.copy:
          final relative = await trimming.saveCopy(
            absolute,
            choice.start,
            choice.end,
          );
          onChanged(
            insertAudioClipAfter(text(), clip, relative, linkType: linkType),
          );
        case AudioTrimKeep.replace:
          // Let go of the file before it is written over, and read it again.
          await playback.forget(absolute);
          await trimming.replace(absolute, choice.start, choice.end);
          relearn(absolute);
          _say(AppStrings.audioTrimReplaced);
      }
    } on Object catch (error) {
      _log.error('trim failed: $error');
      _say(AppStrings.audioTrimFailed);
    }
  }

  void _say(String message) {
    final view = context();
    if (view == null || !view.mounted) return;
    ScaffoldMessenger.of(view).showSnackBar(SnackBar(content: Text(message)));
  }
}
