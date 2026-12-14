import 'dart:async';

import 'package:flutter/material.dart';
import 'package:niman/src/library/session.dart';
import 'package:niman/src/opds/download/book_download_failure.dart';
import 'package:niman/src/opds/library_books.dart';
import 'package:niman/src/ui/shelf/catalog_probe_text.dart';
import 'package:niman/src/ui/strings.dart';

/// Says a download that failed, wherever the user is by then (#1521): a snack
/// bar with the book's title and the reason, and **Retry** where trying again
/// may help. A cancel says nothing, and a book that came says nothing: its
/// row does.
///
/// It listens to the library's books, not to the Shelf, which may be out of
/// sight — and follows the library when another is opened. [context] is asked
/// for only once [mounted] says the shell is still there.
final class DownloadNotices {
  /// Notices for [session]'s library, shown over [context]'s messenger.
  new({required this.session, required this.context, required this.mounted}) {
    _events = session.events.listen((_) => _follow());
    _follow();
  }

  /// The open library.
  final LibrarySession session;

  /// Where the notices are shown.
  final BuildContext Function() context;

  /// Whether [context] is still there.
  final bool Function() mounted;

  late final StreamSubscription<int> _events;
  LibraryBooks? _books;
  StreamSubscription<BookDownloadFailure>? _failures;

  void _follow() {
    final books = session.librarySettings.books;
    if (identical(books, _books)) return;
    unawaited(_failures?.cancel());
    _books = books;
    _failures = books?.failures.listen(_show);
  }

  void _show(BookDownloadFailure failure) {
    if (!mounted()) return;
    final messenger = ScaffoldMessenger.maybeOf(context());
    if (messenger == null) return;
    final retry = failure.retry;
    messenger.showSnackBar(
      SnackBar(
        key: const Key('download-failed'),
        // Said in passing: the row still offers the download.
        persist: false,
        content: Text(
          AppStrings.catalogDownloadFailed(
            failure.title,
            downloadFailureReason(failure.failure),
          ),
        ),
        action: retry == null
            ? null
            : SnackBarAction(
                key: const Key('download-retry'),
                label: AppStrings.actionRetry,
                onPressed: retry,
              ),
      ),
    );
  }

  /// Stops listening.
  void dispose() {
    unawaited(_events.cancel());
    unawaited(_failures?.cancel());
  }
}
