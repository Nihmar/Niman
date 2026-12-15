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
  new(this._progress, this._changed);

  final IndexProgressThrottle _progress;
  final void Function() _changed;

  static const AppLogger _log = AppLogger(name: 'session');

  /// Reads the notes of a library whose first index wrote the tree alone
  /// (`Indexer.indexTreeFirst`), through [rescan], once it is open.
  ///
  /// Reported while it runs: the walk is long enough to be worth watching,
  /// and reporting costs a message per note.
  Future<void> readContents(Indexer indexer, Future<void>? Function() rescan) =>
      _report(indexer, rescan, contents: true);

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
  }) async {
    // Nothing owed is no pass: no progress to show, nothing to redraw.
    try {
      if (!await indexer.restemOwed) return;
    } on Object catch (error) {
      // The index was closed with the library: the next open asks again.
      _log.warning('stems: not known whether a pass is owed: $error');
      return;
    }
    // A pass that fails resumes from its cursor at the next open.
    return await _report(
      indexer,
      () => indexer.restemNotes(root, stopped: stopped),
    );
  }

  /// The end of the passes asked for so far: they run one after the other,
  /// for they share the indexer's one progress callback, which the first to
  /// end would clear for the one still running.
  Future<void> _line = Future<void>.value();
  int _waiting = 0;

  Future<void> _report(
    Indexer indexer,
    Future<void>? Function() pass, {
    bool contents = false,
  }) {
    // One that finds the line empty starts at once, as it did before there was
    // a line: a pass that began a turn later would end after what asked for it
    // has gone on.
    final start = _waiting == 0
        ? _run(indexer, pass, contents: contents)
        : _line.then((_) => _run(indexer, pass, contents: contents));
    _waiting++;
    return _line = start.whenComplete(() => _waiting--);
  }

  Future<void> _run(
    Indexer indexer,
    Future<void>? Function() pass, {
    required bool contents,
  }) async {
    try {
      indexer.onProgress = _progress.report;
      if (contents) {
        _log.info('first index: reading the notes');
        IndexingStatus.contentOwed.value = true;
      }
      await pass();
      if (contents && !indexer.closing) _log.info('first index complete');
    } on Object catch (error) {
      // The periodic rescan finds what is still missing and reads it.
      _log.error('index pass failed: $error');
    } finally {
      if (contents) IndexingStatus.contentOwed.value = false;
      indexer.onProgress = null;
      _progress.end();
      _changed();
    }
  }
}
