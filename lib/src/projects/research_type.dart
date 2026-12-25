/// The Research project type the app brings (#1604), for a study or an inquiry:
/// templates and nothing else, in the app's language. Its Overview is the text
/// of its project note.
library;

import 'package:niman/src/projects/type_template.dart';
import 'package:niman/src/ui/strings.dart';

/// The Research type's templates: name, without the `.md`, and text.
Map<String, String> researchTemplates() => {
  AppStrings.researchType: typeTemplate(
    type: 'project',
    keys: {'project': AppStrings.researchType},
    body: '${AppStrings.researchBody}\n\n${typeOverview(researchBlocks())}',
  ),
  ...researchNotes(),
};

/// The templates of the notes of a research, its drafts of `type:` [draft]: a
/// thesis has them too.
Map<String, String> researchNotes({String draft = 'draft'}) {
  final questions = (
    'questions',
    AppStrings.researchQuestions,
    'links: question',
  );
  return {
    AppStrings.flashcardsQuestion: typeTemplate(
      type: 'question',
      folder: AppStrings.researchQuestions,
      fields: [
        typeStatus([
          AppStrings.researchOpen,
          AppStrings.researchPartly,
          AppStrings.researchSettled,
        ]),
        (('answer', AppStrings.researchAnswer, null), 'list'),
      ],
      keys: {'status': AppStrings.researchOpen},
    ),
    AppStrings.researchSource: typeTemplate(
      type: 'source',
      folder: AppStrings.researchSources,
      fields: [
        (('author', AppStrings.shelfAuthor, null), 'list'),
        (('year', AppStrings.epubDetailsYear, 'type: number'), 'list'),
        (('file', AppStrings.whiteboardKindFile, 'type: file'), null),
        (questions, null),
        (('against', AppStrings.researchAgainst, 'links: question'), null),
        typeStatus([
          AppStrings.researchToRead,
          AppStrings.shelfReading,
          AppStrings.researchRead,
        ]),
      ],
      keys: {'status': AppStrings.researchToRead},
    ),
    AppStrings.researchExperiment: typeTemplate(
      type: 'experiment',
      folder: AppStrings.researchExperiments,
      fields: [
        (
          ('when', AppStrings.researchStart, 'type: date'),
          '[timeline, whiteboard]',
        ),
        (('until', AppStrings.researchEnd, 'type: date'), null),
        (questions, 'list'),
        typeStatus([
          AppStrings.researchToPrepare,
          AppStrings.kanbanColumnDoing,
          AppStrings.researchConcluded,
        ]),
        (('result', AppStrings.researchResult, null), 'list'),
      ],
      keys: {'status': AppStrings.researchToPrepare},
      body: typeSections([
        AppStrings.researchMethod,
        AppStrings.researchObservations,
      ]),
    ),
    AppStrings.researchDraft: typeTemplate(
      type: draft,
      folder: AppStrings.researchDrafts,
      fields: [
        (('due', AppStrings.courseDue, 'type: date'), '[timeline, whiteboard]'),
        (questions, null),
        (('sources', AppStrings.researchCited, 'links: source'), null),
        typeStatus([
          AppStrings.researchToWrite,
          AppStrings.researchWriting,
          AppStrings.researchRevising,
          AppStrings.researchFinished,
        ]),
      ],
      keys: {'status': AppStrings.researchToWrite},
    ),
  };
}

/// What the Overview asks, each under its title, with drafts of `type:`
/// [draft].
List<(String title, String lines)> researchBlocks({String draft = 'draft'}) => [
  (
    AppStrings.researchQuestions,
    'find: type:question\nfields: title, status, answer\nsort: title',
  ),
  (
    AppStrings.researchUnderWay,
    'find: type:experiment status:"${AppStrings.kanbanColumnDoing}"\n'
        'fields: title, when, questions\nsort: when',
  ),
  (
    AppStrings.researchDrafts,
    'find: type:$draft\nfields: title, words, due, status\nsort: due',
  ),
  (
    AppStrings.researchSources,
    'find: type:source\nshow: counts\ngroup: status',
  ),
  (
    AppStrings.researchOpposing,
    'find: type:source against =\nfields: title, author, against\n'
        'sort: title',
  ),
  (
    AppStrings.researchUnasked,
    'find: type:experiment -questions =\nfields: title, status',
  ),
];
