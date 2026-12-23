import 'dart:ffi';
import 'dart:io';

import 'package:ffi/ffi.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

/// Runs [body] in a process whose temp folder is not there, so that code that
/// makes a file in it fails, on whichever isolate it runs: `IOOverrides` hold
/// for one isolate, and a watcher may be late or miss a file that came and
/// went.
///
/// The system's temp folder is read from the environment each time it is
/// asked for, and the environment is the process's. A test file has a process
/// of its own.
Future<T> withoutTempFolder<T>(Future<T> Function() body) async {
  final missing = p.join(Directory.systemTemp.path, 'niman-no-such-folder');
  const names = ['TMPDIR', 'TMP', 'TEMP'];
  final before = {for (final name in names) name: Platform.environment[name]};
  for (final name in names) {
    _setVariable(name, missing);
  }
  try {
    expect(p.equals(Directory.systemTemp.path, missing), isTrue);
    return await body();
  } finally {
    before.forEach(_setVariable);
    expect(Directory(missing).existsSync(), isFalse);
  }
}

/// Sets the process's variable [name], or removes it when [value] is null.
void _setVariable(String name, String? value) => using((arena) {
  if (Platform.isWindows) {
    final set = DynamicLibrary.open('kernel32.dll')
        .lookupFunction<
          Int32 Function(Pointer<Utf16>, Pointer<Utf16>),
          int Function(Pointer<Utf16>, Pointer<Utf16>)
        >('SetEnvironmentVariableW');
    set(
      name.toNativeUtf16(allocator: arena),
      value?.toNativeUtf16(allocator: arena) ?? nullptr,
    );
    return;
  }
  final process = DynamicLibrary.process();
  if (value == null) {
    process.lookupFunction<
      Int32 Function(Pointer<Utf8>),
      int Function(Pointer<Utf8>)
    >('unsetenv')(name.toNativeUtf8(allocator: arena));
    return;
  }
  process.lookupFunction<
    Int32 Function(Pointer<Utf8>, Pointer<Utf8>, Int32),
    int Function(Pointer<Utf8>, Pointer<Utf8>, int)
  >('setenv')(
    name.toNativeUtf8(allocator: arena),
    value.toNativeUtf8(allocator: arena),
    1,
  );
});
