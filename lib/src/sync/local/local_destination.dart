/// A destination that is a folder on this device (#1493): a folder another
/// tool — Syncthing, Dropbox, OneDrive, Google Drive's desktop app — keeps
/// in sync with the other devices, which Niman syncs the library with the way
/// it does with a WebDAV server.
///
/// It is told from a server by its address: a `file:` URL of the folder
/// (`file:///home/me/Sync/Notes/`), which is what the destination row already
/// holds for a server — no other column, no other table. The rest of the
/// sync does not know the difference: the engine talks to a WebDAV server
/// either way, and for a folder that server is `LocalFolderServer` on the
/// loopback.
library;

/// Whether [url], a destination's address, names a folder on this device.
bool isLocalFolderUrl(String url) => Uri.tryParse(url.trim())?.scheme == 'file';

/// The `file:` URL of the folder at [path], an absolute path.
Uri localFolderUrl(String path) => Uri.directory(path);

/// The absolute path of the folder [url] names, or null when [url] is not a
/// folder's address.
String? localFolderPath(String url) {
  final uri = Uri.tryParse(url.trim());
  if (uri == null || uri.scheme != 'file') return null;
  try {
    final path = uri.toFilePath();
    return path.isEmpty ? null : path;
  } on Object {
    return null;
  }
}
