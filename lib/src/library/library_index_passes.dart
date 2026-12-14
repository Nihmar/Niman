/// The passes that fill the index behind an open library: the first read of
/// its notes, and the stems made again when the languages change (#1068,
/// #1508).
library;

import 'dart:io';

import 'package:niman/src/core/logging.dart';
import 'package:niman/src/db/indexer.dart';
import 'package:niman/src/library/index_progress_throttle.dart';
import 'package:niman/src/library/indexing_status.dart';
import 'package:niman/src/search/tokens/stem_languages.dart';

/// Runs the index's long passes with their progress on screen.
final class LibraryIndexPasses {
  /// Passes that report to [_progress], and ask [_changed] to redraw once
  /// one has ended.
  const new(this._progress, this._changed);

  final IndexProgressThrottle _progress;
  final void Function() _changed;

  static const AppLogger _log = AppLogger(name: 'session');

  /// Reads the notes of a library whose first index wrote the tree alone
  /// (`Indexer.indexTreeFirst`), through [rescan], once it is open.
  ///
  /// Reported while it runs: the walk is long enough to be worth watching,
  /// and reporting costs a message per note.
  Future<void> readContents(Indexer indexer, Future<void>? Function() rescan) {
    return _report(indexer, () async {
      _log.info('first index: reading the notes');
      IndexingStatus.contentOwed.value = true;
      try {
        await rescan();
      } finally {
        IndexingStatus.contentOwed.value = false;
      }
      _log.info('first index complete');
    });
  }

  /// Sets the languages the notes of the library are stemmed in from its
  /// spell-check [dictionaries], and says whether the stems in the index were
  /// made with other stemmers, so that [restem] has a pass to run.
  Future<bool> useLanguages(Indexer indexer, List<String> dictionaries) =>
      indexer.setStemLanguages(
        libraryStemLanguages(dictionaries, systemLocale: Platform.localeName),
      );

  /// Makes the stems of the notes again when the languages changed: the
  /// notes are read as a first index reads them, with the same line in the
  /// tree's footer, and Search answers meanwhile from the stems it has.
  /// [stopped] ends it when the library is closed; the next open resumes it.
  Future<void> restem(
    String root,
    Indexer indexer, {
    required bool Function() stopped,
  }) {
    return _report(indexer, () async {
      try {
        await indexer.restemNotes(root, stopped: stopped);
      } on Object catch (error) {
        // The pass resumes from its cursor at the next open.
        _log.error('stems: the pass failed: $error');
      }
    });
  }

  Future<void> _report(Indexer indexer, Future<void> Function() pass) async {
    try {
      indexer.onProgress = _progress.report;
      await pass();
    } on Object catch (error) {
      // The periodic rescan finds what is still missing and reads it.
      _log.error('index pass failed: $error');
    } finally {
      indexer.onProgress = null;
      _progress.end();
      _changed();
    }
  }
}
