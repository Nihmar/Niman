/// Picking a note of a project, or making one (#1590): what a part of the
/// project's bar opens on, and what a link of a sheet is picked from.
library;

import 'package:flutter/material.dart';
import 'package:niman/src/frontmatter/typed_note.dart';
import 'package:niman/src/projects/project_notes.dart';
import 'package:niman/src/ui/pointer_density.dart';
import 'package:niman/src/ui/projects/project_icons.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:path/path.dart' as p;

/// What the picker answers: the `note` picked, or what to make — the template
/// `make` to make one from, or the one of `makes` pressed — with the name
/// `typed` so far.
typedef ProjectNotePick = ({
  TypedNote? note,
  ProjectTemplate? make,
  String? makes,
  String typed,
});

/// What a template makes, as its row says it: the template's own name.
String templateLabel(ProjectTemplate template) =>
    p.posix.basenameWithoutExtension(template.path);

/// Asks for one of [notes], or for a new one from [templates]. A sheet on a
/// phone, a dialog elsewhere; null when it is dismissed.
///
/// [makes] is what else can be made, with no template, by its name; [from] the
/// project a note comes from, where that is said.
Future<ProjectNotePick?> showProjectNotePicker(
  BuildContext context, {
  required String title,
  required List<TypedNote> notes,
  List<ProjectTemplate> templates = const [],
  List<String> makes = const [],
  String? Function(TypedNote note)? from,
}) {
  final picker = ProjectNotePicker(
    title: title,
    notes: notes,
    templates: templates,
    makes: makes,
    from: from,
  );
  if (thumbDense(Theme.of(context))) {
    return showModalBottomSheet<ProjectNotePick>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (context) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(context).height * 0.7,
          ),
          child: picker,
        ),
      ),
    );
  }
  return showDialog<ProjectNotePick>(
    context: context,
    builder: (context) => Dialog(
      clipBehavior: Clip.antiAlias,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420, maxHeight: 520),
        child: picker,
      ),
    ),
  );
}

/// The picker's body: a field that filters, what makes a new note, the notes.
final class ProjectNotePicker extends StatefulWidget {
  /// Lists [notes] and [templates] under [title].
  const new({
    required this.title,
    required this.notes,
    required this.templates,
    this.makes = const [],
    this.from,
    super.key,
  });

  /// What is being picked.
  final String title;

  /// The notes to pick from.
  final List<TypedNote> notes;

  /// What makes a new one.
  final List<ProjectTemplate> templates;

  /// What else can be made, with no template.
  final List<String> makes;

  /// The project a note comes from; null where it goes unsaid.
  final String? Function(TypedNote note)? from;

  @override
  State<ProjectNotePicker> createState() => _ProjectNotePickerState();
}

final class _ProjectNotePickerState extends State<ProjectNotePicker> {
  String _typed = '';

  late final List<TypedNote> _sorted = [...widget.notes]
    ..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));

  void _answer({TypedNote? note, ProjectTemplate? make, String? makes}) =>
      Navigator.pop<ProjectNotePick>(context, (
        note: note,
        make: make,
        makes: makes,
        typed: _typed.trim(),
      ));

  @override
  Widget build(BuildContext context) {
    final wanted = _typed.trim().toLowerCase();
    final shown = wanted.isEmpty
        ? _sorted
        : [
            for (final note in _sorted)
              if (note.name.toLowerCase().contains(wanted)) note,
          ];
    final makes = widget.makes;
    final made = widget.templates.length + makes.length;
    return Material(
      type: MaterialType.transparency,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: TextField(
              key: const Key('project-note-filter'),
              autofocus: !thumbDense(Theme.of(context)),
              decoration: InputDecoration(
                labelText: widget.title,
                hintText: AppStrings.tabSearch,
                prefixIcon: const Icon(Icons.search),
              ),
              onChanged: (value) => setState(() => _typed = value),
              onSubmitted: (_) {
                if (shown.isNotEmpty) _answer(note: shown.first);
              },
            ),
          ),
          Flexible(
            child: ListView.builder(
              shrinkWrap: true,
              itemCount: made + shown.length,
              itemBuilder: (context, index) {
                if (index < makes.length) {
                  final name = makes[index];
                  return ListTile(
                    key: Key('project-make-$name'),
                    leading: const Icon(Icons.add),
                    title: Text(name),
                    onTap: () => _answer(makes: name),
                  );
                }
                if (index < made) {
                  final template = widget.templates[index - makes.length];
                  return ListTile(
                    key: Key('project-make-${template.type}'),
                    leading: const Icon(Icons.add),
                    title: Text(templateLabel(template)),
                    onTap: () => _answer(make: template),
                  );
                }
                final note = shown[index - made];
                return ListTile(
                  key: Key('project-note-${note.path}'),
                  leading: Icon(projectNoteIcon(note.type, note.path)),
                  title: Text(
                    note.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  subtitle: switch (widget.from?.call(note)) {
                    final from? => Text(from),
                    null => null,
                  },
                  onTap: () => _answer(note: note),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
