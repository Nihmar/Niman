/// The search for identical files (#1582).
library;

import 'package:meta/meta.dart';
import 'package:niman/src/attachments/attachment_queries.dart';
import 'package:niman/src/attachments/duplicates/duplicate_candidates.dart';
import 'package:niman/src/attachments/duplicates/duplicate_group.dart';
import 'package:niman/src/attachments/duplicates/duplicate_report.dart';
import 'package:niman/src/attachments/duplicates/duplicate_stop.dart';
import 'package:niman/src/attachments/duplicates/file_reads.dart';
import 'package:niman/src/attachments/duplicates/held_reads.dart';
import 'package:niman/src/core/file_holds.dart';
import 'package:niman/src/core/files.dart' show relPath;
import 'package:niman/src/core/logging.dart';
import 'package:niman/src/db/index_database.dart';
import 'package:path/path.dart' as p;

/// Finds the identical files of one library.
///
/// Files of the same length are the candidates, off the index; only those are
/// read. Their two ends are compared before the whole of them is, and the
/// whole of them has the last word. What was read is kept as long as this is,
/// so a second search reads only what is new.
final class DuplicateFinder {
  /// Searches the library at [root] through its index [db], which must have
  /// the attachments (`ensureAttachments`).
  new({required this.root, required IndexDatabase db, FileHolds? holds})
    : _candidates = DuplicateCandidates(db),
      _files = AttachmentQueries(db),
      _holds = holds ?? FileHolds.instance;

  /// The library's absolute path.
  final String root;

  final DuplicateCandidates _candidates;
  final AttachmentQueries _files;
  final FileHolds _holds;

  /// What was read of each file, by absolute path.
  final Map<String, KnownFile> _known = {};

  static const AppLogger _log = AppLogger(name: 'duplicates');

  /// How many files one isolate is given, unless one length has more.
  static const int _batch = 64;

  /// How many files were read, and not known from before.
  @visibleForTesting
  int filesRead = 0;

  /// Searches the library, the largest files first. [onProgress] hears how
  /// many of the files to look at were; [stop] ends the search within a piece
  /// of a file, and what was found by then is in the report.
  Future<DuplicateReport> find({
    void Function(int done, int total)? onProgress,
    DuplicateStop? stop,
  }) async {
    final asked = stop ?? DuplicateStop();
    final sizes = await _candidates.sizes();
    final total = sizes.fold(0, (sum, shared) => sum + shared.files);
    final groups = <DuplicateGroup>[];
    var done = 0;
    var unread = 0;
    var at = 0;
    var partial = false;
    void tell(int read) {
      final now = done + read;
      onProgress?.call(now < total ? now : total, total);
    }

    while (at < sizes.length) {
      final batch = <int>[];
      var files = 0;
      while (at < sizes.length && files < _batch) {
        batch.add(sizes[at].size);
        files += sizes[at].files;
        at++;
      }
      final read = await _read(batch, asked, tell);
      if (read == null) {
        partial = true;
        break;
      }
      done += files;
      unread += read.unread;
      groups.addAll(await _groupsOf(read.same));
    }
    if (unread > 0) _log.warning('$unread file(s) could not be read');
    return DuplicateReport(groups: groups, unread: unread, partial: partial);
  }

  /// The identical files among those of [sizes]; null when stopped.
  Future<SameSizeRead?> _read(
    List<int> sizes,
    DuplicateStop stop,
    void Function(int read) tell,
  ) async {
    final sets = [
      for (final MapEntry(key: size, value: paths) in (await _candidates.paths(
        sizes,
      )).entries)
        if (paths.length > 1)
          (size: size, paths: [for (final path in paths) p.join(root, path)]),
    ];
    final paths = [for (final set in sets) ...set.paths];
    return await readHeld<SameSizeRead>(
      paths,
      holds: _holds,
      stop: stop,
      read: (attempt) async {
        var read = 0;
        final result = await readSameSize(
          sets,
          known: {for (final path in paths) path: ?_known[path]},
          stop: attempt,
          onFile: () => tell(++read),
        );
        // Kept from a read that was stopped too: the next begins from there.
        for (final MapEntry(key: path, value: file) in result.known.entries) {
          if (_known[path] != file) filesRead++;
          _known[path] = file;
        }
        return result.stopped ? null : result;
      },
    );
  }

  /// The groups of the identical files [same], absolute paths, as the index
  /// has them now.
  Future<List<DuplicateGroup>> _groupsOf(List<List<String>> same) async {
    String relative(String path) => relPath(path, root);
    final rows = await _files.byPaths([
      for (final paths in same) ...paths.map(relative),
    ]);
    return [
      for (final paths in same)
        if ([for (final path in paths) ?rows[relative(path)]] case final files
            when files.length > 1)
          DuplicateGroup(files),
    ];
  }
}
