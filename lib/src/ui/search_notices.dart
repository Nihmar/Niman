import 'package:flutter/material.dart';
import 'package:niman/src/search/search_repo.dart';
import 'package:niman/src/ui/search_did_you_mean.dart';
import 'package:niman/src/ui/search_inside_words_notice.dart';
import 'package:niman/src/ui/search_scan_bar.dart';
import 'package:niman/src/ui/search_suggestions.dart';

/// What stands between the search box and its results: how they were found
/// (#1504), how far a scan has got (#1038), a correction of the query (#1503)
/// and the line of a query that is out. Nothing, when none of them is.
final class SearchNotices extends StatelessWidget {
  /// Creates the lines of the query on screen.
  const new({
    required this.hidden,
    required this.insideWords,
    required this.hasHits,
    required this.scan,
    required this.mean,
    required this.busy,
    required this.onContains,
    required this.onStop,
    required this.onMean,
    super.key,
  });

  /// Whether the lines are left out, as in replace mode, which has a panel of
  /// its own.
  final bool hidden;

  /// Whether the results are a word search's retry, or the offer of one.
  final InsideWords insideWords;

  /// Whether there are results: a retry that found nothing has no line.
  final bool hasHits;

  /// How far a scan has got, while it runs.
  final ContainsProgress? scan;

  /// The corrected query, when there is one.
  final DidYouMean? mean;

  /// Whether a query is out and the results are the previous one's.
  final bool busy;

  /// Looks for the query in Contains mode.
  final VoidCallback onContains;

  /// Ends the scan.
  final VoidCallback onStop;

  /// Puts the corrected query in the box.
  final ValueChanged<String> onMean;

  @override
  Widget build(BuildContext context) => hidden
      ? const SizedBox.shrink()
      : Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (insideWords != InsideWords.off &&
                (scan != null || hasHits || insideWords == InsideWords.offer))
              SearchInsideWordsNotice(
                offer: insideWords == InsideWords.offer,
                onSearch: onContains,
              ),
            if (scan case final scan?)
              SearchScanBar(scan: scan, onStop: onStop),
            if (mean case final mean?)
              SearchDidYouMean(mean: mean, onTap: onMean),
            if (busy)
              const LinearProgressIndicator(
                key: Key('search-busy'),
                minHeight: 2,
              ),
          ],
        );
}
