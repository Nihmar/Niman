import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:niman/src/attachments/duplicates/duplicate_group.dart';
import 'package:niman/src/attachments/duplicates/duplicate_report.dart';
import 'package:niman/src/attachments/duplicates/duplicate_stop.dart';
import 'package:niman/src/attachments/library_attachments.dart';
import 'package:niman/src/core/logging.dart';
import 'package:niman/src/core/name_sort_key.dart';

/// The groups of identical files the attachment manager lists (#1582): the
/// search that finds them, asked for by hand since it reads files, and the
/// file of each to keep.
final class AttachmentsDuplicates extends ChangeNotifier {
  /// The duplicates of [library]. Nothing is read until [find].
  new(this.library) {
    library.addListener(_onChanged);
  }

  /// The library's attachments.
  final LibraryAttachments library;

  static const AppLogger _log = AppLogger(name: 'attachments');

  DuplicateReport? _report;
  DuplicateStop? _stop;
  (int, int) _read = (0, 0);
  bool _failed = false;
  bool _disposed = false;
  String _text = '';
  bool _following = false;
  bool _followAgain = false;

  /// The files picked to be kept, one of a group at most: by themselves, since
  /// the order of a group changes with the uses of its files.
  final Set<String> _picked = {};

  /// The last search: its groups, those gone since taken out; null before the
  /// first.
  DuplicateReport? get report => _report;

  /// The groups with every word of [text] in the name of one of their files.
  List<DuplicateGroup> get groups {
    final all = _report?.groups ?? const <DuplicateGroup>[];
    final words = [
      for (final word in foldName(_text).split(RegExp(r'\s+')))
        if (word.isNotEmpty) word,
    ];
    if (words.isEmpty) return all;
    return [
      for (final group in all)
        if (group.files.any((file) {
          final name = foldName(file.name);
          return words.every(name.contains);
        }))
          group,
    ];
  }

  /// What a file of a group must have in its name; empty for any.
  String get text => _text;

  set text(String value) {
    if (value == _text) return;
    _text = value;
    notifyListeners();
  }

  /// Whether the files are being read.
  bool get isSearching => _stop != null;

  /// How many files were read of how many.
  (int, int) get read => _read;

  /// Whether the last search ended in an error.
  bool get hasFailed => _failed;

  /// The path of the file of [group] to keep: the most used one unless another
  /// was picked.
  String keptOf(DuplicateGroup group) => group.files
      .firstWhere(
        (file) => _picked.contains(file.path),
        orElse: () => group.files.first,
      )
      .path;

  /// Picks the file at [path] as the one of [group] to keep.
  void keep(DuplicateGroup group, String path) {
    _picked
      ..removeAll([for (final file in group.files) file.path])
      ..add(path);
    notifyListeners();
  }

  /// Reads the files of one size and groups the identical ones. What was read
  /// before and did not change is not read again.
  Future<void> find() async {
    if (_disposed || isSearching) return;
    final stop = _stop = DuplicateStop();
    _read = (0, 0);
    _failed = false;
    notifyListeners();
    try {
      await library.ready();
      final report = await library.findDuplicates(
        stop: stop,
        onProgress: (done, total) {
          if (_disposed || (done, total) == _read) return;
          _read = (done, total);
          notifyListeners();
        },
      );
      if (_disposed) return;
      _report = report;
    } on Object catch (error) {
      if (_disposed) return;
      _log.warning('the duplicates could not be looked for: $error');
      _failed = true;
    } finally {
      _stop = null;
      if (!_disposed) notifyListeners();
    }
    // The library may have changed under the search.
    _onChanged();
  }

  /// Ends the search; what was found by then is listed.
  void stop() => _stop?.ask();

  void _onChanged() => unawaited(follow());

  /// Has the groups as the index has their files now: one moved, gone or
  /// written is of its group no more, and a group of one is none.
  Future<void> follow() async {
    if (_following) {
      _followAgain = true;
      return;
    }
    _following = true;
    try {
      do {
        _followAgain = false;
        final report = _report;
        if (_disposed || report == null || report.groups.isEmpty) return;
        final now = await library.queries.byPaths([
          for (final group in report.groups)
            for (final file in group.files) file.path,
        ]);
        if (_disposed) return;
        if (!identical(report, _report)) {
          _followAgain = true;
          continue;
        }
        _report = DuplicateReport(
          groups: [
            for (final group in report.groups)
              if ([
                    for (final file in group.files)
                      if (now[file.path] case final row?
                          when row.size == file.size &&
                              row.modified == file.modified)
                        row,
                  ]
                  case final files when files.length > 1)
                DuplicateGroup(files),
          ],
          unread: report.unread,
          partial: report.partial,
        );
        notifyListeners();
      } while (_followAgain);
    } on Object catch (error) {
      _log.warning('the duplicates could not be read again: $error');
    } finally {
      _following = false;
    }
  }

  @override
  void dispose() {
    _disposed = true;
    _stop?.ask();
    library.removeListener(_onChanged);
    super.dispose();
  }
}
