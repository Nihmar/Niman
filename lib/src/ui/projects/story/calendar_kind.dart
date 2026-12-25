import 'package:flutter/widgets.dart';
import 'package:niman/src/core/settings/library_features.dart';
import 'package:niman/src/frontmatter/note_kind.dart';
import 'package:niman/src/projects/story_calendar.dart';
import 'package:niman/src/ui/projects/story/calendar_body.dart';

/// The `story-calendar` note kind (#1595): a calendar opens as a form.
final class StoryCalendarKindGui implements NoteKindGUI {
  @override
  String get type => storyCalendarNoteType;

  @override
  LibraryFeature get feature => LibraryFeature.projects;

  @override
  Widget buildBody(BuildContext context, NoteKindHost host) =>
      StoryCalendarBody(text: host.text, host: host);
}
