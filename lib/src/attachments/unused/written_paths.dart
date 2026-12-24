/// The paths written in a text before the name of a file, and which of two
/// files of that name they mean (#1582).
library;

import 'dart:convert';

import 'package:niman/src/attachments/unused/names_in_text.dart';
import 'package:niman/src/attachments/unused/text_names.dart';

/// How much of a line before a name is looked at: a path no file system
/// takes, and more.
const int longestPath = 1024;

/// What [text] has before each place where it names a file [name] — or only
/// [stem], the name without its extension, where a path or a link ends — back
/// to the beginning of the line. Both, and what is given, as [comparable]
/// makes them.
Set<String> writtenBefore(String text, {required String name, String? stem}) {
  final found = <String>{};
  if (stem != null && propertyValuesIn(text).map(comparable).contains(stem)) {
    found.add('');
  }
  for (final line in LineSplitter.split(text.replaceAll('\u0000', ''))) {
    for (final reading in readingsOf(line)) {
      final read = comparable(reading);
      for (final part in read.split('\n')) {
        found.addAll(_before(part, name, (_, _) => true));
        if (stem == null) continue;
        found.addAll(
          _before(
            part,
            stem,
            (at, end) =>
                at > 0 && part[at - 1] == '/' && !_extension(part, end),
          ),
        );
        if (part.contains('[[') &&
            namesLinkedIn(part).map(comparable).contains(stem)) {
          found.add('');
        }
      }
    }
  }
  return found;
}

Iterable<String> _before(
  String line,
  String name,
  bool Function(int at, int end) counts,
) sync* {
  for (var at = line.indexOf(name); at != -1; at = line.indexOf(name, at + 1)) {
    final end = at + name.length;
    if (isInsideWord(line, at) || isInsideWord(line, end)) continue;
    if (!counts(at, end)) continue;
    yield line.substring(at > longestPath ? at - longestPath : 0, at);
  }
}

/// Whether what is at [end] of [line] is an extension: another file's.
bool _extension(String line, int end) =>
    RegExp(r'\.[a-z0-9]{1,16}(?![a-z0-9])').matchAsPrefix(line, end) != null;

/// Tells a copy from the identical file of the same name that stands for it.
final class CopyPaths {
  /// Of the library at [root], the copy at [path] and the file kept at
  /// [instead], both library-relative.
  new({required String root, required String path, required String instead})
    : _root = '${comparable(root.replaceAll(r'\', '/'))}/',
      _path = comparable(path),
      _instead = comparable(instead);

  final String _root;
  final String _path;
  final String _instead;

  String get _name => _path.substring(_path.lastIndexOf('/') + 1);

  /// Whether the name after [before], as [writtenBefore] has it, in a text of
  /// the folder [folder] is the copy's; null is a folder that is not known.
  ///
  /// Where the path starts is not written: of `see My Trip/photo.png` each
  /// word may be it. The longest that is one of the two files says which.
  bool isCopy(String before, String? folder) {
    if (!before.endsWith('/') && !before.endsWith(r'\')) {
      return folder == null || comparable(folder) == _folderOf(_path);
    }
    final library = before.lastIndexOf(_root);
    if (library != -1) {
      return _joined('', before.substring(library + _root.length)) == _path;
    }
    for (var at = 0; at < before.length; at++) {
      if (!_mayStart(before, at)) continue;
      final written = before.substring(at);
      final read = {
        _joined('', written),
        if (folder != null && !written.startsWith('/'))
          _joined(comparable(folder), written),
      };
      if (read.contains(_path)) return true;
      if (read.contains(_instead)) return false;
      // From a folder that is known it is all said.
      if (folder != null && _climbs.hasMatch(written)) continue;
      final tail = _joined('', written.replaceFirst(_climbs, ''));
      if (tail == null || !tail.contains('/')) continue;
      if ('/$_instead'.endsWith('/$tail')) return false;
      if ('/$_path'.endsWith('/$tail')) return true;
    }
    return false;
  }

  /// Whether a path may start at [at]: not inside a word, nor at a folder of
  /// a longer one.
  static bool _mayStart(String text, int at) {
    if (at == 0) return true;
    if (isInsideWord(text, at)) return false;
    final before = text[at - 1];
    if (before == '/') return false;
    // `My-Trip` is one folder, `_Trip/photo.png_` is emphasis.
    if ('-_.+~&'.contains(before) &&
        at > 1 &&
        isInWord(text.codeUnitAt(at - 2))) {
      return false;
    }
    return !(before == '.' && (text[at] == '.' || text[at] == '/')) &&
        !(text[at] == '/' && !_beforeRoot.contains(before));
  }

  /// What can be before the slash of a path from the root.
  static const String _beforeRoot = ' \t"\'`(<[{=,;|';

  static final RegExp _climbs = RegExp(r'^(?:\.{1,2}/+)+');

  /// The library-relative path of the name after [written], read from
  /// [folder]; null when it climbs out of the library.
  String? _joined(String folder, String written) {
    final parts = <String>[];
    for (final part in '$folder/$written$_name'.split('/')) {
      if (part.isEmpty || part == '.') continue;
      if (part != '..') {
        parts.add(part);
      } else if (parts.isEmpty) {
        return null;
      } else {
        parts.removeLast();
      }
    }
    return parts.join('/');
  }

  static String _folderOf(String path) =>
      path.contains('/') ? path.substring(0, path.lastIndexOf('/')) : '';
}
