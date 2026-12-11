/// The one [LocalFolderServer] a library's sync keeps while its destination
/// is a folder on this device (#1493).
library;

import 'package:niman/src/sync/local/local_folder_server.dart';

/// Starts the server of a folder when a run needs it and keeps it for the
/// runs after, until the folder changes or the sync ends.
final class LocalFolderHost {
  /// A host with nothing started yet.
  new();

  LocalFolderServer? _server;

  /// The server of the folder at [folder], started now when there is none;
  /// throws [LocalFolderMissing] when the folder is not there to start one.
  Future<LocalFolderServer> serve(String folder) async {
    final current = _server;
    if (current != null && !current.closed && current.folder == folder) {
      return current;
    }
    await current?.close();
    _server = null;
    return _server = await LocalFolderServer.start(folder);
  }

  /// Stops the server there is.
  Future<void> close() async {
    final server = _server;
    _server = null;
    await server?.close();
  }
}
