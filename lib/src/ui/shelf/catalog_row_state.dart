import 'package:meta/meta.dart';
import 'package:niman/src/opds/opds_entry.dart';

/// What a catalog entry's row says and offers (#1521): one of the final
/// classes below. The row draws it; the download engine, when it is wired,
/// answers the ones that depend on it ([CatalogInLibrary],
/// [CatalogDownloading]) through `CatalogDownloads`.
@immutable
sealed class CatalogRowState {
  const new();

  /// The state of [entry] when nothing is known of the library or of a
  /// download: protected, offered, or with no format Niman opens.
  ///
  /// An entry is offered as soon as one of its formats opens in Niman and
  /// is not protected: a book listed in an Adobe DRM edition and in a clean
  /// one is the clean one's. One with no file Niman opens that the catalog
  /// serves page by page is read online (#1526), whatever its files are.
  static CatalogRowState of(OpdsEntry entry) {
    if (entry.openable.isNotEmpty) return const CatalogDownloadable();
    if (entry.pageStream != null) return const CatalogOnlineOnly();
    return entry.isProtected
        ? const CatalogProtected()
        : const CatalogNoOpenFormat();
  }
}

/// The book can be downloaded: **Download**.
final class CatalogDownloadable extends CatalogRowState {
  /// See [CatalogRowState.new].
  const new();
}

/// The book is a file of the library already: **In the library**, and
/// **Read** to open it.
final class CatalogInLibrary extends CatalogRowState {
  /// The book kept at [path], library-relative.
  const new(this.path);

  /// Where it is.
  final String path;
}

/// The book is being downloaded: **Downloading n%** and **Cancel**.
final class CatalogDownloading extends CatalogRowState {
  /// A download [progress] of the way (0 to 1), or null while the size is
  /// not known.
  const new(this.progress);

  /// How much of it is there.
  final double? progress;
}

/// There is no file to download, but the catalog serves the pages one by
/// one: **Read online** (#1526).
final class CatalogOnlineOnly extends CatalogRowState {
  /// See [CatalogRowState.new].
  const new();
}

/// The only formats are protected by Adobe or LCP DRM: shown, never
/// downloaded, and it says why.
final class CatalogProtected extends CatalogRowState {
  /// See [CatalogRowState.new].
  const new();
}

/// The entry offers formats, none of which opens in Niman and none of
/// which is protected: an AZW3, say.
final class CatalogNoOpenFormat extends CatalogRowState {
  /// See [CatalogRowState.new].
  const new();
}
