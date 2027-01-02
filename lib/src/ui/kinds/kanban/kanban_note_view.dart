import 'package:flutter/material.dart';
import 'package:niman/src/core/settings/library_settings.dart'
    show wideBreakpoint;
import 'package:niman/src/frontmatter/note_kind.dart';
import 'package:niman/src/kanban/kanban_query.dart';
import 'package:niman/src/ui/device_shape.dart';
import 'package:niman/src/ui/kinds/kanban/kanban_board_view.dart';
import 'package:niman/src/ui/kinds/kanban/kanban_phone_view.dart';
import 'package:niman/src/ui/kinds/kanban/kanban_query_view.dart';
import 'package:niman/src/ui/pointer_density.dart';

/// The kanban kind's body (#1154): the board in the shape of the surface.
///
/// A body [wideBreakpoint] wide gets the board of columns side by side
/// ([KanbanBoardView]), and so does any body where a pointer is: a narrow pane
/// scrolls its columns, and a card is dragged from one to the next. A phone,
/// and a tablet's body narrower than that, gets one column at a time with tabs
/// ([KanbanPhoneView]). A note
/// whose frontmatter has `query: #tag` is a board over that tag
/// ([KanbanQueryView], #1489), in the same two shapes. The
/// shape follows the body's own width, not the window's: beside a pane it is
/// the room the board has that counts.
final class KanbanNoteView extends StatelessWidget {
  /// Shows the board of [text], the note [host] holds.
  const new({required this.text, required this.host, super.key});

  /// The full note text.
  final String text;

  /// The note's window: its text, its edits, its links.
  final NoteKindHost host;

  @override
  Widget build(BuildContext context) {
    final query = readKanbanQuery(text);
    return LayoutBuilder(
      builder: (context, constraints) {
        final narrow =
            isPhone(context) ||
            (constraints.maxWidth < wideBreakpoint &&
                !pointerDense(Theme.of(context)));
        if (query != null) {
          return KanbanQueryView(
            text: text,
            host: host,
            query: query,
            narrow: narrow,
          );
        }
        return narrow
            ? KanbanPhoneView(text: text, host: host)
            : KanbanBoardView(text: text, host: host);
      },
    );
  }
}
