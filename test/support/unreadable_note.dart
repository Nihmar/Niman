// A note the walk lists and nothing can read, the same on every host: what a
// permission error or a dying disk would be, made without `chmod`.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Makes [path] a file that is listed and cannot be read, until the test
/// ends: a Unix socket where there are such, and a file locked by another
/// handle where Windows locks are mandatory. A file already there is replaced.
Future<void> makeUnreadable(String path) async {
  if (!Platform.isWindows) {
    // A socket is bound only where nothing is.
    final there = File(path);
    if (await there.exists()) await there.delete();
    final server = await ServerSocket.bind(
      InternetAddress(path, type: InternetAddressType.unix),
      0,
    );
    addTearDown(server.close);
    return;
  }
  await File(path).writeAsString('# Locked\n\nnobody reads this\n');
  final handle = await File(path).open(mode: FileMode.append);
  await handle.lock();
  addTearDown(() async {
    await handle.unlock();
    await handle.close();
  });
}
