/// A page of a comic that did not arrive (#1526), in the page's place.
library;

import 'package:flutter/material.dart';
import 'package:niman/src/opds/opds_failure.dart';
import 'package:niman/src/ui/shelf/catalog_probe_text.dart';
import 'package:niman/src/ui/strings.dart';

/// Why [failure] kept a page from arriving, in words: a refused account, a
/// certificate to trust or the network down say what the catalog's own
/// screens say; an answer that was no picture says so.
String comicPageFailureText(OpdsFailure failure) => switch (failure) {
  OpdsProtocolFailure() ||
  OpdsParseFailure() => AppStrings.catalogPageNotPicture,
  _ => catalogFailureText(failure).message,
};

/// What more [failure] has to say, under [comicPageFailureText]: why a
/// certificate is not trusted, or that the catalog signs in another way than
/// by a user and a password.
String? comicPageFailureDetail(OpdsFailure failure) => switch (failure) {
  OpdsProtocolFailure() || OpdsParseFailure() => null,
  _ => catalogFailureText(failure).detail,
};

/// What stands where a page should be when it did not come: why, and
/// **Retry**, which asks for that page alone. The rest of the comic is
/// there to read; it is a box the size of the page, so it shrinks to fit
/// half of a pair on a phone.
final class ComicPageFailure extends StatelessWidget {
  /// The place of a page that [failure] kept away; [onRetry] asks again.
  const new({required this.failure, required this.onRetry, super.key});

  /// What went wrong.
  final OpdsFailure failure;

  /// Asks for the page again.
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 240),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              key: const Key('comic-page-failure'),
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  catalogFailureText(failure).icon,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
                const SizedBox(height: 8),
                Text(
                  comicPageFailureText(failure),
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                if (comicPageFailureDetail(failure) case final detail?)
                  Text(
                    detail,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                const SizedBox(height: 8),
                OutlinedButton(
                  key: const Key('comic-page-retry'),
                  onPressed: onRetry,
                  child: Text(AppStrings.actionRetry),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
