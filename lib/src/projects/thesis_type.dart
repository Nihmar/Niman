/// The Thesis project type the app brings: a research whose text is a book, its
/// drafts in the order and under the chapters of a Manuscript. Templates and
/// nothing else, in the app's language.
library;

import 'package:niman/src/projects/project_sections.dart';
import 'package:niman/src/projects/projects_state.dart' show manuscriptNoteType;
import 'package:niman/src/projects/research_type.dart';
import 'package:niman/src/projects/type_template.dart';
import 'package:niman/src/ui/strings.dart';

/// The Thesis type's templates: name, without the `.md`, and text.
Map<String, String> thesisTemplates() {
  final overview = typeOverview([
    ('', 'show: progress'),
    ('', 'show: chapters'),
    ...researchBlocks(draft: sceneNoteType),
    ('', 'show: checks'),
  ]);
  return {
    AppStrings.thesisType: typeTemplate(
      type: 'project',
      keys: {'project': AppStrings.thesisType, 'goal': '', 'author': ''},
      body: '${AppStrings.researchBody}\n\n$overview',
    ),
    AppStrings.novelManuscript: typeTemplate(
      type: manuscriptNoteType,
      folder: '',
      filename: AppStrings.novelManuscript,
    ),
    ...researchNotes(draft: sceneNoteType),
  };
}
