/// What the app hands the Apple widgets (#1495).
///
/// WidgetKit draws a widget in an extension, with no Dart engine, so the app
/// pushes it finished payloads — the JSON the Android providers read — and it
/// only renders. They are files in the App Group's container, written by the
/// plugin over `niman/widgets` (`WidgetBridge.swift`) and read by the
/// extension (`apple/NimanWidgets/`). The layout, and the keys the extension
/// reads:
///
/// - `widgets/index.json`: `{"libraries": [{"path", "name", "dir",
///   "current"}], "language"}`;
/// - `widgets/<dir>/todo.json`, `study.json`: a library's payloads;
/// - `widgets/<dir>/notes.json`: `{"notes": [{"path", "title", "file"}]}` and
///   `widgets/<dir>/<file>`: one note's payload.
///
/// `<dir>` is `lib-` and the library's path hashed (FNV-1a), so a path with
/// odd characters is never a folder name.
library;

import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:niman/src/core/logging.dart';
import 'package:niman/src/core/sealed/device_folders.dart';
import 'package:path/path.dart' as p;

/// The widget kinds the extension declares (`apple/NimanWidgets/`).
const String appleTodoWidgetKind = 'NimanTodoWidget';

/// The kind of the Note widget.
const String appleNoteWidgetKind = 'NimanNoteWidget';

/// The kind of the Study widget.
const String appleStudyWidgetKind = 'NimanStudyWidget';

/// The file the widget extension keeps the notes its Note widgets are set to
/// in: `{"notes": ["<dir>/<file>", ...]}`. Only the extension can read its
/// own configurations, so it writes them down for the app to read.
const String appleConfiguredNotesFile = 'configured-notes.json';

/// The folder of [library]'s files under `widgets/`.
String appleLibraryDir(String library) {
  var hash = 0x811C9DC5;
  for (final unit in library.codeUnits) {
    hash = ((hash ^ unit) * 0x01000193) & 0xFFFFFFFF;
  }
  return 'lib-${hash.toRadixString(16).padLeft(8, '0')}';
}

/// The file of the note at [notePath] under its library's folder.
String appleNoteFile(String notePath) =>
    'n-${appleLibraryDir(notePath).substring(4)}.json';

/// Where the files go, and which widgets are placed.
abstract interface class AppleWidgetStore {
  /// The kinds of the widgets placed on a home screen or the desktop; empty
  /// when none is, or where there are no widgets.
  Future<Set<String>> placed();

  /// Writes [files] — text by path under `widgets/` — and has the widgets
  /// drawn again; false when it could not.
  Future<bool> publish(Map<String, String> files);

  /// The text of the file at [path] under `widgets/`, or null.
  Future<String?> read(String path);
}

/// The store of the platform: the plugin's on iOS and macOS, none elsewhere.
AppleWidgetStore createAppleWidgetStore({bool? isApple}) {
  if (isApple ?? (Platform.isIOS || Platform.isMacOS)) {
    return const PlatformAppleWidgetStore();
  }
  return const NoAppleWidgetStore();
}

/// No widgets: nothing is placed, nothing is written.
final class NoAppleWidgetStore implements AppleWidgetStore {
  /// Creates the store.
  const new();

  @override
  Future<Set<String>> placed() async => const <String>{};

  @override
  Future<bool> publish(Map<String, String> files) async => false;

  @override
  Future<String?> read(String path) async => null;
}

/// The plugin's store, over the `niman/widgets` method channel.
final class PlatformAppleWidgetStore implements AppleWidgetStore {
  /// Creates the store; [_channel] is injected in tests.
  const new({this._channel});

  final MethodChannel? _channel;

  MethodChannel get _widgets =>
      _channel ?? const MethodChannel('niman/widgets');

  @override
  Future<Set<String>> placed() async {
    try {
      final kinds = await _widgets.invokeListMethod<String>('placed');
      return {...?kinds};
    } on MissingPluginException {
      return const <String>{};
    } on PlatformException {
      return const <String>{};
    }
  }

  @override
  Future<bool> publish(Map<String, String> files) async {
    try {
      await _widgets.invokeMethod<void>('publish', {'files': files});
      return true;
    } on MissingPluginException {
      return false;
    } on PlatformException catch (error) {
      const AppLogger(name: 'widgets').warning('publish failed ($error)');
      return false;
    }
  }

  @override
  Future<String?> read(String path) async {
    try {
      return await _widgets.invokeMethod<String>('read', path);
    } on MissingPluginException {
      return null;
    } on PlatformException {
      return null;
    }
  }
}

