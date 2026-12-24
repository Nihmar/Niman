import 'package:flutter/material.dart';
import 'package:niman/src/library/session.dart';
import 'package:niman/src/ui/attachments/attachments_screen.dart';
import 'package:niman/src/ui/floating_window.dart';
import 'package:niman/src/ui/pointer_density.dart';
import 'package:niman/src/ui/shell_marked_actions.dart';
import 'package:niman/src/ui/shell_row_actions.dart';
import 'package:niman/src/ui/strings.dart';

/// What the attachment manager asks of the shell under it (#1580): the
/// library, what is done to its files, and a file or a note opened.
final class AttachmentsHost {
  /// The manager's side of the shell.
  const new({
    required this.session,
    required this.marked,
    required this._show,
    required this._context,
    required this._showWindow,
  });

  /// The open library.
  final LibrarySession session;

  /// What is done to several files of the tree together; its rows', to one.
  final ShellMarkedActions marked;

  /// What is done to one file of the tree.
  ShellRowActions get rows => marked.rows;

  final void Function(String path) _show;
  final BuildContext Function() _context;
  final Future<void> Function(BuildContext context, Route<void> route)
  _showWindow;

  /// Opens the file or the note at [path] in the shell, taking down whatever
  /// is over it: the manager, and the settings it was opened from.
  void open(String path) {
    final shell = _context();
    final under = ModalRoute.of(shell);
    Navigator.of(shell).popUntil((route) => route == under || route.isFirst);
    _show(path);
  }

  /// Opens the manager: a floating window where a pointer aims, a page on a
  /// phone.
  Future<void> openManager() {
    final context = _context();
    if (!pointerDense(Theme.of(context))) {
      return Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (_) => AttachmentsScreen(host: this)),
      );
    }
    return _showWindow(
      context,
      floatingWindowRoute(
        context,
        title: AppStrings.attachmentsTitle,
        panelKey: const Key('attachments-window'),
        builder: (_) => AttachmentsScreen(host: this, embedded: true),
      ),
    );
  }
}
