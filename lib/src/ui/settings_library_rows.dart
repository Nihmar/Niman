import 'package:flutter/material.dart';
import 'package:niman/src/library/session.dart';
import 'package:niman/src/ui/settings_area.dart';
import 'package:niman/src/ui/settings_keys.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:niman/src/ui/switch_library_screen.dart';
import 'package:niman/src/ui/unsaved_notes.dart';

/// The end of the settings list: *Switch library* and *Close library*, which
/// are no settings and open no page of them, under a line that sets them
/// apart from the areas. Where the rail is, its library window does both
/// (#203) and the list ends without them.
final class SettingsLibraryRows extends StatelessWidget {
  /// Creates the rows for [controller]'s library session.
  const new({
    required this.controller,
    this.unsaved,
    this.onClosed,
    this.compact = false,
    super.key,
  });

  /// The session the rows act on.
  final LibrarySession controller;

  /// The open notes, saved before the library leaves (#351): the switch
  /// screen writes them before it switches. Null where none is wired.
  final UnsavedTracker? unsaved;

  /// Fired when the library closes or switches; the shell leaves the
  /// settings behind with it.
  final VoidCallback? onClosed;

  /// Whether the rows sit in the desktop's narrow left column (#172),
  /// sized like the areas above them rather than like a phone's list.
  final bool compact;

  /// Closes the library the one way out of a library does (#493): the open
  /// notes are written and awaited first, and a note that will not save
  /// keeps the library open and says why.
  Future<void> _closeLibrary(BuildContext context) async {
    final failed = await saveBeforeLeaving(unsaved);
    if (failed != null) {
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(AppStrings.closeSaveFailed)));
      }
      return;
    }
    await controller.close();
    onClosed?.call();
  }

  /// Opens the known-library list and switches to whatever is picked
  /// (T-ML-06).
  ///
  /// The switch tears down the shell these rows are part of, so `onClosed`
  /// is the same exit "Close library" takes.
  Future<void> _switchLibrary(BuildContext context) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (context) => SwitchLibraryScreen(
          controller: controller,
          unsaved: unsaved,
          onSwitched: () {
            Navigator.of(context).pop();
            onClosed?.call();
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final density = compact ? VisualDensity.compact : null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Divider(height: 24, indent: 16, endIndent: 16),
        // Above "Close library" on purpose: switching is the common move and
        // closing is the way out of every library at once.
        HighlightRow(
          key: SettingsKeys.switchLibrary,
          child: ListTile(
            dense: compact,
            visualDensity: density,
            leading: const Icon(Icons.swap_horiz_outlined),
            title: Text(AppStrings.switchLibraryTitle),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => _switchLibrary(context),
          ),
        ),
        HighlightRow(
          key: SettingsKeys.closeLibrary,
          child: ListTile(
            dense: compact,
            visualDensity: density,
            leading: const Icon(Icons.link_off_outlined),
            title: Text(AppStrings.closeLibraryTitle),
            onTap: () => _closeLibrary(context),
          ),
        ),
      ],
    );
  }
}
