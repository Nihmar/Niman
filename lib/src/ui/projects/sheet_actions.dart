/// What a note's sheet does (#1591), given by whoever shows it: the note in its
/// editor, or its card on a whiteboard.
library;

import 'package:flutter/widgets.dart';
import 'package:niman/src/links/dead_links.dart';
import 'package:niman/src/projects/project_field.dart';
import 'package:niman/src/projects/story_calendar.dart';

/// The doors a sheet goes through.
@immutable
final class SheetActions {
  /// Creates the actions.
  const new({
    required this.onSet,
    required this.onRemove,
    required this.onOpenLink,
    required this.pickLink,
    required this.pickPicture,
    required this.pickFile,
    required this.findPicture,
    this.deadLinks = DeadLinks.none,
    this.calendars,
    this.onNewCalendar,
  });

  /// Writes a property: its key and its value as YAML, empty for none.
  final void Function(String key, String yaml) onSet;

  /// Takes a property out of the note.
  final void Function(String key) onRemove;

  /// Follows a link, as written.
  final void Function(BuildContext context, String link) onOpenLink;

  /// Asks for a note of the kind a field links to, or makes one, and answers
  /// the link to write; null when it was given up.
  final Future<String?> Function(BuildContext context, ProjectField field)
  pickLink;

  /// Asks for a picture and answers its path in the library; null when it was
  /// given up, and where there is no library to copy it into.
  final Future<String?> Function() pickPicture;

  /// Asks for a file, of the library or of the device, and answers the link to
  /// write; null when it was given up.
  final Future<String?> Function(BuildContext context, ProjectField field)
  pickFile;

  /// The file a picture's value names, absolute; null when there is none.
  final Future<String?> Function(String value) findPicture;

  /// The calendars the story's dates are read by (#1595); null for the real
  /// one alone.
  final ProjectCalendars? calendars;

  /// Makes a calendar for the project; null where none can be made.
  final VoidCallback? onNewCalendar;

  /// The links of the note that name nothing.
  final DeadLinks deadLinks;
}
