/// Asks the index what a `view` block asks (#1599).
library;

import 'package:niman/src/core/logging.dart';
import 'package:niman/src/export/picture_mime.dart' show pictureExtension;
import 'package:niman/src/frontmatter/typed_note.dart';
import 'package:niman/src/links/parser.dart';
import 'package:niman/src/links/property_links.dart' show wholeLinkOf;
import 'package:niman/src/projects/library_projects.dart';
import 'package:niman/src/projects/project_field.dart';
import 'package:niman/src/projects/project_notes.dart';
import 'package:niman/src/projects/projects_state.dart';
import 'package:niman/src/projects/story_calendar.dart';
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
    // The names of the fields are those of the project the note is in,
    // wherever the block looks.
    final names = project ?? state.projects.of(notePath);
    final templates = names == null
        ? const <ProjectTemplate>[]
        : await state.templatesOf(names);
    final keys = await search.fieldKeys();
    final typed = parseQuery(block.find, fieldKeys: keys);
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
        final by => QuerySort(
          by.replaceFirst('-', '').toLowerCase(),
          down: by.startsWith('-'),
          span: _nowhere,
        ),
      },
    );
    final known = _Fields(templates, typed);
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
    final hits = await search.search(query, id: null, limit: block.limit + 1);
    final notes = await fields.notesOf(
      [for (final hit in hits.take(block.limit)) hit.noteId],
      {for (final name in block.fields) name.toLowerCase(), ?group},
    );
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
                _cell(note, name.toLowerCase(), known, calendars),
            ],
            groups: note.fields[group] ?? const [],
          ),
      ],
    );
  }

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
      _ => place.replaceAll(RegExp(r'^/+|/+$'), ''),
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
    final key => of(key)?.label ?? name,
  };

  /// What the field [key] is picked from; none for one that is not a choice.
  List<String> choicesOf(String key) => of(key)?.choices ?? const [];
}
