/// Telling a full disk from any other write error (#1521).
library;

import 'dart:io';

/// The families of operating systems whose error numbers differ.
enum DiskPlatform {
  /// Windows.
  windows,

  /// Linux and Android.
  linux,

  /// macOS and iOS.
  apple;

  /// The platform this process runs on.
  static DiskPlatform get current {
    if (Platform.isWindows) return windows;
    if (Platform.isMacOS || Platform.isIOS) return apple;
    return linux;
  }

  /// The OS error numbers that mean no space or no quota left: on Windows
  /// `ERROR_HANDLE_DISK_FULL` (39) and `ERROR_DISK_FULL` (112); on Linux and
  /// Android `ENOSPC` (28) and `EDQUOT` (122); on Apple systems `ENOSPC` (28)
  /// and `EDQUOT` (69). The numbers mean other things elsewhere: 39 is
  /// `ENOTEMPTY` on Linux, 122 is `ERROR_INSUFFICIENT_BUFFER` on Windows.
  Set<int> get fullCodes => switch (this) {
    windows => const {39, 112},
    linux => const {28, 122},
    apple => const {28, 69},
  };
}

/// Whether [error] says the device ran out of space or quota, read by
/// [platform] (this one's by default).
bool isDiskFull(FileSystemException error, {DiskPlatform? platform}) =>
    isDiskFullCode(error.osError?.errorCode, platform: platform);

/// Whether the OS error number [code] means a full disk on [platform].
bool isDiskFullCode(int? code, {DiskPlatform? platform}) =>
    code != null && (platform ?? DiskPlatform.current).fullCodes.contains(code);
