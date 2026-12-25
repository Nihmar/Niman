import 'package:flutter/widgets.dart';
import 'package:niman/src/core/settings/library_features.dart';
import 'package:niman/src/frontmatter/note_kind.dart';
import 'package:niman/src/projects/library_projects.dart' show projectNoteType;
import 'package:niman/src/ui/projects/overview/overview_body.dart';

/// The `project` note kind (#1593): a project note opens on its Overview.
final class ProjectKindGui implements NoteKindGUI {
  @override
  String get type => projectNoteType;

  @override
  LibraryFeature get feature => LibraryFeature.projects;

  @override
  Widget buildBody(BuildContext context, NoteKindHost host) =>
      ProjectOverviewBody(text: host.text, host: host);
}
