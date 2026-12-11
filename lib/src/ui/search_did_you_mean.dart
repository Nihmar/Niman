import 'package:flutter/material.dart';
import 'package:niman/src/ui/search_suggestions.dart';
import 'package:niman/src/ui/strings.dart';

/// "Did you mean **receive**?" under the query box, over the results
/// (#1503): the query as it would be corrected, with the words that were
/// replaced in bold; a tap puts it in the box and runs it.
final class SearchDidYouMean extends StatelessWidget {
  /// Offers [mean]; [onTap] is called with its text.
  const new({required this.mean, required this.onTap, super.key});

  /// The correction.
  final DidYouMean mean;

  /// Called with the corrected query when the line is tapped.
  final void Function(String text) onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final style = theme.textTheme.bodyMedium;
    final label = AppStrings.searchDidYouMean(mean.text);
    // The text sits inside the sentence wherever the language puts it.
    final at = label.indexOf(mean.text);
    final spans = <InlineSpan>[];
    if (at < 0) {
      spans.add(TextSpan(text: label));
    } else {
      spans.add(TextSpan(text: label.substring(0, at)));
      var from = 0;
      for (final span in mean.changed) {
        spans
          ..add(TextSpan(text: mean.text.substring(from, span.start)))
          ..add(
            TextSpan(
              text: mean.text.substring(span.start, span.end),
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: theme.colorScheme.primary,
              ),
            ),
          );
        from = span.end;
      }
      spans
        ..add(TextSpan(text: mean.text.substring(from)))
        ..add(TextSpan(text: label.substring(at + mean.text.length)));
    }
    return InkWell(
      key: const Key('search-did-you-mean'),
      onTap: () => onTap(mean.text),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
        child: Row(
          children: [
            Icon(
              Icons.spellcheck,
              size: 18,
              color: theme.colorScheme.onSurfaceVariant,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text.rich(TextSpan(children: spans), style: style),
            ),
          ],
        ),
      ),
    );
  }
}