/// A note the Note widget can show.
typedef AppleWidgetNote = ({String path, String title, String payload});

/// Writes the widgets' files for the library the app has open, keeping the
/// other libraries' as they are.
///
/// Publishes one after another: each reads the index, changes its library's
/// entry and writes it back with the files, so two at once would lose one.
final class AppleWidgetPublisher {
  /// Creates the publisher over [store] (the platform's by default).
  new({AppleWidgetStore? store}) : store = store ?? createAppleWidgetStore();

  /// Where the files go.
  final AppleWidgetStore store;

  Future<void> _tail = Future<void>.value();

  /// What the files held when this publisher last wrote them: a file that
  /// would be written as it is stays, and the widgets are not drawn again
  /// for it.
  final Map<String, String> _written = {};

  /// Writes the todo, Study and note payloads that are not null for the
  /// library at [library] (named [name]), in the app's [language].
  ///
  /// A null payload leaves that file as it was; [notes] replaces the list the
  /// Note widget chooses from.
  Future<void> publish({
    required String library,
    required String name,
    String? language,
    String? todo,
    String? study,
    List<AppleWidgetNote>? notes,
  }) {
    final run = _tail.then(
      (_) => _publish(library, name, language, todo, study, notes),
    );
    _tail = run.then<void>((_) {}, onError: (Object _) {});
    return run;
  }

  Future<void> _publish(
    String library,
    String name,
    String? language,
    String? todo,
    String? study,
    List<AppleWidgetNote>? notes,
  ) async {
    final dir = appleLibraryDir(library);
    // They are kept in the clear: nothing of an encrypted library is.
    if (DeviceFolders.sealedLibrary != null) {
      await _blank(dir, await _index(library, name, dir, language));
      return;
    }
    final files =
        <String, String>{
          'index.json': await _index(library, name, dir, language),
          'todo.json': ?todo,
          'study.json': ?study,
        }.map(
          (path, text) =>
              MapEntry(path == 'index.json' ? path : '$dir/$path', text),
        );
    if (notes != null) {
      files['$dir/notes.json'] = jsonEncode({
        'notes': [
          for (final note in notes)
            {
              'path': note.path,
              'title': note.title,
              'file': appleNoteFile(note.path),
            },
        ],
      });
      for (final note in notes) {
        files['$dir/${appleNoteFile(note.path)}'] = note.payload;
      }
    }
    files.removeWhere((path, text) => _written[path] == text);
    if (files.isEmpty) return;
    if (await store.publish(files)) _written.addAll(files);
  }

  /// Leaves the widgets of the library in [dir] with nothing to show, the
  /// notes handed over before it was encrypted too.
  Future<void> _blank(String dir, String index) async {
    final notes = switch (jsonDecode(
      await store.read('$dir/notes.json') ?? '{}',
    )) {
      {'notes': final List<Object?> notes} => notes,
      _ => const <Object?>[],
    };
    final files = {
      'index.json': index,
      '$dir/todo.json': '',
      '$dir/study.json': '',
      '$dir/notes.json': jsonEncode({'notes': <Object?>[]}),
      for (final note in notes)
        if (note case {'file': final String file}) '$dir/$file': '',
    }..removeWhere((path, text) => _written[path] == text);
    if (files.isNotEmpty && await store.publish(files)) _written.addAll(files);
  }

  /// The index with [library] set as the current one.
  Future<String> _index(
    String library,
    String name,
    String dir,
    String? language,
  ) async {
    final others = <Map<String, Object?>>[];
    String? kept;
    final raw = await store.read('index.json');
    if (raw != null) {
      try {
        final decoded = jsonDecode(raw);
        if (decoded is Map) {
          kept = decoded['language'] as String?;
          for (final entry
              in decoded['libraries'] as List<Object?>? ?? const []) {
            if (entry is Map && entry['path'] != library) {
              others.add({
                'path': entry['path'],
                'name': entry['name'],
                'dir': entry['dir'],
                'current': false,
              });
            }
          }
        }
      } on FormatException {
        // A file that does not parse is written again.
      }
    }
    return jsonEncode({
      'libraries': [
        {'path': library, 'name': name, 'dir': dir, 'current': true},
        ...others,
      ],
      'language': ?(language ?? kept),
    });
  }

  /// The name a library goes by in the widgets' picker.
  static String nameOf(String library) {
    final base = p.basename(library);
    return base.isEmpty ? library : base;
  }
}
