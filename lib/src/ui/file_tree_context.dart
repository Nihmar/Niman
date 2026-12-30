/// Handing a note's file to the OS (issue #76).
///
/// A note is also a file, and sometimes the user wants it where Niman is
/// not: in the file manager, or in whatever application the system opens
/// `.md` with. Both entries sit on the tree row's menu and touch nothing
/// but the OS — the note itself stays open and unchanged.
library;

import 'dart:io';

import 'package:flutter/services.dart';
import 'package:niman/src/core/host_platform.dart';
import 'package:niman/src/core/run_apart.dart';
import 'package:niman/src/core/sealed/plain_copy.dart';
import 'package:niman/src/core/sealed/sealed_files.dart';
import 'package:path/path.dart' as p;
import 'package:url_launcher/url_launcher.dart';

/// What the tree row's OS entries do with a note's file.
enum TreeContextAction {
  /// Shows the file in the OS file manager, selected where the platform
  /// can say which file (Windows always, Linux when a file manager
  /// answers the freedesktop interface).
  openInFileManager,

  /// Hands the file to the OS default application for its type; for a
  /// folder, opens the folder itself in the file manager (#1453), where
  /// [openInFileManager] shows it selected in its parent.
  openInDefaultApp,
}

/// How a [TreeContextAction] ended.
enum TreeContextOutcome {
  /// The OS took the file.
  opened,

  /// Nothing is on disk at that path.
  missing,

  /// The platform has no launcher for the action (Android).
  unsupported,

  /// The launcher was there and refused the file.
  failed,
}

/// The OS calls behind [runTreeContextAction], as one seam.
///
/// Real work on a desktop, subclassed in tests: nothing here can run
/// under `flutter test` without opening a window on the host.
base class OsLauncher {
  /// The launcher every non-test caller gets.
  const new();

  /// Opens [path] with the OS default application for its type.
  ///
  /// On Android through the app's own bridge ([openFileOnAndroid]): a
  /// `file:` URI is not one another app may be handed there.
  ///
  /// An encrypted one is opened as a copy anyone can read, and what the other
  /// program changes in it stays there.
  Future<bool> openFile(String path) async {
    final file = await plainCopy(path);
    return Platform.isAndroid
        ? await openFileOnAndroid(file)
        : await launchUrl(Uri.file(file));
  }

  /// Opens the folder at [path] in the OS file manager, showing what is in
  /// it (#1453).
  Future<bool> openFolder(String path) async {
    final (command, args) = folderOpenCommand(Platform.operatingSystem, path);
    try {
      if (Platform.isLinux) {
        // `xdg-open` may stay up for as long as the file manager does, on
        // some desktops: it is started on its own, and a process that
        // started is a folder that opened.
        await Process.start(command, args, mode: ProcessStartMode.detached);
        return true;
      }
      final opened = await Process.run(command, args);
      // `explorer` reports exit code 1 even when it opens the window (see
      // [revealFile]).
      return Platform.isWindows || opened.exitCode == 0;
    } on ProcessException {
      return false;
    }
  }

  /// Shows [file], a file or a folder, in the OS file manager, selected in
  /// its parent: `explorer /select,`, `open -R` and the freedesktop
  /// `ShowItems` all take a folder as they take a file (#1449).
  Future<bool> revealFile(String file) async {
    final path = await SealedFiles.findPlaceOf(file);
    if (Platform.isWindows) {
      // `explorer` reports exit code 1 even when it opens the window, so
      // its result says nothing: only a failure to start is a failure.
      try {
        await Process.run('explorer', windowsRevealArgs(path));
        return true;
      } on ProcessException {
        return false;
      }
    }
    if (Platform.isMacOS) {
      // Finder opens the folder with the file selected.
      try {
        final shown = await Process.run('open', ['-R', path]);
        return shown.exitCode == 0;
      } on ProcessException {
        return false;
      }
    }
    if (Platform.isLinux) {
      // The freedesktop interface is the only one that can select the
      // file rather than just open its folder; Nautilus, Dolphin, Nemo
      // and Thunar all answer it. Everything else falls back below.
      if (await _showItemsOverDbus(path)) return true;
      try {
        final opened = await Process.run('xdg-open', [p.dirname(path)]);
        return opened.exitCode == 0;
      } on ProcessException {
        return false;
      }
    }
    return false;
  }

  /// Asks the session's file manager to show [path] selected, over the
  /// `org.freedesktop.FileManager1` interface. False when no file
  /// manager answers, or when `dbus-send` is not installed.
  Future<bool> _showItemsOverDbus(String path) async {
    try {
      final shown = await Process.run('dbus-send', [
        '--session',
        '--print-reply',
        '--dest=org.freedesktop.FileManager1',
        '/org/freedesktop/FileManager1',
        'org.freedesktop.FileManager1.ShowItems',
        'array:string:${Uri.file(path)}',
        'string:',
      ]);
      return shown.exitCode == 0;
    } on ProcessException {
      return false;
    }
  }
}

