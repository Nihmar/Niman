import 'package:drift/drift.dart';
import 'package:niman/src/attachments/attachment.dart';
import 'package:niman/src/attachments/attachment_queries.dart';
import 'package:niman/src/attachments/unused/attachment_mentions.dart';
import 'package:niman/src/attachments/unused/outside_uses.dart';
import 'package:niman/src/attachments/unused/unused_verdict.dart';
import 'package:niman/src/core/logging.dart';

/// Completes when the index has what was saved so far, with whether it is up
/// with the disk: false while a walk of the library is running or its notes
/// are still being read.
typedef IndexSettled = Future<bool> Function();

/// Looks again at the files about to be removed, with the disk as it is now
/// (#1581).
final class UnusedCheck {
  /// Checks the files of the library indexed in [_db].
  new({
    required this._db,
    required this._outside,
    required this._mentions,
    required this._settled,
  }) : _queries = AttachmentQueries(_db);

  final DatabaseConnectionUser _db;
  final OutsideUses _outside;
  final AttachmentMentions _mentions;
  final IndexSettled _settled;
  final AttachmentQueries _queries;

  static const AppLogger _log = AppLogger(name: 'niman.attachments');

  /// What the files at [paths] are now. The open notes have to be saved
  /// before.
  Future<UnusedVerdict> check(List<String> paths) async {
    final before = await isUpToDate();
    final outside = await _outside.files();
    bool isUsed(Attachment? file) =>
        file == null ||
        file.uses > 0 ||
        file.isBook ||
        outside.ids.contains(file.id);
    final files = await _queries.byPaths(paths);
    final mentions = await _mentions.of([
      for (final file in files.values)
        if (!isUsed(file)) file,
    ], fresh: true);
    // The reading took its time: a note saved meanwhile counts too.
    final after = await isUpToDate();
    final now = await _queries.byPaths(paths);
    final free = [
      for (final path in {...paths})
        if (now[path] case final file?
            when !isUsed(file) && !isUsed(files[path]))
          file,
    ];
    final verdict = UnusedVerdict(
      unused: [
        for (final file in free)
          if (!mentions.byPath.containsKey(file.path)) file,
      ],
      used: [
        for (final path in {...paths})
          if (!free.any((file) => file.path == path)) path,
      ],
      mentioned: {
        for (final file in free) file.path: ?mentions.byPath[file.path],
      },
      complete: before && after && outside.complete && mentions.complete,
    );
    if (!verdict.complete) {
      _log.warning(
        'the unused files cannot be told: index up to date: '
        '${before && after}, outside the notes read: ${outside.complete}, '
        'texts read: ${mentions.complete}',
      );
    }
    return verdict;
  }

  /// Whether the index says every use the notes have: a walk that did not end
  /// leaves the edges of the notes it read waiting, their old ones gone.
  Future<bool> isUpToDate() async {
    try {
      if (!await _settled()) return false;
    } on Object catch (e) {
      _log.error('could not wait for the index: $e');
      return false;
    }
    final waiting = await _db
        .customSelect('SELECT 1 FROM pending_links LIMIT 1')
        .get();
    return waiting.isEmpty;
  }
}
