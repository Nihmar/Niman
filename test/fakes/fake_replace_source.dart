import 'dart:async';

import 'package:niman/src/search/query/search_query.dart';
import 'package:niman/src/search/replace.dart';

/// In-memory [ReplaceSource] for widget tests: records every request and
/// returns the configured preview/report.
base class FakeReplaceSource implements ReplaceSource {
  /// The match notes [previewMatches] returns.
  List<ReplaceMatchNote> preview = [];

  /// The report every [replaceAll] returns.
  ReplaceReport report = const ReplaceReport(
    notesScanned: 2,
    notesChanged: 2,
    occurrences: 5,
    skipped: [],
    failed: [],
  );

  /// Every preview request, in order.
  final List<
    ({
      String term,
      bool caseSensitive,
      ReplaceMode mode,
      String? onlyPath,
      SearchQuery? scope,
    })
  >
  previews = [];

  /// Every replace request, in order.
  final List<
    ({
      String term,
      String replacement,
      bool caseSensitive,
      ReplaceMode mode,
      Set<String>? only,
      SearchQuery? scope,
      Set<String> skip,
    })
  >
  replaceRequests = [];

  /// Whether the preview says it stopped at the limit.
  bool previewCapped = false;

  /// Held while a test wants the preview's read open: [previewStream] waits
  /// on it before its one event, and counts a cancel.
  Completer<void>? previewGate;

  /// How many reads of the preview were cancelled before their end.
  int previewsCancelled = 0;

  @override
  Stream<ReplacePreview> previewStream(
    String term, {
    required bool caseSensitive,
    ReplaceMode mode = ReplaceMode.words,
    String? onlyPath,
    SearchQuery? scope,
    int limit = replacePreviewLimit,
  }) async* {
    previews.add((
      term: term,
      caseSensitive: caseSensitive,
      mode: mode,
      onlyPath: onlyPath,
      scope: scope,
    ));
    var finished = false;
    try {
      final gate = previewGate;
      if (gate != null) {
        yield const ReplacePreview(notes: [], scanned: 1, total: 10);
        await gate.future;
      }
      yield ReplacePreview(
        notes: preview,
        scanned: preview.length,
        total: preview.length,
        done: true,
        capped: previewCapped,
      );
      finished = true;
    } finally {
      if (!finished) previewsCancelled++;
    }
  }

  @override
  Future<List<ReplaceMatchNote>> previewMatches(
    String term, {
    required bool caseSensitive,
    ReplaceMode mode = ReplaceMode.words,
    String? onlyPath,
    SearchQuery? scope,
  }) async {
    previews.add((
      term: term,
      caseSensitive: caseSensitive,
      mode: mode,
      onlyPath: onlyPath,
      scope: scope,
    ));
    return preview;
  }

  @override
  Future<ReplaceReport> replaceAll({
    required String term,
    required String replacement,
    required bool caseSensitive,
    ReplaceMode mode = ReplaceMode.words,
    Set<String>? only,
    SearchQuery? scope,
    Set<String> skip = const {},
    void Function(int done, int total)? onProgress,
  }) async {
    onProgress?.call(1, 2);
    replaceRequests.add((
      term: term,
      replacement: replacement,
      caseSensitive: caseSensitive,
      mode: mode,
      only: only,
      scope: scope,
      skip: skip,
    ));
    return report;
  }
}