/// The command that opens the folder at [path] in the file manager on the
/// operating system named [os] (`Platform.operatingSystem`), and its
/// arguments (#1453): `explorer` with the path in backslashes, `open`, or
/// `xdg-open`.
(String, List<String>) folderOpenCommand(String os, String path) =>
    switch (os) {
      'windows' => ('explorer', [path.replaceAll('/', r'\')]),
      'macos' => ('open', [path]),
      _ => ('xdg-open', [path]),
    };

/// The arguments `explorer` is handed to reveal [path]: the switch and the
/// path as two tokens, the path in backslashes.
///
/// As one token (`/select,C:\dir with space\file`) a path with a space makes
/// the process layer quote the whole argument, and `explorer` no longer reads
/// its `/select,` switch — the folder does not open with the file selected,
/// which is what a non-`.md` file in a folder with a space ran into (#510).
/// A library-relative path keeps its forward slashes through `join`, and
/// `explorer` takes only backslashes.
List<String> windowsRevealArgs(String path) => [
  '/select,',
  path.replaceAll('/', r'\'),
];

/// The channel the Android side opens a library file in another app over.
const MethodChannel _openChannel = MethodChannel('niman/open');

/// Hands the file at [path] to the Android app that opens its type, through
/// a `content://` URI the app's FileProvider names for it (#1109).
///
/// False when the file is gone, the provider will not name it, or no app
/// opens its type: the caller says so, and nothing else changes.
Future<bool> openFileOnAndroid(
  String path, {
  MethodChannel channel = _openChannel,
}) async {
  try {
    return await channel.invokeMethod<bool>('openFile', {'path': path}) ??
        false;
  } on PlatformException {
    return false;
  } on MissingPluginException {
    return false;
  }
}

/// Whether this platform can show a file in a file manager.
///
/// Desktop only: Android has no file manager to select a path in.
bool get supportsTreeContextActions => HostPlatform.isDesktop;

/// Whether this platform can hand a file to the application the system
/// opens it with: the desktops, and Android through its FileProvider.
bool get supportsOpenInDefaultApp =>
    supportsTreeContextActions || Platform.isAndroid;

/// Whether this platform can open a folder in a file manager: the desktops.
///
/// Android cannot: the FileProvider names a file by a `content://` URI for
/// the app that opens its type, and no file manager is promised to read one
/// as a folder (`file:` URIs are barred since Android 7). Decided in #1453.
bool get supportsOpenFolder => supportsTreeContextActions;

/// Runs [action] on the file or folder at [absolutePath], through
/// [launcher].
///
/// Reports rather than throws: every outcome but [TreeContextOutcome.opened]
/// is something the user is told about, and none of them leaves the note
/// in a different state than before.
Future<TreeContextOutcome> runTreeContextAction(
  String absolutePath,
  TreeContextAction action, {
  OsLauncher launcher = const OsLauncher(),
}) async {
  final supported = switch (action) {
    TreeContextAction.openInFileManager => supportsTreeContextActions,
    TreeContextAction.openInDefaultApp => supportsOpenInDefaultApp,
  };
  if (!supported) return TreeContextOutcome.unsupported;
  // Off the UI isolate like every other stat in the app: the library may
  // sit on a network share, where one `existsSync` is a round trip.
  // A file or a folder: both rows carry the entries (#1449).
  final type = await runApart(() => FileSystemEntity.typeSync(absolutePath));
  if (type == FileSystemEntityType.notFound) return TreeContextOutcome.missing;
  final folder = type == FileSystemEntityType.directory;
  if (folder &&
      action == TreeContextAction.openInDefaultApp &&
      !supportsOpenFolder) {
    return TreeContextOutcome.unsupported;
  }
  final opened = switch (action) {
    TreeContextAction.openInFileManager => await launcher.revealFile(
      absolutePath,
    ),
    TreeContextAction.openInDefaultApp when folder => await launcher.openFolder(
      absolutePath,
    ),
    TreeContextAction.openInDefaultApp => await launcher.openFile(absolutePath),
  };
  return opened ? TreeContextOutcome.opened : TreeContextOutcome.failed;
}
