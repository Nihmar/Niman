/// The invitation of an empty library (#1109's first run): what the shell
/// hands the places that would show its notes, and what its buttons run.
library;

import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:niman/src/library/session.dart';
import 'package:niman/src/ui/empty_library_invitation.dart';

/// The empty library's invitation, for [controller]'s library.
final class ShellEmptyLibrary {
  /// The invitation of [controller]'s library. Its buttons run [write],
  /// [importFolder] and [importNotion] on [context], the shell's.
  new({
    required this.controller,
    required this.write,
    required this.importFolder,
    required this.importNotion,
    required this.context,
  });

  /// The open library.
  final LibrarySession controller;

  /// Writes the first note: the New note flow.
  final Future<void> Function(BuildContext context) write;

  /// Picks a folder from outside and imports it.
  final Future<void> Function(BuildContext context) importFolder;

  /// Picks a Notion export and imports it.
  final Future<void> Function(BuildContext context) importNotion;

  /// The shell's context, which a button's flow runs on.
  final BuildContext Function() context;

  /// What the notes' tree read last: whether it had no row.
  final LibraryEmptiness emptiness = LibraryEmptiness();

  /// The invitation. [before] runs first on a button: the pane it stands in
  /// takes the focus, so the note made lands there.
  Widget invitation({VoidCallback? before}) => EmptyLibraryInvitation(
    onWrite: () {
      before?.call();
      unawaited(write(context()));
    },
    onImportFolder: () => unawaited(importFolder(context())),
    onImportNotion: () => unawaited(importNotion(context())),
  );

  /// The invitation in place of [otherwise] while the library is empty and
  /// settled.
  Widget gate(Widget otherwise, {VoidCallback? before}) => EmptyLibraryGate(
    emptiness: emptiness,
    controller: controller,
    invitation: () => invitation(before: before),
    otherwise: otherwise,
  );
}
