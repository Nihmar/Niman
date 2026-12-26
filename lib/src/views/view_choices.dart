import 'package:niman/src/projects/library_projects.dart';
import 'package:niman/src/projects/project_notes.dart';
import 'package:niman/src/projects/projects_state.dart';
import 'package:niman/src/projects/story_calendar.dart';
import 'package:niman/src/search/query/search_query.dart';
import 'package:niman/src/views/view_fields.dart';

/// The kinds of note a project has one of, or that are about it: no view is of
/// them.
const Set<String> projectOwnKinds = {
  projectNoteType,
  manuscriptNoteType,
  storyCalendarNoteType,
};

/// The query that finds every note: they were all changed after the epoch.
final SearchQuery everyNote = SearchQuery(
  text: '',
  filterGroups: [
    [
      QueryFilter(
        kind: FilterKind.modified,
        span: (start: 0, end: 0),
        from: DateTime.fromMillisecondsSinceEpoch(0),
      ),
    ],
  ],
);

/// What a `view` block of a note can be made of (#1599): the kinds of note
/// there are, and the properties they have.
final class ViewChoices {
  const new _({
    required this.inProject,
    required this.fieldKeys,
    required this.kinds,
    required this._templates,
  });

  /// Reads those of a block of the note at [notePath]: the ones of its
  /// project's type first, and what the notes of the library have. [templates]
  /// are those of the type it is written for, where it is of no project yet.
  static Future<ViewChoices> read(
    ProjectsState state,
    String notePath, {
    List<ProjectTemplate>? templates,
  }) async {
    if (!state.loaded) await state.refresh();
    final project = state.projects.of(notePath);
    final own = project == null
        ? const <ProjectTemplate>[]
        : await state.templatesOf(project);
    // The library may not have copied the type yet.
    final its = own.isEmpty && (project == null || templates != null)
        ? templates
        : own;
    final search = await state.session.searchSource;
    final named = ViewFields.ofKinds(its ?? const [], const {});
    return ViewChoices._(
      inProject: its != null,
      fieldKeys: await search?.fieldKeys() ?? const {},
      templates: its ?? const [],
      kinds: [
        if (its != null) ...[
          for (final template in its)
            if (template.type case final type?
                when !projectOwnKinds.contains(type))
              (type, named.kind(type)),
        ] else if (search != null)
          for (final (:value, count: _) in await search.tally(
            everyNote,
            'type',
          ))
            if (value != null && value.trim().isNotEmpty) (value, value),
      ],
    );
  }

  /// Whether the block is of a note of a project.
  final bool inProject;

  /// The properties the notes of the library have, lowercased.
  final Set<String> fieldKeys;

  /// The kinds of note: the `type:` of each, and what it is called.
  final List<(String type, String name)> kinds;

  final List<ProjectTemplate> _templates;

  /// What the fields are called, those of [kinds] first.
  ViewFields named(List<String> kinds) => ViewFields.ofKinds(_templates, {
    for (final kind in kinds) kind.toLowerCase(),
  });

  /// The properties a note of [kinds] can be asked for: the ones its template
  /// declares, those of every kind for none, and then the others there are.
  List<String> properties(List<String> kinds) {
    final asked = {for (final kind in kinds) kind.toLowerCase()};
    final seen = <String>{'type', 'niman'};
    return [
      for (final key in [
        for (final template in _templates)
          if (asked.isEmpty || asked.contains(template.type))
            for (final field in template.declaration.fields) field.key,
        ...fieldKeys.toList()..sort(),
      ])
        if (seen.add(key.toLowerCase())) key,
    ];
  }

  /// What a note can show, or be in the order of, without a property that says
  /// it. The last three are worked out, and only [inProject] all of them.
  List<String> get computed => [
    'title',
    'words',
    'modified',
    'created',
    'text',
    if (inProject) ...['chapter', 'scenes'],
  ];
}
