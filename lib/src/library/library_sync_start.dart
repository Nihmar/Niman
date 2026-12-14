/// Starting a library's WebDAV sync when the library opens (M5).
library;

import 'dart:async';
import 'dart:io';

import 'package:niman/src/db/app_database.dart';
import 'package:niman/src/library/note_ops.dart';
import 'package:niman/src/sync/network_monitor.dart';
import 'package:niman/src/sync/sync_engine.dart';
import 'package:niman/src/sync/sync_probe.dart';
import 'package:niman/src/sync/sync_secrets.dart';
import 'package:niman/src/sync/sync_service.dart';
import 'package:niman/src/sync/sync_store.dart';

/// The sync of the library at [root], hooked to [ops] and started: idle until
/// configured; the state and the password are per device, keyed by the root.
///
/// It loads the status, then the automatic triggers take over (the "library
/// opened" full sync among them) — idle without a destination.
LibrarySyncService startLibrarySync({
  required String root,
  required NoteOps ops,
  required AppDatabase appDb,
  required SyncSecretStore secrets,
  NetworkMonitor? network,
  ExistenceProbe? probe,
}) {
  final store = SyncStore(appDb);
  final sync = LibrarySyncService(
    root: root,
    engine: SyncEngine(root: root, ops: ops, store: store, secrets: secrets),
    store: store,
    secrets: secrets,
    network: network,
    phone: Platform.isAndroid || Platform.isIOS,
    probe: probe,
  );
  ops.syncHints = sync.hint;
  unawaited(sync.start());
  return sync;
}
