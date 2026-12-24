import 'package:flutter/widgets.dart';
import 'package:niman/src/core/settings/library_features.dart';
import 'package:niman/src/frontmatter/note_kind.dart';
import 'package:niman/src/projects/projects_state.dart' show manuscriptNoteType;
import 'package:niman/src/ui/projects/manuscript/manuscript_body.dart';

/// The `manuscript` note kind (#1592): the chapters and the scenes of a book,
/// in columns and as a list.
final class ManuscriptKindGui implements NoteKindGUI {
  @override
  String get type => manuscriptNoteType;

  @override
  LibraryFeature get feature => LibraryFeature.projects;

  @override
  Widget buildBody(BuildContext context, NoteKindHost host) =>
      ManuscriptBody(text: host.text, host: host);
}
