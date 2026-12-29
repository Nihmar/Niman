/// The project a whiteboard is in (#1617): what its cards say of the notes of
/// it, and the notes its panel offers.
///
/// It is all read, from the notes and from the Manuscript, and never written
/// in the file: a scene that changes chapter changes its card, and nothing a
/// card does changes a scene.
library;

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:niman/src/core/logging.dart';
import 'package:niman/src/frontmatter/typed_note.dart';
import 'package:niman/src/projects/library_projects.dart';
import 'package:niman/src/projects/manuscript.dart';
import 'package:niman/src/projects/project_field.dart';
import 'package:niman/src/projects/project_notes.dart';
import 'package:niman/src/projects/project_sections.dart';
import 'package:niman/src/projects/projects_state.dart';
import 'package:niman/src/projects/story_calendar.dart';
import 'package:niman/src/ui/projects/sheet_field_row.dart' show sheetLinkName;
import 'package:niman/src/ui/projects/story/story_text.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:niman/src/whiteboard/whiteboard_note_content.dart';

/// The notes of one part of a project, under the part's name.
typedef WhiteboardProjectGroup = ({String name, List<TypedNote> notes});

/// The project of the whiteboard at a path; nothing outside one.
final class WhiteboardProject extends ChangeNotifier {
  /// Reads the project of [state]'s library that [whiteboard], its
  /// library-relative path, is in, and reads it again when it changes.
  new({required this.state, required this.whiteboard}) {
    state.addListener(_look);
    _look();
  }

  /// The library's projects.
  final ProjectsState state;

  /// The whiteboard's library-relative path.
  final String whiteboard;

  static const _log = AppLogger(name: 'whiteboard');

  Map<String, TypedNote> _notes = const {};
  Map<String, List<ProjectField>> _shown = const {};
  Map<String, ScenePlace> _places = const {};
  Map<String, List<(String, int)>> _happening = const {};
  StoryCalendar _calendar = const StoryCalendar.real();
  Future<void>? _reading;
  int _asked = 0;
  bool _disposed = false;

  /// The project; null outside of one.
  Project? get project => _project;
  Project? _project;

  /// What makes the notes of the project, a kind each.
  List<ProjectTemplate> get templates => _templates;
  List<ProjectTemplate> _templates = const [];

  /// The notes of the project by the folder their templates file them in, in
  /// the order of the templates; a part with none is left out.
  List<WhiteboardProjectGroup> get groups => _groups;
  List<WhiteboardProjectGroup> _groups = const [];

  /// Ends once what is being read has been.
  Future<void> get settled async {
    while (_reading != null) {
      await _reading;
    }
  }

  void _look() {
    // A library that closes meanwhile leaves the cards as they are.
    final reading = _read().onError<Object>(
      (error, _) => _log.warning('project of $whiteboard not read: $error'),
    );
    _reading = reading;
    unawaited(
      reading.whenComplete(() {
        if (_reading == reading) _reading = null;
      }),
    );
  }

  Future<void> _read() async {
    final asked = ++_asked;
    final project = state.projects.of(whiteboard);
    if (project == null) {
      if (_project == null) return;
      _project = null;
      _notes = const {};
      _groups = const [];
      _templates = const [];
      return notifyListeners();
    }
    final notes = await state.offeredIn(project);
    final templates = await state.templatesOf(project);
    final places = await state.placesOf(project);
    final happening = await state.happeningTo(project);
    final calendars = await state.calendarsOf(project);
    if (_disposed || asked != _asked) return;
    _project = project;
    _templates = templates;
    _notes = {for (final note in notes) note.path: note};
    _shown = {
      for (final template in templates)
        ?template.type: [
          for (final field in template.declaration.fields)
            if (field.show.contains('whiteboard')) field,
        ],
    };
    _places = places;
    _calendar = calendars.main;
    _happening = happening;
    _groups = [
      for (final section in projectSections(project, templates, scenes: true))
        if ([
              for (final note in notes)
                if (section.kinds.contains(note.type)) note,
            ]
            case final inIt when inIt.isNotEmpty)
          (name: section.name, notes: _inOrder(inIt)),
    ];
    notifyListeners();
  }

  /// The scenes in the order of the book, the others by name.
  List<TypedNote> _inOrder(List<TypedNote> notes) => notes
    ..sort((a, b) {
      final at = _places[a.path]?.number;
      final bt = _places[b.path]?.number;
      if (at != null && bt != null) return at.compareTo(bt);
      if (at != null || bt != null) return at == null ? 1 : -1;
      return a.name.toLowerCase().compareTo(b.name.toLowerCase());
    });

  /// The note at [path], when it is one of the project's.
  TypedNote? noteAt(String path) => _notes[path];

  /// What a card says of the note at [path]: where a scene is in the book, the
  /// fields its type shows on whiteboards, and how much of what
  /// happens names it. Null
  /// for a note that is not the project's.
  List<WhiteboardNoteField>? fieldsOf(String path) {
    final note = _notes[path];
    if (note == null) return null;
    final place = _places[path];
    return [
      if (place != null)
        (
          name: AppStrings.manuscriptChapter,
          value: '${place.chapter} · ${place.number}',
        ),
      for (final field in _shown[note.type] ?? const <ProjectField>[])
        if ([
              for (final value
                  in note.fields[field.key.toLowerCase()] ?? const <String>[])
                if (value.trim().isNotEmpty)
                  storyFieldText(_calendar, field, sheetLinkName(value)),
            ]
            case final values when values.isNotEmpty)
          (name: field.label, value: values.join(', ')),
      for (final (heading, count)
          in _happening[path] ?? const <(String, int)>[])
        (name: heading, value: '$count'),
    ];
  }

  @override
  void dispose() {
    _disposed = true;
    state.removeListener(_look);
    super.dispose();
  }
}
