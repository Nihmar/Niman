import 'dart:async';
import 'dart:isolate';

import 'package:niman/src/core/sealed/sealed_files.dart';

/// [Isolate.run], with the encrypted folders this isolate has: an isolate
/// started without them would find no file in an unlocked library.
///
/// Every isolate of the app starts here or with [inApart]
/// (`test/unit/sealed_files_test.dart` looks).
Future<R> runApart<R>(FutureOr<R> Function() job, {String? debugName}) {
  final roots = SealedFiles.roots;
  if (roots.isEmpty) return Isolate.run(job, debugName: debugName);
  return Isolate.run(() {
    SealedFiles.roots = roots;
    return job();
  }, debugName: debugName);
}

/// [main], for `Isolate.spawn`, with the encrypted folders this isolate has.
FutureOr<void> Function(T message) inApart<T>(
  FutureOr<void> Function(T message) main,
) {
  final roots = SealedFiles.roots;
  if (roots.isEmpty) return main;
  return (message) {
    SealedFiles.roots = roots;
    return main(message);
  };
}
