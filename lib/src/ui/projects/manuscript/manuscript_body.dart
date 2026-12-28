/// The Manuscript on screen (#1592): columns or a list on a wide window, the
/// list on a phone, over what the index holds of the scenes.
///
/// The text is the book: the chapters and their scenes are read from it at
/// each change and drawn at once. What the scenes are is looked up after, and
/// what was found before stands until then.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:niman/src/core/files.dart' show pathInLibrary;
import 'package:niman/src/core/settings/library_settings.dart'
    show wideBreakpoint;
import 'package:niman/src/db/index_database.dart';
import 'package:niman/src/frontmatter/edit.dart';
import 'package:niman/src/frontmatter/note_kind.dart';
import 'package:niman/src/frontmatter/parser.dart';
import 'package:niman/src/frontmatter/typed_note.dart';
import 'package:niman/src/projects/library_projects.dart';
import 'package:niman/src/projects/manuscript.dart';
import 'package:niman/src/projects/project_book.dart';
import 'package:niman/src/projects/project_field.dart';
import 'package:niman/src/projects/project_sections.dart';
import 'package:niman/src/projects/story_calendar.dart';
import 'package:niman/src/ui/device_shape.dart';
import 'package:niman/src/ui/kinds/kanban/kanban_board_view.dart';
import 'package:niman/src/ui/pointer_menu.dart';
import 'package:niman/src/ui/projects/manuscript/manuscript_actions.dart';
import 'package:niman/src/ui/projects/manuscript/manuscript_dress.dart';
import 'package:niman/src/ui/projects/manuscript/manuscript_list.dart';
import 'package:niman/src/ui/projects/manuscript/manuscript_read.dart';
import 'package:niman/src/ui/projects/manuscript/manuscript_rows.dart';
import 'package:niman/src/ui/projects/manuscript/manuscript_scenes.dart';
import 'package:niman/src/ui/projects/manuscript/not_placed.dart';
import 'package:niman/src/ui/strings.dart';

/// The manuscript of [text], the note [host] holds.
final class ManuscriptBody extends StatefulWidget {
  /// Shows it.
  const new({required this.text, required this.host, super.key});

  /// The full note text.
  final String text;

  /// The note's window.
  final NoteKindHost host;

  @override
  State<ManuscriptBody> createState() => _ManuscriptBodyState();
}

final class _ManuscriptBodyState extends State<ManuscriptBody> {
  late Manuscript _manuscript = Manuscript.of(widget.text);
  Map<String, Note?> _linked = const {};
  List<TypedNote> _notes = const [];
  List<ProjectField> _fields = const [];
  StoryCalendar _calendar = const StoryCalendar.real();
  Project? _project;

  /// Whether [_project] is known: null until then says nothing.
  bool _looked = false;
  ManuscriptView _view = bookView;

  /// What the list is filtered by, as it is typed: the field goes with the
  /// list, and is back with its text.
  final TextEditingController _filter = TextEditingController();
  int _asked = 0;

  /// How the book is shown: one answer for the session, as the board one left
  /// it. A phone has no columns, and shows the list for them.
  static _Shown _shown = _Shown.columns;

  @override
  void initState() {
    super.initState();
    widget.host.projects?.state.addListener(_look);
    _look();
  }

  @override
  void didUpdateWidget(ManuscriptBody old) {
    super.didUpdateWidget(old);
    if (old.text == widget.text) return;
    _manuscript = Manuscript.of(widget.text);
    if (_manuscript.scenes.any((line) => !_linked.containsKey(line.text))) {
      _look();
    }
  }

  @override
  void dispose() {
    widget.host.projects?.state.removeListener(_look);
    _filter.dispose();
    super.dispose();
  }

  void _look() => unawaited(_lookUp());

