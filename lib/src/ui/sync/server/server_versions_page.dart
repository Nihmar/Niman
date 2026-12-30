import 'package:flutter/material.dart';
import 'package:niman/src/history/history_manifest.dart';
import 'package:niman/src/library/session.dart';
import 'package:niman/src/links/library_links.dart';
import 'package:niman/src/markdown/note_bytes.dart';
import 'package:niman/src/markdown/note_load.dart';
import 'package:niman/src/sync/server/server_past.dart';
import 'package:niman/src/sync/server/server_sync.dart';
import 'package:niman/src/ui/history/history_labels.dart';
import 'package:niman/src/ui/history/note_version_screen.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:niman/src/ui/sync/server/server_dialogs.dart';
import 'package:niman/src/ui/sync/server/server_page.dart';

/// The versions of a note the sync server has, from every device; pops with
/// the one restored.
final class ServerVersionsPage extends StatelessWidget {
  /// The versions of the note at [path].
  const new({
    required this.server,
    required this.ops,
    required this.path,
    this.links,
    this.now = DateTime.now,
    super.key,
  });

  /// The library's server.
  final ServerSync server;

  /// The library's operations.
  final NoteOperations ops;

  /// The note, library-relative.
  final String path;

  /// Where the cards of a whiteboard find their files.
  final LibraryLinks? links;

  /// The clock (a test seam).
  final DateTime Function() now;

  Future<void> _open(BuildContext context, ServerVersion one) async {
    final version = HistoryVersion(
      number: one.seq,
      savedAt: one.at,
      reason: HistoryReason.sync,
      size: one.content.size,
      sha256: '',
    );
    final restored = await openServerPage<bool>(
      context,
      NoteVersionScreen(
        ops: ops,
        path: path,
        version: version,
        links: links,
        now: now,
        textOf: () async =>
            normalizedLineEndings(decodeNoteText(await server.contentOf(one))),
      ),
    );
    if ((restored ?? false) && context.mounted) Navigator.pop(context, version);
  }

  @override
  Widget build(BuildContext context) => ServerPage<List<ServerVersion>>(
    title: AppStrings.srvVersions,
    load: () => server.versionsOf(path),
    builder: (context, versions, act, {required busy}) => [
      for (final one in versions)
        if (!one.deleted)
          ListTile(
            key: Key('server-version-${one.seq}'),
            leading: const Icon(Icons.history),
            title: Text(historyWhen(one.at, now())),
            subtitle: Text(one.by),
            trailing: IconButton(
              key: Key('server-version-keep-${one.seq}'),
              tooltip: one.kept
                  ? AppStrings.historyKeptRelease
                  : AppStrings.historyKeepAction,
              icon: Icon(one.kept ? Icons.bookmark : Icons.bookmark_outline),
              onPressed: busy
                  ? null
                  : () => act(() => server.keepVersion(one, keep: !one.kept)),
            ),
            onTap: () => _open(context, one),
          ),
    ],
  );
}

/// The files deleted from the library, from any device, as the sync server
/// still has them.
final class ServerDeletedPage extends StatelessWidget {
  /// The files deleted from [server]'s library.
  const new({required this.server, super.key});

  /// The library's server.
  final ServerSync server;

  @override
  Widget build(BuildContext context) =>
      ServerPage<List<({String path, ServerVersion file})>>(
        title: AppStrings.srvDeleted,
        load: server.deletedFiles,
        builder: (context, files, act, {required busy}) => [
          if (files.isEmpty)
            Padding(
              padding: const EdgeInsets.all(24),
              child: Text(AppStrings.srvNothing, textAlign: TextAlign.center),
            ),
          for (final (:path, :file) in files)
            ListTile(
              key: Key('server-deleted-$path'),
              title: Text(path),
              subtitle: Text(
                AppStrings.srvBy(file.by, historyWhen(file.at, DateTime.now())),
              ),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    key: Key('server-restore-$path'),
                    tooltip: AppStrings.srvRestore,
                    icon: const Icon(Icons.restore),
                    onPressed: busy
                        ? null
                        : () => act(() async {
                            await server.restoreDeleted(path, file);
                            if (!context.mounted) return;
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(AppStrings.srvRestored(path)),
                              ),
                            );
                          }),
                  ),
                  IconButton(
                    key: Key('server-erase-$path'),
                    tooltip: AppStrings.srvErase,
                    icon: const Icon(Icons.delete_forever_outlined),
                    onPressed: busy
                        ? null
                        : () async {
                            final yes = await confirmServerChange(
                              context,
                              title: path,
                              body: AppStrings.srvEraseBody,
                              action: AppStrings.srvErase,
                            );
                            if (yes) {
                              await act(() => server.eraseDeleted(file));
                            }
                          },
                  ),
                ],
              ),
            ),
        ],
      );
}
