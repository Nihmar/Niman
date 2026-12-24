/// What a card is in its project (#1618), in the bar of the selection: a text
/// is turned into a note of one of the project's kinds, and a note of the
/// project has its fields changed.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:niman/src/frontmatter/typed_note.dart';
import 'package:niman/src/projects/library_projects.dart';
import 'package:niman/src/projects/project_notes.dart';
import 'package:niman/src/projects/projects_state.dart';
import 'package:niman/src/ui/menu_row.dart';
import 'package:niman/src/ui/pointer_menu.dart';
import 'package:niman/src/ui/projects/project_icons.dart';
import 'package:niman/src/ui/projects/project_note_picker.dart'
    show templateLabel;
import 'package:niman/src/ui/strings.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_bar_button.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_card_fields.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_workings.dart';
import 'package:niman/src/whiteboard/whiteboard_document.dart';

/// The project's note the card [node] of [open] shows, and what it is there;
/// null for any other card.
({TypedNote typed, ProjectNote note})? whiteboardProjectNote(
  WhiteboardWorkings open,
  WhiteboardNode? node,
) {
  final project = open.sources.project;
  if (project == null || node == null || !node.isFile) return null;
  final path = open.sources.fileOf(node.file ?? '').value.path;
  final typed = path == null ? null : project.noteAt(path);
  if (typed == null) return null;
  final note = project.state.noteAt(typed.path, typed.type);
  return note == null ? null : (typed: typed, note: note);
}

/// Whether the bar has something of the project's to do to [node].
bool whiteboardCardHasKind(WhiteboardWorkings open, WhiteboardNode? node) =>
    node != null &&
    open.sources.project?.project != null &&
    (node.isText || whiteboardProjectNote(open, node) != null);

/// The command itself.
final class WhiteboardCardKind extends StatelessWidget {
  /// The command for [node], which [whiteboardCardHasKind].
  const new({
    required this.open,
    required this.node,
    required this.named,
    super.key,
  });

  /// The whiteboard.
  final WhiteboardWorkings open;

  /// The card.
  final WhiteboardNode node;

  /// Whether the name is written under the icon.
  final bool named;

  @override
  Widget build(BuildContext context) {
    if (whiteboardProjectNote(open, node) case (:final typed, :final note)) {
      return WhiteboardBarButton(
        key: const Key('whiteboard-fields'),
        icon: Icons.tune_outlined,
        label: AppStrings.frontmatterShowFields,
        named: named,
        onPressed: () => showWhiteboardCardFields(
          context,
          open: open,
          typed: typed,
          note: note,
        ),
      );
    }
    final project = open.sources.project;
    return KeyedSubtree(
      key: const Key('whiteboard-turn'),
      child: WhiteboardBarMenu<_Kind>(
        icon: Icons.note_add_outlined,
        label: AppStrings.whiteboardTurnInto,
        named: named,
        onSelected: (kind) =>
            unawaited(open.flows.turnIntoNote(node, template: kind.template)),
        items: (context) => [
          for (final template
              in project?.templates ?? const <ProjectTemplate>[])
            if (template.type case final type?
                when type != projectNoteType && type != manuscriptNoteType)
              _item(
                context,
                templateLabel(template),
                projectNoteIcon(type, template.path),
                _Kind(template),
              ),
          menuDivider(context),
          _item(
            context,
            AppStrings.whiteboardPlainNote,
            Icons.description_outlined,
            const _Kind(null),
          ),
        ],
      ),
    );
  }

  PopupMenuItem<_Kind> _item(
    BuildContext context,
    String label,
    IconData icon,
    _Kind kind,
  ) => menuItem(
    context,
    key: Key('whiteboard-turn-${kind.template?.type ?? 'note'}'),
    value: kind,
    child: MenuRow(icon: icon, label: label),
  );
}

/// A kind of note to make; a plain one without a template.
final class _Kind {
  const new(this.template);

  final ProjectTemplate? template;
}
