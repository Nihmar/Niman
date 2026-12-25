/// Asks the index what a `view` block asks (#1599).
library;

import 'dart:async';

import 'package:niman/src/core/logging.dart';
import 'package:niman/src/export/picture_mime.dart' show pictureExtension;
import 'package:niman/src/frontmatter/typed_note.dart';
import 'package:niman/src/links/parser.dart';
import 'package:niman/src/links/property_links.dart' show wholeLinkOf;
import 'package:niman/src/projects/library_projects.dart';
import 'package:niman/src/projects/project_field.dart';
import 'package:niman/src/projects/project_notes.dart';
import 'package:niman/src/projects/project_overview.dart';
import 'package:niman/src/projects/projects_state.dart';
import 'package:niman/src/projects/story_calendar.dart';
import 'package:niman/src/projects/timeline.dart';
import 'package:niman/src/search/query/query_parser.dart';
import 'package:niman/src/search/query/search_query.dart';
import 'package:niman/src/ui/projects/story/story_text.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:niman/src/views/view_answer.dart';
import 'package:niman/src/views/view_block.dart';
import 'package:niman/src/views/view_grouping.dart';
import 'package:path/path.dart' as p;

/// The answers to the `view` blocks of a library.
///
/// A block reads the notes it shows and no others, so the last answers are
/// kept: a block scrolled back to, or a note opened again, is drawn at once and
/// asked again behind it.
final class ViewReader {
  /// Asks the library of [state], whose projects say where a block looks and
  /// what its fields are called.
  new(this.state);

  /// The projects.
  final ProjectsState state;

  /// The answers kept, the oldest first.
  final Map<String, ViewAnswer> _kept = {};
  static const int _most = 60;

  /// The last answer to the block [source] of the note at [notePath], or null.
  ViewAnswer? last(String notePath, String source) =>
      _kept['$notePath\n$source'];

  /// The answer to the block [source] of the note at [notePath], both as they
  /// are now; null while there is no library to ask.
  Future<ViewAnswer?> read(String notePath, String source) async {
    final block = ViewBlock.parse(source);
    if (block.errors.isNotEmpty) return null;
    try {
      final answer = await _ask(notePath, block);
      if (answer == null) return null;
      final key = '$notePath\n$source';
      _kept
        ..remove(key)
        ..[key] = answer;
      if (_kept.length > _most) _kept.remove(_kept.keys.first);
      return answer;
    } on Object catch (error) {
      const AppLogger(name: 'views').warning('view not read: $error');
      return null;
    }
  }

