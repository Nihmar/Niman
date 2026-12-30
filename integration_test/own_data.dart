// What every integration file starts with: the real app runs here, on a real
// device, and must not find the data of the Niman installed on it.
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';

/// Gives the app a folder of its own in place of the platform's, for this
/// file's tests, and lets its window close after them.
void useOwnData() {
  final dir = Directory.systemTemp.createTempSync('niman_integration_');
  PathProviderPlatform.instance = _OwnFolders(dir.path);
  tearDownAll(() {
    // The databases may still be open: Windows deletes no open file, and a
    // folder left in the temporary one is no failure.
    try {
      dir.deleteSync(recursive: true);
    } on FileSystemException {
      // Left to the system.
    }
    // The tool ends the app with a signal, and the Linux runner asks for the
    // notes first (`niman/session`): nothing answers once the app's widgets
    // are gone.
    const MethodChannel('niman/session')
        .setMethodCallHandler((_) async => null);
  });
}

final class _OwnFolders extends PathProviderPlatform {
  new(this._dir);

  final String _dir;

  @override
  Future<String?> getApplicationSupportPath() async => _dir;

  @override
  Future<String?> getApplicationDocumentsPath() async => _dir;

  @override
  Future<String?> getApplicationCachePath() async => _dir;

  @override
  Future<String?> getTemporaryPath() async => _dir;
}
