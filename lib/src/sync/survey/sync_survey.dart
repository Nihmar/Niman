import 'package:meta/meta.dart';
import 'package:niman/src/db/app_database.dart';
import 'package:niman/src/sync/reconcile.dart';
import 'package:niman/src/sync/remote_folder_moves.dart';
import 'package:niman/src/sync/webdav/webdav_multistatus.dart';
import 'package:niman/src/sync/webdav/webdav_probe.dart';

/// What a run asks of a survey: which library, how much of it, and what the
/// server can do. Plain data, so it crosses an isolate.
@immutable
final class SyncSurveyRequest {
  /// A survey of the library at [root].
  const new({
    required this.root,
    required this.destinationUrl,
    required this.capabilities,
    required this.quick,
    required this.hints,
    required this.hashPasses,
    required this.concurrency,
  });

  /// Absolute path of the library root.
  final String root;

  /// The destination's URL as stored, which the remembered folders are
  /// stamped with.
  final String destinationUrl;

  /// What the server can do.
  final WebDavCapabilities capabilities;

  /// Whether only the paths of [hints] are looked at.
  final bool quick;

  /// The queued hints that are due; a full survey does not read them.
  final List<SyncOp> hints;

  /// How many hashing passes to make before giving up on a path.
  final int hashPasses;

  /// How many remote files are downloaded to be hashed at once.
  final int concurrency;
}

/// What a survey spent, told also when it failed.
typedef SyncSurveyCost = ({int scanMs, int hashMs, int bytesHashed});

/// What both sides of a library hold, compared and decided: the plan, and of
/// the thousands of paths looked at only what carrying it out reads.
@immutable
final class SyncSurvey {
  /// The outcome of a survey.
  const new({
    required this.plan,
    required this.local,
    required this.remote,
    required this.rows,
    required this.localSha,
    required this.remoteSha,
    required this.folders,
    required this.movedFolders,
    required this.remoteFolderMoves,
    required this.serverDate,
  });

  /// What to do, with every hash it needed.
  final SyncPlan plan;

  /// The local files at the plan's paths, moves' sources included.
  final Map<String, LocalFileState> local;

  /// The remote files at the plan's paths.
  final Map<String, WebDavResource> remote;

  /// The agreed rows at the plan's paths.
  final Map<String, SyncItem> rows;

  /// The local hashes computed.
  final Map<String, String> localSha;

  /// The remote hashes computed.
  final Map<String, String> remoteSha;

  /// The remote folders known to exist.
  final Set<String> folders;

  /// The folder each local move of the plan took with it, by the move's
  /// target (`movedFolder`): telling needs both whole listings.
  final Map<String, ({String from, String to})> movedFolders;

  /// The folders the plan's moves on the server take whole.
  final List<RemoteFolderMove> remoteFolderMoves;

  /// The server's clock on the last answer, or null.
  final DateTime? serverDate;
}
