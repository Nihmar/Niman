/// Saving a clip's transcript as a note of its own (#1477): `<audio note> -
/// Transcript.md`, beside the audio note, with the clip embedded at its top
/// and the transcript's lines under it, and a link to it in the clip's
/// description.
///
/// The note is a copy: it is not kept in step with the description, and
/// one that exists is never written over without asking.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:niman/src/core/logging.dart';
import 'package:niman/src/core/settings/library_settings.dart' show LinkType;
import 'package:niman/src/library/session.dart';
import 'package:niman/src/links/attachment_embed.dart';
import 'package:niman/src/links/rewrite.dart' show hrefFrom;
import 'package:niman/src/ui/kinds/audio_chat.dart';
import 'package:niman/src/ui/kinds/audio_clip.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:path/path.dart' as p;

/// What writes the note of a transcript into the library: the seam the flow
/// works through.
abstract interface class TranscriptNotes {
  /// Whether the library has a note at library-relative [path].
  Future<bool> exists(String path);

  /// Writes [content] as the note at [path] (library-relative), in place of
  /// the one there when [replace]; resolves to the path it was written at.
  Future<String> write(String path, String content, {required bool replace});
}

/// The notes of the open library.
final class LibraryTranscriptNotes implements TranscriptNotes {
  /// Writes through the operations [ops] gives, null when no library is
  /// open.
  const new(this.ops);

  /// The library's operations.
  final NoteOperations? Function() ops;

  NoteOperations get _ops {
    final open = ops();
    if (open == null) throw StateError('no library is open');
    return open;
  }

  @override
  Future<bool> exists(String path) async => await _ops.find(path) != null;

  @override
  Future<String> write(
    String path,
    String content, {
    required bool replace,
  }) async {
    if (replace) {
      await _ops.saveNote(path, content);
      return path;
    }
    final folder = p.posix.dirname(path);
    final made = await _ops.createNote(
      parentPath: folder == '.' ? '' : folder,
      name: p.posix.basenameWithoutExtension(path),
      content: content,
    );
    return made.path;
  }
}

/// The name of the note a clip's transcript is saved as, for the audio note
/// at library-relative [note]: `Voice - Transcript.md` beside `Voice.md`.
String transcriptNotePath(String note) {
  final folder = p.posix.dirname(note);
  final name = '${p.posix.basenameWithoutExtension(note)} - Transcript.md';
  return folder == '.' ? name : '$folder/$name';
}

/// What the note of the clip's transcript says: the clip at its top, then the
/// transcript's lines, each a paragraph of its own. [link] is the link to the
/// note the description holds, left out: the note does not link to itself.
String transcriptNoteText({
  required String embed,
  required String description,
  required String link,
}) {
  final lines = [
    for (final line in description.split('\n'))
      if (line.trim() != link) line,
  ];
  final body = lines.join('\n').trim();
  return '$embed\n\n$body\n';
}

/// The link to the transcript note at [target] from the audio note at [note],
/// both library-relative, in the library's link format.
String transcriptNoteLink(String target, String note, LinkType linkType) {
  final name = p.posix.basenameWithoutExtension(target);
  return linkType == LinkType.markdown
      ? '[$name](${hrefFrom(target, note: note)})'
      : '[[$name]]';
}

/// The transcripts of one open audio note, saved as notes.
final class AudioTranscriptNoteFlow {
  /// The flow over [notes], for the audio note at [notePath] (absolute) of
  /// the library at [libraryRoot].
  const new({
    required this.notes,
    required this.libraryRoot,
    required this.notePath,
    required this.linkType,
    required this.context,
    required this.text,
    required this.onChanged,
  });

  static const AppLogger _log = AppLogger(name: 'audio');

  /// What writes the note.
  final TranscriptNotes notes;

  /// The library's absolute path.
  final String libraryRoot;

  /// The audio note's absolute path.
  final String notePath;

  /// How the library writes links.
  final LinkType linkType;

  /// The note view's context, null once it is gone.
  final BuildContext? Function() context;

  /// The audio note's text now.
  final String Function() text;

  /// Takes the audio note's new text.
  final ValueChanged<String> onChanged;

  /// Saves the description of [clip] as a note; asks before it replaces one.
  Future<void> run(AudioClip clip, String description) async {
    final note = p.posix.joinAll(
      p.split(p.relative(notePath, from: libraryRoot)),
    );
    final target = transcriptNotePath(note);
    final link = transcriptNoteLink(target, note, linkType);
    try {
      final replace = await notes.exists(target);
      if (replace && !await _confirm(p.posix.basename(target))) return;
      final embed = attachmentEmbed(
        relativePath: clip.target,
        label: '',
        linkType: linkType,
        note: target,
      );
      final written = await notes.write(
        target,
        transcriptNoteText(embed: embed, description: description, link: link),
        replace: replace,
      );
      _say(AppStrings.pictureSaved(p.posix.basename(written)));
      // The description points at the note, once.
      if (!description.contains(link)) {
        final kept = _clipNow(clip);
        if (kept != null) {
          onChanged(
            setClipDescription(
              text(),
              kept,
              '${description.trimRight()}\n\n$link',
            ),
          );
        }
      }
    } on Object catch (error) {
      _log.error('transcript note failed: $error');
      _say(AppStrings.audioTranscriptNoteFailed);
    }
  }

  /// [clip] as the note has it now: its line may have moved while the note
  /// was written.
  AudioClip? _clipNow(AudioClip clip) {
    for (final item in parseAudioChat(text())) {
      if (item is AudioChatMessage && item.clip.target == clip.target) {
        return item.clip;
      }
    }
    return null;
  }

  Future<bool> _confirm(String name) async {
    final view = context();
    if (view == null || !view.mounted) return false;
    final replace = await showDialog<bool>(
      context: view,
      builder: (context) => AlertDialog(
        key: const Key('audio-transcript-replace'),
        content: Text(AppStrings.audioTranscriptNoteExists(name)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(AppStrings.actionCancel),
          ),
          FilledButton(
            key: const Key('audio-transcript-replace-yes'),
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(AppStrings.replaceConfirm),
          ),
        ],
      ),
    );
    return replace ?? false;
  }

  void _say(String message) {
    final view = context();
    if (view == null || !view.mounted) return;
    ScaffoldMessenger.of(view).showSnackBar(SnackBar(content: Text(message)));
  }
}
