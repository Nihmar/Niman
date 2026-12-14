/// A download that did not come (#1521).
library;

import 'dart:ui' show VoidCallback;

import 'package:meta/meta.dart';
import 'package:niman/src/opds/opds_failure.dart';

/// Why a book was not downloaded, said by the library's books to whoever is
/// listening — the app, wherever the user is by then. A cancel is not one.
@immutable
final class BookDownloadFailure {
  /// The book [title] failed with [failure]; [retry], when trying again
  /// makes sense, starts it again.
  const new({required this.title, required this.failure, this.retry});

  /// The entry's title.
  final String title;

  /// Why: typed, with no address in it.
  final OpdsFailure failure;

  /// Starts the download again, or null where that cannot help: a refused
  /// password, a certificate to trust, a full disk.
  final VoidCallback? retry;
}
