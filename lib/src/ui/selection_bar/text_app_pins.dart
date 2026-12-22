import 'package:niman/src/core/json_file.dart';
import 'package:niman/src/core/logging.dart';

/// Where the pinned apps are kept.
///
/// An interface so a widget test keeps them in memory.
abstract interface class TextAppPins {
  /// The ids of the pinned apps (`TextApp.id`), oldest pin first.
  Future<List<String>> read();

  /// Keeps [ids].
  Future<void> write(List<String> ids);
}

/// The pins of this device, in `<application support>/text-apps.json`.
///
/// A file of the device, as `outside-books.json` is, and not a library's
/// setting: what is pinned is an app installed here. One that is uninstalled
/// keeps its pin, for when it comes back.
final class FileTextAppPins implements TextAppPins {
  /// The pins kept in the folder [directory] gives.
  new(Future<String> Function() directory)
    : _file = JsonFile(directory, fileName);

  /// The file's name.
  static const String fileName = 'text-apps.json';

  static const String _pinned = 'pinned';

  static const AppLogger _log = AppLogger(name: 'text-apps');

  final JsonFile _file;

  /// The write under way: two pins in a row land in the order they were made.
  Future<void> _writing = Future<void>.value();

  @override
  Future<List<String>> read() async {
    try {
      final json = await _file.read();
      if (json case {_pinned: final List<Object?> ids}) {
        return [
          for (final id in ids)
            if (id is String) id,
        ];
      }
    } on Object catch (error) {
      _log.warning('the pinned apps could not be read: $error');
    }
    return const [];
  }

  @override
  Future<void> write(List<String> ids) => _writing = _writing.then((_) async {
    try {
      await _file.write({_pinned: ids});
    } on Object catch (error) {
      _log.warning('the pinned apps could not be kept: $error');
    }
  });
}