  /// Looks the scenes up in the index.
  Future<void> _lookUp() async {
    final sheets = widget.host.projects;
    final path = pathInLibrary(widget.host.libraryRoot, widget.host.notePath);
    if (sheets == null || path == null) {
      _looked = true;
      return;
    }
    final asked = ++_asked;
    final manuscript = _manuscript;
    final links = await sheets.state.session.linkSource;
    if (links == null) return;
    final found = await scenesOf(manuscript, path, links);
    final project = sheets.state.projects.of(path);
    final notes = project == null
        ? const <TypedNote>[]
        : await sheets.state.notesOf(project);
    final templates = project == null
        ? null
        : await sheets.state.templatesOf(project);
    final calendars = project == null
        ? null
        : await sheets.state.calendarsOf(project);
    if (!mounted || asked != _asked) return;
    setState(() {
      _linked = {
        for (final MapEntry(key: line, value: note) in found.entries)
          line.text: note?.note,
      };
      _project = project;
      _looked = true;
      _notes = notes;
      _calendar = calendars?.main ?? _calendar;
      _fields = listedFields([
        for (final template in templates ?? const <Never>[])
          if (template.type == sceneNoteType) ...template.declaration.fields,
      ]);
    });
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final wide = !isPhone(context) && constraints.maxWidth >= wideBreakpoint;
      final scenes = ManuscriptScenes(
        manuscript: _manuscript,
        linked: _linked,
        notes: _notes,
        fields: _fields,
        calendar: _calendar,
      );
      final actions = ManuscriptActions(
        manuscript: _manuscript,
        host: widget.host,
        sheets: widget.host.projects,
        project: _project,
      );
      // Outside a project there is no book to read, nor a button to leave it.
      final wanted = _shown == _Shown.read && _looked && _project == null
          ? _Shown.columns
          : _shown;
      final shown = wide || wanted != _Shown.columns ? wanted : _Shown.list;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _bar(context, scenes, shown, wide: wide),
          Expanded(
            child: switch (shown) {
              _Shown.columns => _columns(scenes, actions),
              _Shown.list => ManuscriptList(
                scenes: scenes,
                actions: actions,
                view: _view,
                onView: (view) => setState(() => _view = view),
                wide: wide,
              ),
              _Shown.read => ManuscriptRead(
                text: widget.text,
                host: widget.host,
              ),
            },
          ),
        ],
      );
    },
  );

  Widget _columns(ManuscriptScenes scenes, ManuscriptActions actions) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (final aside in _manuscript.asides)
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
          child: Text(aside, maxLines: 2, overflow: TextOverflow.ellipsis),
        ),
      Expanded(
        child: KanbanBoardView(
          text: widget.text,
          host: widget.host,
          dress: ManuscriptDress(scenes: scenes, actions: actions),
          below: (controller) => NotPlaced(
            scenes: scenes,
            actions: actions,
            controller: controller,
          ),
        ),
      ),
    ],
  );

  /// Columns or list, what the list is read by, and the words of the book.
  Widget _bar(
    BuildContext context,
    ManuscriptScenes scenes,
    _Shown shown, {
    required bool wide,
  }) {
    final theme = Theme.of(context);
    final list = shown == _Shown.list;
    final reads = _project != null;
    final words = Text(
      AppStrings.wordCount(scenes.words),
      key: const Key('manuscript-words'),
      style: theme.textTheme.bodySmall?.copyWith(
        color: theme.colorScheme.onSurfaceVariant,
      ),
    );
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 8, 4),
      child: Row(
        children: [
          if (wide)
            SegmentedButton<_Shown>(
              key: const Key('manuscript-mode'),
              showSelectedIcon: false,
              segments: [
                ButtonSegment(
                  value: _Shown.columns,
                  label: Text(AppStrings.manuscriptColumns),
                ),
                ButtonSegment(
                  value: _Shown.list,
                  label: Text(AppStrings.manuscriptList),
                ),
                if (reads)
                  ButtonSegment(
                    value: _Shown.read,
                    label: Text(AppStrings.noteModeRead),
                  ),
              ],
              selected: {shown},
              onSelectionChanged: (picked) => _show(picked.single),
            )
          else if (reads)
            IconButton(
              key: const Key('manuscript-reads'),
              isSelected: shown == _Shown.read,
              icon: const Icon(Icons.chrome_reader_mode_outlined),
              selectedIcon: const Icon(Icons.chrome_reader_mode),
              tooltip: AppStrings.noteModeRead,
              onPressed: () =>
                  _show(shown == _Shown.read ? _Shown.columns : _Shown.read),
            ),
          if (list) ...[
            if (wide) const SizedBox(width: 16),
            Expanded(
              child: TextField(
                key: const Key('manuscript-filter'),
                controller: _filter,
                decoration: InputDecoration(
                  isDense: true,
                  hintText: AppStrings.todoFilter,
                  prefixIcon: const Icon(Icons.search, size: 20),
                ),
                onChanged: (text) => setState(
                  () => _view = (
                    filter: text,
                    order: _view.order,
                    descending: _view.descending,
                    group: _view.group,
                  ),
                ),
              ),
            ),
            _orderMenu(context),
            _groupMenu(context),
          ] else
            const Spacer(),
          const SizedBox(width: 8),
          words,
          if (shown == _Shown.read)
            IconButton(
              key: const Key('manuscript-scene-titles'),
              isSelected: _titled,
              icon: const Icon(Icons.title_outlined),
              tooltip: AppStrings.manuscriptSceneTitles,
              onPressed: () => widget.host.applyEdit(
                _titled
                    ? removeFrontmatterKey(widget.host.text, sceneTitlesKey)
                    : setFrontmatterKey(
                        widget.host.text,
                        sceneTitlesKey,
                        'true',
                      ),
              ),
            ),
          if (widget.host.projects?.convert case final convert? when reads)
            IconButton(
              key: const Key('manuscript-convert'),
              icon: const Icon(Icons.transform_outlined),
              tooltip: AppStrings.convertCommand,
              onPressed: () {
                final path = pathInLibrary(
                  widget.host.libraryRoot,
                  widget.host.notePath,
                );
                if (path != null) unawaited(convert(context, path));
              },
            ),
          const SizedBox(width: 8),
        ],
      ),
    );
  }

  void _show(_Shown shown) => setState(() => _shown = shown);

  bool get _titled =>
      parseFrontmatter(widget.text)?.fields[sceneTitlesKey]?.firstOrNull ==
      'true';

  Widget _orderMenu(BuildContext context) => PopupMenuButton<SceneKey>(
    key: const Key('manuscript-order'),
    icon: const Icon(Icons.sort),
    tooltip: AppStrings.manuscriptOrder,
    onSelected: (key) => setState(
      () => _view = (
        filter: _view.filter,
        order: key,
        // The same one again is turned round.
        descending: sameKey(key, _view.order) && !_view.descending,
        group: _view.group,
      ),
    ),
    itemBuilder: (context) => [
      _choice(
        context,
        const ByBook(),
        AppStrings.novelManuscript,
        _view.order,
        'order-book',
      ),
      _choice(
        context,
        const ByName(),
        AppStrings.homeSearchName,
        _view.order,
        'order-name',
      ),
      for (final field in _fields)
        _choice(
          context,
          ByField(field),
          field.label,
          _view.order,
          'order-${field.key}',
        ),
      _choice(
        context,
        const ByWords(),
        AppStrings.manuscriptWords,
        _view.order,
        'order-words',
      ),
    ],
  );

  Widget _groupMenu(BuildContext context) => PopupMenuButton<SceneKey>(
    key: const Key('manuscript-group'),
    icon: const Icon(Icons.segment),
    tooltip: AppStrings.manuscriptGroup,
    onSelected: (key) => setState(
      () => _view = (
        filter: _view.filter,
        order: _view.order,
        descending: _view.descending,
        group: key,
      ),
    ),
    itemBuilder: (context) => [
      _choice(
        context,
        const ByBook(),
        AppStrings.manuscriptChapter,
        _view.group,
        'group-chapter',
      ),
      for (final field in _fields)
        _choice(
          context,
          ByField(field),
          field.label,
          _view.group,
          'group-${field.key}',
        ),
      _choice(
        context,
        const ByName(),
        AppStrings.manuscriptNoGroup,
        _view.group,
        'group-none',
      ),
    ],
  );

  PopupMenuEntry<SceneKey> _choice(
    BuildContext context,
    SceneKey key,
    String label,
    SceneKey current,
    String name,
  ) => menuItem(
    context,
    key: Key('manuscript-$name'),
    value: key,
    child: Row(
      children: [
        Expanded(child: Text(label)),
        const SizedBox(width: 12),
        Icon(
          Icons.check,
          size: 18,
          color: sameKey(key, current) ? null : Colors.transparent,
        ),
      ],
    ),
  );
}

/// How the book is shown: its chapters in columns, a list, or its text.
enum _Shown { columns, list, read }
