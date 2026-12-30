import 'package:niman/src/db/app_database.dart';
import 'package:niman/src/sync/reconcile.dart';
import 'package:niman/src/sync/remote_folder_moves.dart';
import 'package:niman/src/sync/sync_report.dart';
import 'package:niman/src/sync/transfers/sync_transfers.dart';
import 'package:niman/src/sync/webdav/webdav_client.dart';
import 'package:niman/src/sync/webdav/webdav_multistatus.dart';
import 'package:niman/src/sync/webdav/webdav_probe.dart';

/// What one sync run — or one conflict resolution — works with: the
/// connection, both sides as the survey saw them and the agreed rows, at the
/// plan's paths, and the report it fills in. Every step of the run reads it.
final class SyncRunContext {
  /// A context over the scan's results.
  new({
    required this.client,
    required this.transfers,
    required this.capabilities,
    required this.local,
    required this.remote,
    required this.rows,
    required this.localSha,
    required this.remoteSha,
    required this.folders,
    required this.report,
    this.movedFolders = const {},
    this.remoteFolderMoves = const [],
  });

  /// The client for the destination: the small requests go through it.
  final WebDavClient client;

  /// The bulk transfers: downloads, uploads and hash-by-download.
  final SyncTransfers transfers;

  /// What the server can do.
  final WebDavCapabilities capabilities;

  /// The local files the survey saw at the plan's paths.
  final Map<String, LocalFileState> local;

  /// The remote files the survey saw at the plan's paths.
  final Map<String, WebDavResource> remote;

  /// The rows both sides last agreed on, at the plan's paths.
  final Map<String, SyncItem> rows;

  /// The local hashes the run computed.
  final Map<String, String> localSha;

  /// The remote hashes the run computed.
  final Map<String, String> remoteSha;

  /// The folder each local move took with it, by the move's target.
  final Map<String, ({String from, String to})> movedFolders;

  /// The folders the plan's moves on the server take whole.
  final List<RemoteFolderMove> remoteFolderMoves;

  /// The remote folders known to exist; grows as the run creates them.
  final Set<String> folders;

  /// The remote folders being created now, by path: an upload into a folder
  /// another upload is already creating waits for that one instead of
  /// sending a `MKCOL` of its own (#1107).
  final Map<String, Future<void>> folderCreations = {};

  /// What the run did so far.
  final SyncReport report;
}
