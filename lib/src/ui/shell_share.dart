/// Sharing a folder or a note of a library that is on a sync server, from
/// its row in the tree.
library;

import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:niman/src/core/settings/library_settings.dart' show LinkUpdate;
import 'package:niman/src/db/index_database.dart';
import 'package:niman/src/export/note_html.dart';
import 'package:niman/src/export/note_html_source.dart';
import 'package:niman/src/library/session.dart';
import 'package:niman/src/links/embed_path.dart';
import 'package:niman/src/sync/server/outside_files.dart';
import 'package:niman/src/sync/server/server_certificates.dart';
import 'package:niman/src/sync/server/server_sync.dart';
import 'package:niman/src/ui/floating_window.dart';
import 'package:niman/src/ui/pointer_density.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:niman/src/ui/sync/server/server_dialogs.dart';
import 'package:niman/src/ui/sync/server/server_page.dart';
import 'package:niman/src/ui/sync/server/server_people_page.dart';
import 'package:path/path.dart' as p;

/// Shares a row of the tree.
final class ShellShare {
  /// Over the library [controller] has open; [saveOpen] writes the open
  /// notes first.
  const new({required this.controller, required this.saveOpen});

  /// The open library.
  final LibrarySession controller;

  /// Saves the open notes.
  final Future<void> Function() saveOpen;

  /// Whether [note] can be shared: the library is on a server, and is this
  /// person's to give.
  bool offers(Note note) {
    final open = controller.sync?.server?.connection;
    if (open == null || open.role != ServerRole.owner.name) return false;
    return note.isDir || note.path.endsWith('.md');
  }

  /// Shares [note]: asks once, moves it to a space of its own, and shows its
  /// people, who are let in from there. One shared already goes straight to
  /// them.
  Future<void> run(BuildContext context, Note note) async {
    final server = controller.sync?.server;
    if (server == null) return;
    try {
      var space = await server.sharedAt(note.path);
      if (!context.mounted) return;
      if (space == null) {
        final title = AppStrings.srvShareTitle(note.name);
        final outside = note.isDir
            ? await _outside(server, note.path)
            : const <String>[];
        if (!context.mounted) return;
        if (outside.isEmpty) {
          final yes = await confirmServerChange(
            context,
            title: title,
            body: note.isDir
                ? AppStrings.srvShareFolderBody
                : AppStrings.srvShareNoteBody,
            action: AppStrings.srvShare,
          );
          if (!yes) return;
          await saveOpen();
        } else {
          // Moved, they would be lost to the notes whose links stay as they
          // are.
          final canMove =
              await controller.librarySettings.linkUpdate != LinkUpdate.never;
          if (!context.mounted) return;
          final bring = await askOutsideFiles(
            context,
            title: title,
            files: outside,
            canMove: canMove,
          );
          if (bring == null) return;
          await saveOpen();
          if (bring) {
            await bringFilesIn(controller.ops!, outside, note.path, saveOpen);
          }
        }
        await server.settle();
        space = note.isDir
            ? await server.shareFolder(note.path)
            : await server.shareNote(note.path, await _files(note.path));
      }
      if (!context.mounted) return;
      await _people(context, server, space, note.name);
    } on Object catch (e) {
      if (context.mounted) showServerError(context, e);
    }
  }

  Future<List<String>> _outside(ServerSync server, String folder) async {
    final attachments = controller.librarySettings.attachments;
    if (attachments == null) return const [];
    await attachments.ready();
    final mounts = await server.connection?.mounts();
    return await outsideFiles(attachments.queries, folder, [
      if (mounts != null)
        for (final mount in mounts)
          if (!mount.note) mount.path,
    ]);
  }

  static Future<void> _people(
    BuildContext context,
    ServerSync server,
    String space,
    String title,
  ) async {
    Widget page(BuildContext context) => ServerPeoplePage(
      server: server,
      space: space,
      title: title,
      shared: true,
    );
    if (!pointerDense(Theme.of(context))) {
      await openServerPage<void>(context, Builder(builder: page));
      return;
    }
    await showFloatingWindow(
      context,
      title: title,
      panelKey: const Key('server-share-window'),
      builder: page,
    );
  }

  /// The files the note at [path] shows, which go with it.
  Future<List<String>> _files(String path) async {
    final root = controller.root!;
    final at = p.joinAll([root, ...path.split('/')]);
    final text = await File(at).readAsString();
    final targets = NoteHtml(NoteHtmlSource(text: text, title: ''))
        .pictureTargets();
    final links = await controller.linkSource;
    final found = <String>{};
    for (final target in [...targets.images, ...targets.embeds]) {
      final file = await resolveEmbedPath(target, at, root, links);
      if (file == null || file.endsWith('.md')) continue;
      found.add(p.split(p.relative(file, from: root)).join('/'));
    }
    return [...found];
  }
}