  Future<ViewAnswer?> _ask(String notePath, ViewBlock block) async {
    final search = await state.session.searchSource;
    final fields = await state.session.fieldSource;
    if (search == null || fields == null) return null;
    if (!state.loaded) await state.refresh();
    final place = block.place?.toLowerCase();
    final project = place == null || place == 'project'
        ? state.projects.of(notePath)
        : null;
    if (block.show.ofProject) {
      return await _ofProject(
        block,
        project ??
            (block.place == null || place == 'library'
                ? null
                : state.projects.of(_folder(block.place!))),
      );
    }
    // The names of the fields are those of the project the note is in,
    // wherever the block looks.
    final names = project ?? state.projects.of(notePath);
    final templates = names == null
        ? const <ProjectTemplate>[]
        : await state.templatesOf(names);
    final keys = await search.fieldKeys();
    final typed = parseQuery(block.find, fieldKeys: keys);
    final known = _Fields(templates, typed);
    final sort = _computed(block.sort?.replaceFirst('-', ''), known);
    final query = SearchQuery(
      text: typed.text,
      branches: typed.branches,
      excluded: typed.excluded,
      filterGroups: [
        ...typed.filterGroups,
        for (final filter in await _where(block, project)) [filter],
      ],
      sort: switch (block.sort) {
        null => typed.sort,
        _ when sort != null => null,
        final by => QuerySort(
          by.replaceFirst('-', '').toLowerCase(),
          down: by.startsWith('-'),
          span: _nowhere,
        ),
      },
    );
    final about = _about(typed, known);
    final group = block.group?.toLowerCase();
    if (block.show == ViewShow.counts) {
      return ViewAnswer(
        block: block,
        about: [...about, known.label(block.group!)],
        choices: known.choicesOf(group!),
        counts: await search.tally(query, group, limit: block.limit),
      );
    }
    // ponytail: an order the index does not have is made here, of the first
    // thousand found; a column of the index if a project ever has more.
    final hits = await search.search(
      query,
      id: null,
      limit: sort == null ? block.limit + 1 : 1000,
    );
    var notes = await fields.notesOf(
      [
        for (final hit in sort == null ? hits.take(block.limit) : hits)
          hit.noteId,
      ],
      {for (final name in block.fields) name.toLowerCase(), ?group},
    );
    if (sort != null) {
      notes = (await _inOrder(
        notes,
        sort,
        down: block.sort!.startsWith('-'),
      )).take(block.limit).toList();
    }
    final asked = {for (final name in block.fields) ?_computed(name, known)};
    final computed = {
      for (final (at, values) in (await Future.wait([
        for (final note in notes) _valuesOf(note, asked),
      ])).indexed)
        notes[at].path: values,
    };
    final calendars = names == null ? null : await state.calendarsOf(names);
    return ViewAnswer(
      block: block,
      about: about,
      labels: [for (final name in block.fields) known.label(name)],
      choices: group == null ? const [] : known.choicesOf(group),
      more: hits.length > block.limit,
      rows: [
        for (final note in notes)
          ViewRow(
            path: note.path,
            title: note.name,
            modified: note.row.modified,
            cells: [
              for (final name in block.fields)
                switch (computed[note.path]?[name.toLowerCase()]) {
                  final text? => ViewCell(text),
                  null => _cell(note, name.toLowerCase(), known, calendars),
                },
            ],
            groups: note.fields[group] ?? const [],
          ),
      ],
    );
  }

  /// The projects being read: the blocks of one note ask for the same.
  final Map<String, Future<ProjectOverview>> _reading = {};

  /// The answer to a [block] that shows [project] and asks nothing.
  Future<ViewAnswer> _ofProject(ViewBlock block, Project? project) async {
    final about = [
      switch (block.show) {
        ViewShow.progress => AppStrings.manuscriptWords,
        ViewShow.projects => AppStrings.featureNameProjects,
        ViewShow.chapters => AppStrings.shelfSortChapters,
        ViewShow.timeline => AppStrings.timelineTitle,
        _ => AppStrings.overviewChecks,
      },
    ];
    if (project == null) return ViewAnswer(block: block, about: about);
    final ProjectOverview overview;
    try {
      overview = await (_reading[project.notePath] ??= readProjectOverview(
        state,
        project,
      ));
    } finally {
      unawaited(_reading.remove(project.notePath));
    }
    if (block.show != ViewShow.timeline) {
      return ViewAnswer(block: block, about: about, overview: overview);
    }
    final timeline = await readTimeline(state, project);
    final calendar = timeline.calendars.main;
    return ViewAnswer(
      block: block,
      about: about,
      labels: [AppStrings.novelWhen, AppStrings.shelfSortTitle],
      overview: overview,
      more: timeline.dated.length > block.limit,
      rows: [
        for (final item in timeline.dated.take(block.limit))
          ViewRow(
            path: item.note.path,
            title: item.note.name,
            modified: item.note.row.modified,
            cells: [
              ViewCell(storyDateText(calendar, item.date!)),
              ViewCell(item.title),
            ],
          ),
      ],
    );
  }

  /// [name], lowercased, when it is one of the fields no note writes: where a
  /// scene is in the book, how many scenes name a note, and the first line of
  /// its text. Null for any other, and for one the type has a field called so.
  static String? _computed(String? name, _Fields known) {
    final key = name?.toLowerCase();
    return const {'chapter', 'scenes', 'text'}.contains(key) &&
            known.of(key!) == null
        ? key
        : null;
  }

