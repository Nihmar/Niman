import 'dart:io';

import 'package:niman/src/attachments/attachment_queries.dart';
import 'package:niman/src/attachments/unused/attachment_mentions.dart';
import 'package:niman/src/attachments/unused/library_texts.dart';
import 'package:niman/src/attachments/unused/name_needle.dart';
import 'package:niman/src/attachments/unused/notes_naming.dart';
import 'package:niman/src/attachments/unused/path_reading.dart';
import 'package:niman/src/attachments/unused/text_names.dart';
import 'package:niman/src/attachments/unused/texts_listed.dart';
import 'package:niman/src/attachments/unused/written_forms.dart';
import 'package:niman/src/attachments/unused/written_paths.dart';
import 'package:niman/src/core/logging.dart';
import 'package:path/path.dart' as p;

/// Tells whether a text still names a copy whose links were rewritten to name
/// the identical file that is kept (#1582): by a `<video>`, by a path in a
/// sentence, in a canvas.
///
/// Where the two have one name, the name alone does not say which is meant,
/// and the path it is written with does.
final class CopyNames {
  /// The copies of the library at [_root].
  new({
    required this._root,
    required this._queries,
    required this._notes,
    required this._listed,
    required this._texts,
    required this._mentions,
    required this._isUpToDate,
  });

  final String _root;
  final AttachmentQueries _queries;
  final NotesNaming _notes;
  final TextsListed _listed;
  final LibraryTexts _texts;
  final AttachmentMentions _mentions;
  final Future<bool> Function() _isUpToDate;

  static const AppLogger _log = AppLogger(name: 'niman.attachments');

  /// The notes read for one name. A file more notes than these name stays
  /// where it is.
  static const int _mostNotes = 2000;

  /// What was read for the last name asked about: the copies of a group are
  /// asked about one after the other.
  String? _name;
  Map<String, ReadPaths> _read = {};

  /// Whether a text names the file at [path], a copy of the one at [instead];
  /// also when that cannot be told.
  Future<bool> stillNamed(String path, {required String instead}) async {
    if (!await _isUpToDate()) return _untold(path, 'the index is behind');
    final file = (await _queries.byPaths([path]))[path];
    if (file == null) return _untold(path, 'the index does not have it');
    final name = comparable(p.posix.basename(path));
    final needle = needleOf(path);
    if (name != comparable(p.posix.basename(instead))) {
      final found = await _mentions.of([file], fresh: true, needle: needle);
      return found.byPath.isNotEmpty ||
          !found.complete && _untold(path, 'a text could not be read');
    }
    if (path.length > longestPath ~/ 2) return _untold(path, 'it is too long');

    final listed = await _listed.list();
    final texts = await _texts.read(listed.texts, fresh: true, needle: needle);
    final trash = await _texts.trashed(needle: needle);
    if (!listed.complete || !texts.complete || !trash.complete) {
      return _untold(path, 'a text could not be read');
    }
    final notes = await _notes.every(file, most: _mostNotes);
    final more = canBeFound(file.name)
        ? const <IndexedText>[]
        : await _notes.withExtension(file);
    if (notes == null || more == null) {
      return _untold(path, 'too many notes have its name');
    }
    final sought = SoughtName(path);
    final named = <String>{
      for (final note in notes.followedBy(more)) note.path,
      for (final MapEntry(:key, :value) in texts.texts.entries.followedBy(
        trash.texts.entries,
      ))
        if (value.names.mayName(sought)) key,
    }..remove(path);
    final Map<String, ReadPaths> paths;
    final Map<String, String> trashed;
    try {
      paths = await readPaths(_root, name, {
        for (final text in named) text: name == _name ? _read[text] : null,
      });
      trashed = named.any(_isTrashed)
          ? await pathsOfTrashed(_root)
          : const <String, String>{};
    } on FileSystemException catch (e) {
      return _untold(path, '$e');
    }
    _name = name;
    _read = paths;
    final copy = CopyPaths(root: _root, path: path, instead: instead);
    return paths.entries.any((text) {
      final folder = _folderOf(text.key, trashed);
      return text.value.before.any((before) => copy.isCopy(before, folder));
    });
  }

  static bool _isTrashed(String path) => path.startsWith('.trash/');

  /// The folder the names in the text at [path] are read from: for one in the
  /// trash, where it was; null when that is not known.
  static String? _folderOf(String path, Map<String, String> trashed) {
    var from = path;
    if (_isTrashed(path)) {
      final parts = path.split('/').skip(1);
      final was = trashed[parts.first];
      if (was == null) return null;
      from = [was, ...parts.skip(1)].join('/');
    }
    final slash = from.lastIndexOf('/');
    return slash < 0 ? '' : from.substring(0, slash);
  }

  /// The answer when there is none: the copy stays.
  static bool _untold(String path, String why) {
    _log.warning('whether "$path" is still named cannot be told: $why');
    return true;
  }
}
