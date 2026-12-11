import 'package:flutter/material.dart';
import 'package:niman/src/ui/menu_row.dart';
import 'package:niman/src/ui/pointer_menu.dart';
import 'package:niman/src/ui/strings.dart';

/// What the menu of a clip bubble can do.
enum _ClipAction {
  transcribe,
  transcriptNote,
  trim,
  title,
  description,
  copy,
  rename,
  delete,
}

/// The ⋮ menu of a clip bubble: transcribe, title, description, copy,
/// rename, delete, under the file name.
///
/// [AudioClipMenuState.show] opens it from elsewhere (the bubble's long
/// press and right click). Item keys end with [suffix]: `audio-title-0`,
/// `audio-transcribe-0`, …
final class AudioClipMenu extends StatefulWidget {
  /// Creates the menu of the clip [fileName].
  const new({
    required this.suffix,
    required this.fileName,
    required this.onEditTitle,
    required this.onEditDescription,
    required this.onDelete,
    this.onCopy,
    this.onRename,
    this.onTranscribe,
    this.transcribeHint,
    this.onTrim,
    this.trimHint,
    this.onTranscriptNote,
    super.key,
  });

  /// The key suffix naming this clip among the note's clips.
  final String suffix;

  /// The audio file name, shown atop the menu.
  final String fileName;

  /// Opens the title editor.
  final VoidCallback onEditTitle;

  /// Opens the description editor.
  final VoidCallback onEditDescription;

  /// Copies the clip's description (#839); null hides the action when
  /// there is nothing to copy.
  final VoidCallback? onCopy;

  /// Deletes the clip from the note.
  final VoidCallback onDelete;

  /// Renames the audio file; null hides the action.
  final VoidCallback? onRename;

  /// Transcribes the clip; null greys the action out when
  /// [transcribeHint] is set.
  final VoidCallback? onTranscribe;

  /// The line under "Transcribe" (model and language, or why it cannot);
  /// null hides the action.
  final String? transcribeHint;

  /// Trims the clip (#1478); null leaves the entry off, with `trimHint` to
  /// say why.
  final VoidCallback? onTrim;

  /// Why the clip cannot be trimmed, shown under the entry; with neither
  /// this nor [onTrim] there is no entry (the clip is outside a library).
  final String? trimHint;

  /// Saves the description as a note (#1477); null leaves the entry off.
  final VoidCallback? onTranscriptNote;

  @override
  State<AudioClipMenu> createState() => AudioClipMenuState();
}

/// The state behind [AudioClipMenu], which can open it.
final class AudioClipMenuState extends State<AudioClipMenu> {
  final GlobalKey<PopupMenuButtonState<_ClipAction>> _button = GlobalKey();

  /// Opens the menu.
  void show() => _button.currentState?.showButtonMenu();

  void _run(_ClipAction action) {
    switch (action) {
      case _ClipAction.transcribe:
        widget.onTranscribe?.call();
      case _ClipAction.transcriptNote:
        widget.onTranscriptNote?.call();
      case _ClipAction.trim:
        widget.onTrim?.call();
      case _ClipAction.title:
        widget.onEditTitle();
      case _ClipAction.description:
        widget.onEditDescription();
      case _ClipAction.copy:
        widget.onCopy?.call();
      case _ClipAction.rename:
        widget.onRename?.call();
      case _ClipAction.delete:
        widget.onDelete();
    }
  }

  PopupMenuItem<_ClipAction> _item(
    BuildContext context,
    _ClipAction action,
    String key,
    IconData icon,
    String label, {
    Color? color,
    String? subtitle,
    bool enabled = true,
  }) {
    return menuItem<_ClipAction>(
      context,
      key: ValueKey('audio-$key-${widget.suffix}'),
      value: action,
      enabled: enabled,
      child: MenuRow(
        icon: icon,
        label: label,
        subtitle: subtitle,
        color: color,
      ),
    );
  }

  List<PopupMenuEntry<_ClipAction>> _items(BuildContext context) {
    final theme = Theme.of(context);
    final hint = widget.transcribeHint;
    return [
      menuItem<_ClipAction>(
        context,
        enabled: false,
        height: 32,
        child: Text(
          widget.fileName,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ),
      menuDivider(context),
      if (hint != null)
        _item(
          context,
          _ClipAction.transcribe,
          'transcribe',
          Icons.subtitles_outlined,
          AppStrings.audioTranscribe,
          subtitle: hint,
          enabled: widget.onTranscribe != null,
        ),
      if (widget.onTranscriptNote != null)
        _item(
          context,
          _ClipAction.transcriptNote,
          'transcript-note',
          Icons.note_add_outlined,
          AppStrings.audioTranscriptNote,
        ),
      if (widget.onTrim != null || widget.trimHint != null)
        _item(
          context,
          _ClipAction.trim,
          'trim',
          Icons.content_cut,
          AppStrings.audioTrim,
          subtitle: widget.trimHint,
          enabled: widget.onTrim != null,
        ),
      _item(
        context,
        _ClipAction.title,
        'title',
        Icons.title,
        AppStrings.audioEditTitle,
      ),
      _item(
        context,
        _ClipAction.description,
        'description',
        Icons.notes,
        AppStrings.audioEditDescription,
      ),
      if (widget.onCopy != null)
        _item(
          context,
          _ClipAction.copy,
          'copy',
          Icons.copy_outlined,
          AppStrings.audioCopyDescription,
        ),
      if (widget.onRename != null)
        _item(
          context,
          _ClipAction.rename,
          'rename',
          Icons.drive_file_rename_outline,
          AppStrings.audioRename,
        ),
      _item(
        context,
        _ClipAction.delete,
        'delete',
        Icons.delete_outline,
        AppStrings.audioDelete,
        color: theme.colorScheme.error,
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<_ClipAction>(
      key: _button,
      tooltip: AppStrings.audioMoreActions,
      icon: Icon(
        Icons.more_vert,
        size: 20,
        color: Theme.of(context).colorScheme.onSurfaceVariant,
        key: ValueKey('audio-menu-${widget.suffix}'),
      ),
      style: IconButton.styleFrom(
        minimumSize: const Size(36, 36),
        padding: EdgeInsets.zero,
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
      onSelected: _run,
      itemBuilder: _items,
    );
  }
}