  Future<Map<String, String>> _valuesOf(
    TypedNote note,
    Set<String> keys,
  ) async {
    if (keys.isEmpty) return const {};
    final project = state.projects.of(note.path);
    return {
      if (keys.contains('text'))
        'text': await firstLineOf(state.session, note.path),
      if (project != null && keys.contains('chapter'))
        'chapter': switch ((await state.placesOf(project))[note.path]) {
          (:final chapter, :final number) => '$chapter · $number',
          null => '',
        },
      if (project != null && keys.contains('scenes'))
        'scenes':
            '${(await state.scenesByNoteOf(project))[note.path]?.length ?? 0}',
    };
  }

  /// [notes] in the order of the computed field [key]: the chapters as the book
  /// has them, the notes with nothing to be ordered by last.
  Future<List<TypedNote>> _inOrder(
    List<TypedNote> notes,
    String key, {
    required bool down,
  }) async {
    final worth = <TypedNote, num>{};
    final order = <Project, Map<String, int>>{};
    for (final note in notes) {
      final project = state.projects.of(note.path);
      if (project == null) continue;
      if (key == 'scenes') {
        final scenes = await state.scenesByNoteOf(project);
        worth[note] = scenes[note.path]?.length ?? 0;
      } else if (key == 'chapter') {
        final places = order[project] ??= {
          for (final (at, path) in (await state.placesOf(project)).keys.indexed)
            path: at,
        };
        if (places[note.path] case final at?) worth[note] = at;
      }
    }
    int name(TypedNote a, TypedNote b) =>
        a.name.toLowerCase().compareTo(b.name.toLowerCase());
    final placed =
        [
          for (final note in notes)
            if (worth[note] != null) note,
        ]..sort((a, b) {
          final by = worth[a]!.compareTo(worth[b]!);
          return by == 0
              ? name(a, b)
              : down
              ? -by
              : by;
        });
    return [
      ...placed,
      for (final note in notes)
        if (worth[note] == null) note,
    ];
  }

  /// The folder [written] in `in:`, without the slashes around it.
  static String _folder(String written) =>
      written.replaceAll(RegExp(r'^/+|/+$'), '');

  static const QuerySpan _nowhere = (start: 0, end: 0);

  /// The filters that keep [block] where it looks: in [project] without the
  /// projects inside it, in the folder it names, or in the library; and never
  /// among the templates.
  Future<List<QueryFilter>> _where(ViewBlock block, Project? project) async {
    QueryFilter folder(String path, {bool negated = false}) => QueryFilter(
      kind: FilterKind.folder,
      span: _nowhere,
      value: path,
      negated: negated,
    );
    final templates = await (await state.session.templateSource)?.folder ?? '';
    final place = block.place ?? '';
    final inside = switch (place.toLowerCase()) {
      '' || 'project' => project?.folder ?? '',
      'library' => '',
      _ => _folder(place),
    };
    return [
      // Every note was changed after the epoch: a condition that holds, for a
      // block with nothing else to ask, which would find nothing.
      if (inside.isEmpty)
        QueryFilter(
          kind: FilterKind.modified,
          span: _nowhere,
          from: DateTime.fromMillisecondsSinceEpoch(0),
        )
      else
        folder(inside),
      if (project != null)
        for (final other in state.projects.all)
          if (other != project &&
              (project.folder.isEmpty ||
                  p.posix.isWithin(project.folder, other.folder)))
            folder(other.folder, negated: true),
      if (templates.isNotEmpty) folder(templates, negated: true),
    ];
  }

