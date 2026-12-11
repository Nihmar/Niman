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
    ({String term, bool caseSensitive, ReplaceMode mode, String? onlyPath})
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
      Set<String> skip,
    })
  >
  replaceRequests = [];

  @override
  Future<List<ReplaceMatchNote>> previewMatches(
    String term, {
    required bool caseSensitive,
    ReplaceMode mode = ReplaceMode.words,
    String? onlyPath,
  }) async {
    previews.add((
      term: term,
      caseSensitive: caseSensitive,
      mode: mode,
      onlyPath: onlyPath,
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
    Set<String> skip = const {},
  }) async {
    replaceRequests.add((
      term: term,
      replacement: replacement,
      caseSensitive: caseSensitive,
      mode: mode,
      only: only,
      skip: skip,
    ));
    return report;
  }
}
