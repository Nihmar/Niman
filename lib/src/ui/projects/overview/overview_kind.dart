import 'package:flutter/widgets.dart';
import 'package:niman/src/core/files.dart' show pathInLibrary;
import 'package:niman/src/core/settings/library_features.dart';
import 'package:niman/src/frontmatter/note_kind.dart';
import 'package:niman/src/projects/library_projects.dart' show projectNoteType;
import 'package:niman/src/ui/projects/overview/overview_body.dart';
import 'package:niman/src/ui/projects/timeline/timeline_body.dart';

/// The `project` note kind (#1593): a project note opens on its Overview, and
/// on its timeline when that is asked for (#1596).
final class ProjectKindGui implements NoteKindGUI {
  @override
  String get type => projectNoteType;

  @override
  LibraryFeature get feature => LibraryFeature.projects;

  @override
  Widget buildBody(BuildContext context, NoteKindHost host) =>
      switch (host.projects) {
        null => ProjectOverviewBody(text: host.text, host: host),
        final sheets => ValueListenableBuilder(
          valueListenable: sheets.timeline,
          builder: (context, path, _) =>
              path != null &&
                  path == pathInLibrary(host.libraryRoot, host.notePath)
              ? TimelineBody(sheets: sheets, path: path)
              : ProjectOverviewBody(text: host.text, host: host),
        ),
      };
}