  /// What [query] looks for, a piece for each thing it asks.
  static List<String> _about(SearchQuery query, _Fields known) {
    final words = query.containsText.trim();
    final pieces = [
      for (final filter in query.filters)
        switch (filter) {
          QueryFilter(kind: FilterKind.field, key: 'type', :final value)
              when value.isNotEmpty && filter.range == null =>
            filter.negated
                ? AppStrings.viewNot(known.kind(value))
                : known.kind(value),
          QueryFilter(kind: FilterKind.field, :final value, range: null)
              when value.isNotEmpty =>
            filter.negated ? AppStrings.viewNot(value) : value,
          QueryFilter(kind: FilterKind.field, :final key, range: null) =>
            filter.negated
                ? AppStrings.viewWithout(known.label(key))
                : AppStrings.viewWith(known.label(key)),
          _ => filter.label,
        },
      if (words.isNotEmpty) words,
    ];
    return pieces.isEmpty ? [AppStrings.paletteNotes] : pieces;
  }

  static ViewCell _cell(
    TypedNote note,
    String key,
    _Fields known,
    ProjectCalendars? calendars,
  ) {
    final row = note.row;
    switch (key) {
      case 'title':
        return ViewCell(note.name);
      case 'name':
        return ViewCell(row.name);
      case 'words':
        return ViewCell('${row.words ?? 0}');
      case 'modified':
        return ViewCell(_day(row.modified));
      case 'created':
        return ViewCell(_day(row.created));
    }
    final values = [
      for (final value in note.fields[key] ?? const <String>[])
        if (value.trim() case final value when value.isNotEmpty) value,
    ];
    if (values.isEmpty) return const ViewCell('');
    final field = known.of(key);
    if (values.length == 1 && _isPicture(values.single, field)) {
      return ViewCell(viewValueText(values.single), picture: values.single);
    }
    final calendar = calendars?.main;
    return ViewCell(
      [
        for (final value in values)
          if (field != null && calendar != null)
            viewValueText(storyFieldText(calendar, field, value))
          else
            viewValueText(value),
      ].join(', '),
    );
  }

  static bool _isPicture(String value, ProjectField? field) {
    if (field?.kind == ProjectFieldKind.picture) return true;
    final target = switch (wholeLinkOf(value)) {
      WikiLink(:final ref) => ref.target,
      MarkdownLink(:final href) => href,
      null => value,
    };
    return pictureExtension.hasMatch(target);
  }

  static String _day(DateTime time) => time.toString().substring(0, 10);
}

/// What the templates of a project say of the fields of its notes.
final class _Fields {
  /// Those of the kinds [query] asks for come first.
  factory(List<ProjectTemplate> templates, SearchQuery query) {
    final asked = {
      for (final filter in query.filters)
        if (filter.key == 'type' && !filter.negated) filter.value.toLowerCase(),
    };
    return _Fields._([
      for (final it in templates)
        if (asked.contains(it.type)) it,
      for (final it in templates)
        if (!asked.contains(it.type)) it,
    ]);
  }

  const new _(this._templates);

  final List<ProjectTemplate> _templates;

  /// The field called [key], lowercased.
  ProjectField? of(String key) {
    for (final template in _templates) {
      for (final field in template.declaration.fields) {
        if (field.key.toLowerCase() == key) return field;
      }
    }
    return null;
  }

  /// What the notes of `type:` [type] are called.
  String kind(String type) {
    for (final template in _templates) {
      if (template.type == type.toLowerCase()) {
        return p.posix.basenameWithoutExtension(template.path);
      }
    }
    return type;
  }

  /// What the field [name] is called.
  String label(String name) => switch (name.toLowerCase()) {
    'title' => AppStrings.shelfSortTitle,
    'words' => AppStrings.manuscriptWords,
    'modified' => AppStrings.sortLastModified,
    'created' => AppStrings.sortDateCreated,
    'chapter' when of('chapter') == null => AppStrings.manuscriptChapter,
    'scenes' when of('scenes') == null => AppStrings.novelScenes,
    'text' when of('text') == null => AppStrings.whiteboardKindText,
    final key => of(key)?.label ?? name,
  };

  /// What the field [key] is picked from; none for one that is not a choice.
  List<String> choicesOf(String key) => of(key)?.choices ?? const [];
}
