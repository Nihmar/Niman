/// A download that was cancelled (#1521).
library;

/// What `BookDownload.result` throws when the download was cancelled: not a
/// failure of the catalog, the network or the disk, and nothing is left on
/// disk.
final class DownloadCancelled implements Exception {
  /// A cancelled download.
  const new();

  @override
  String toString() => 'DownloadCancelled()';
}
