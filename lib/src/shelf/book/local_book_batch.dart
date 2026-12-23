/// Many books of the open library written together, from the Books page's
/// menus and its selection.
library;

import 'package:niman/src/epub/rewrite/epub_rewrite_result.dart';

/// What is said of several books at once, in their companion notes.
abstract interface class LocalBookBatch {
  /// Why the EPUB at [path] would not take a change of its details or its
  /// cover now; null when it would.
  Future<EpubNotRewritten?> rewriteBarOf(String path);

  /// Whether the library annotates: without it there is nothing to write.
  bool get annotates;

  /// Gives each book at [paths] [stars], 1 to 5, or takes them away when
  /// null. Resolves to the paths of the books that could not be written.
  Future<List<String>> rateAll(List<String> paths, int? stars);

  /// Says each book at [paths] was read today — one that has its day keeps
  /// it —, or, when not [read], that it was not. Resolves as [rateAll] does.
  Future<List<String>> markAllRead(List<String> paths, {required bool read});
}
