import 'dart:async';
import 'dart:typed_data';

import 'package:niman/src/activity/activity_store.dart';
import 'package:niman/src/core/logging.dart';
import 'package:niman/src/flashcards/review_store.dart';
import 'package:niman/src/home/home_file.dart';
import 'package:niman/src/reading/reading_positions.dart';
import 'package:niman/src/sync/server/server_failure.dart';
import 'package:niman/src/sync/server/server_file.dart';
import 'package:niman/src/sync/server/server_format.dart';
import 'package:niman/src/sync/server/server_space.dart';

/// The library's own files that are one person's: in a shared library each
/// member has theirs, and nobody sees another's.
const Set<String> personalFiles = {
  ReadingPositions.filePath,
  ReviewStore.filePath,
  ActivityStore.filePath,
  HomeFile.filePath,
};

/// A file of the library, and which space it is in.
typedef ServerPlace = ({ServerSpace space, ServerHead head});

final class _Folder {
  final Set<String> files = {};
  final Set<String> folders = {};

  /// What is under it, as one number: the exclusive or of a hash of each file,
  /// so that a file in or out changes it without looking at the others.
  int sum = 0;

  /// Made by a device and still without files, which the server's log has no
  /// place for.
  bool made = false;

  bool get empty => files.isEmpty && folders.isEmpty && !made;
}

/// The folder and the name of [path].
(String, String) splitPath(String path) {
  final at = path.lastIndexOf('/');
  return at < 0 ? ('', path) : (path.substring(0, at), path.substring(at + 1));
}

/// A library as its folders and files, whatever space each is in: the
/// library's own, and the folders and notes shared out of it, which stay where
/// they were.
final class ServerTree {
  /// The tree of the library in [root]; [open] makes the space of a mount,
  /// null when this member may not read it.
  new(this.root, {required this.open, this.onChanged});

  /// The library's own space.
  final ServerSpace root;

  /// Opens the space a mount names.
  final Future<ServerSpace?> Function(String space) open;

  /// Hears the paths other devices changed.
  final void Function(Set<String> paths)? onChanged;

  static const _log = AppLogger(name: 'sync');

  final Map<String, ServerPlace> _files = {};
  final Map<String, _Folder> _folders = {'': _Folder()};

  /// The spaces shared out of this library, by name, with where each is.
  final Map<String, ({ServerSpace space, ServerContent at})> mounts = {};

  /// Mounts heard of and not open yet, or no longer.
  final Map<String, ServerContent> _wanted = {};

  /// Where the file [inner] of [space] is in the library.
  String _outer(ServerSpace space, String inner) {
    if (identical(space, root)) return inner;
    final at = mounts[space.id]!.at;
    final mount = at.mount!;
    if (mount.note == null) return '${at.path}/$inner';
    if (inner == mount.note) return at.path;
    final known = mount.files[inner];
    if (known != null) return known;
    // Added by someone who has only the note: beside it.
    final (folder, _) = splitPath(at.path);
    return folder.isEmpty ? inner : '$folder/$inner';
  }

  /// The space the file at [path] is in, or goes in, and its name there.
  ({ServerSpace space, String inner}) locate(String path) {
    if (_files[path] case (:final space, :final head)) {
      return (space: space, inner: head.content.path);
    }
    ({ServerSpace space, String inner})? found;
    for (final (:space, :at) in mounts.values) {
      final mount = at.mount!;
      if (mount.note == null) {
        // The nearest: another program may have put one inside another.
        final inner = path.length - at.path.length - 1;
        if (path.startsWith('${at.path}/') &&
            inner < (found?.inner.length ?? path.length)) {
          found = (space: space, inner: path.substring(at.path.length + 1));
        }
      } else if (path == at.path) {
        return (space: space, inner: mount.note!);
      } else {
        for (final MapEntry(:key, :value) in mount.files.entries) {
          if (value == path) return (space: space, inner: key);
        }
      }
    }
    return found ?? (space: root, inner: path);
  }

  /// Whether the file at [path], or one put there, may be changed.
  bool writable(String path) {
    final (:space, :inner) = locate(path);
    return space.role.writes || personalFiles.contains(inner);
  }

  /// The file at [path], or null.
  ServerPlace? file(String path) => _files[path];

  /// Every file.
  Iterable<MapEntry<String, ServerPlace>> get files => _files.entries;

  /// The files and folders in [folder], or null when it is not there.
  ({Iterable<String> files, Iterable<String> folders})? list(String folder) {
    final found = _folders[folder];
    return found == null ? null : (files: found.files, folders: found.folders);
  }

  /// What the content of [folder] is, as a tag that changes with it.
  String? folderTag(String folder) =>
      _folders[folder]?.sum.toUnsigned(63).toRadixString(16);

  // --- keeping up -------------------------------------------------------

  /// Hears what changed in [space] (`ServerSpace.onChanges`).
  void heard(ServerSpace space, ServerChanges changes, {required bool mine}) {
    // One not in its place yet is taken whole when it is.
    if (!identical(space, root) && !mounts.containsKey(space.id)) return;
    final paths = <String>{};
    // A mount that moves goes from one name of the log to another at once.
    final placed = {
      for (final (_, after) in changes.values) ?after?.content.mount?.space,
    };
    // What goes first: a file renamed within its folder is one of each.
    for (final (before, _) in changes.values) {
      if (before == null || !_shown(space, before)) continue;
      if (before.content.mount case final mount?) {
        if (!placed.contains(mount.space)) {
          _wanted.remove(mount.space);
          paths.addAll(_unmount(mount.space));
        }
        continue;
      }
      final path = _outer(space, before.content.path);
      if (_files[path]?.space == space) {
        _drop(path);
        paths.add(path);
      }
    }
    for (final (_, after) in changes.values) {
      if (after == null || !_shown(space, after)) continue;
      if (after.content.mount case final mount?) {
        paths.addAll(_moveMount(mount.space, after.content));
        continue;
      }
      final path = _outer(space, after.content.path);
      _put(path, (space: space, head: after));
      paths.add(path);
    }
    if (!mine && paths.isNotEmpty) onChanged?.call(paths);
  }

  /// Whether [head] has a place in this library: a member's own files of a
  /// shared folder, and a mount inside a mount, have none.
  bool _shown(ServerSpace space, ServerHead head) =>
      identical(space, root) || (!head.personal && head.content.mount == null);

  void _put(String path, ServerPlace place) {
    final there = _files[path];
    if (there != null) {
      // A file left at a path that was since shared: the shared one counts.
      if (there.space != place.space && identical(place.space, root)) return;
      _drop(path, keepFolders: true);
    }
    _files[path] = place;
    final (folder, name) = splitPath(path);
    _folder(folder)
      ..files.add(name)
      ..made = false;
    _sum(folder, path, place.head);
  }

  void _drop(String path, {bool keepFolders = false}) {
    final place = _files.remove(path);
    if (place == null) return;
    final (folder, name) = splitPath(path);
    _folders[folder]!.files.remove(name);
    _sum(folder, path, place.head);
    if (!keepFolders) _prune(folder);
  }

  void _sum(String folder, String path, ServerHead head) {
    final sum = int.parse(
      hashHex('$path\n${head.content.hash}'.codeUnits).substring(0, 15),
      radix: 16,
    );
    for (var at = folder; ; at = splitPath(at).$1) {
      _folders[at]!.sum ^= sum;
      if (at.isEmpty) return;
    }
  }

  _Folder _folder(String path) {
    final there = _folders[path];
    if (there != null) return there;
    final (parent, name) = splitPath(path);
    _folder(parent)
      ..folders.add(name)
      ..made = false;
    return _folders[path] = _Folder();
  }

  void _prune(String path) {
    for (var at = path; at.isNotEmpty; at = splitPath(at).$1) {
      if (!_folders[at]!.empty) return;
      _folders.remove(at);
      _folders[splitPath(at).$1]!.folders.remove(splitPath(at).$2);
    }
  }

  // --- mounts -----------------------------------------------------------

  Set<String> _unmount(String space) {
    final gone = {
      for (final MapEntry(:key, :value) in _files.entries)
        if (value.space.id == space) key,
    }..forEach(_drop);
    mounts.remove(space);
    return gone;
  }

  Set<String> _moveMount(String name, ServerContent at) {
    final open = mounts[name];
    if (open == null) {
      _wanted[name] = at;
      return const {};
    }
    final before = _unmount(name);
    return {...before, ..._mount(open.space, at)};
  }

  Set<String> _mount(ServerSpace space, ServerContent at) {
    mounts[space.id] = (space: space, at: at);
    final paths = <String>{};
    for (final head in space.heads.values) {
      if (!_shown(space, head)) continue;
      final path = _outer(space, head.content.path);
      _put(path, (space: space, head: head));
      paths.add(path);
    }
    return paths;
  }

  /// Opens the spaces heard of since the last time. One this member may not
  /// read is left out: its folder is not theirs to see.
  Future<void> openMounts() async {
    for (final MapEntry(key: name, value: at) in _wanted.entries.toList()) {
      final space = await open(name);
      if (_wanted[name] != at) continue;
      _wanted.remove(name);
      if (space == null) {
        _log.info('server: the shared ${at.path} is not open to this member');
        continue;
      }
      final paths = _mount(space, at);
      if (paths.isNotEmpty) onChanged?.call(paths);
    }
  }

  // --- changes ----------------------------------------------------------

  void _refuseUnlessWritable(String path) {
    if (!writable(path)) throw const ServerFailure(403, 'read-only');
  }

  /// Writes [data] as the file at [path]: over the version whose hash is
  /// [expected], or only where there is none with [fresh]. [mark] says at
  /// which point of a live session a text with a given hash is.
  Future<ServerContent> write(
    String path,
    Stream<List<int>> data, {
    required int modified,
    String? expected,
    bool fresh = false,
    String? Function(String path, String hash)? mark,
  }) async {
    _refuseUnlessWritable(path);
    final (:space, :inner) = locate(path);
    final personal = personalFiles.contains(inner);
    final (:content, :inline) = await space.upload(
      inner,
      data,
      modified: modified,
      personal: personal,
    );
    final live = mark?.call(path, content.hash);
    final marked = live == null
        ? content
        : ServerContent(
            path: content.path,
            size: content.size,
            modified: content.modified,
            hash: content.hash,
            objects: content.objects,
            live: live,
          );
    await space.commit([
      ServerEdit.put(
        marked,
        personal: personal,
        expected: expected,
        fresh: fresh,
      ),
    ], inline);
    return marked;
  }

  /// Makes the folder at [path], which is only remembered until a file is in
  /// it.
  void makeFolder(String path) => _folder(path).made = true;

  /// Whether there is a folder at [path].
  bool hasFolder(String path) => _folders.containsKey(path);

  List<String> _under(String folder) => [
    for (final path in _files.keys)
      if (path.startsWith('$folder/')) path,
  ];

  /// Deletes the file at [path], if it is still the [expected] version, or
  /// the folder with all in it.
  Future<void> delete(String path, {String? expected}) async {
    final paths = (_files.containsKey(path) ? [path] : _under(path))
      ..forEach(_refuseUnlessWritable);
    final bySpace = <ServerSpace, List<ServerEdit>>{};
    for (final one in paths) {
      final (:space, :inner) = locate(one);
      (bySpace[space] ??= []).add(
        ServerEdit.delete(
          inner,
          personal: personalFiles.contains(inner),
          expected: expected,
        ),
      );
    }
    for (final MapEntry(:key, :value) in bySpace.entries) {
      await key.commit(value);
    }
    final folder = _folders[path];
    if (folder != null) {
      folder.made = false;
      _prune(path);
    }
  }

  /// The edits of the library's log that keep in place what is shared at or
  /// under [from] as it moves to [to], and the spaces, or single files of one
  /// as `space/name`, that need nothing else.
  ({List<ServerEdit> edits, Set<String> whole}) _mountMoves(
    String from,
    String to,
  ) {
    bool moves(String path) => path == from || path.startsWith('$from/');
    String target(String path) =>
        moves(path) ? '$to${path.substring(from.length)}' : path;
    final edits = <ServerEdit>[];
    final whole = <String>{};
    for (final (:space, :at) in mounts.values) {
      final mount = at.mount!;
      // Every file that goes with a note, those with no place written down
      // too: they are beside the note, and would follow it.
      final files = {
        if (mount.note != null)
          for (final head in space.heads.values)
            if (_shown(space, head) && head.content.path != mount.note)
              head.content.path: _outer(space, head.content.path),
      };
      if (!moves(at.path) && !files.values.any(moves)) continue;
      if (!root.role.writes) throw const ServerFailure(403, 'read-only');
      if (moves(at.path)) {
        whole.add(space.id);
        // The name of a mount in the log is its place, as a file's is.
        edits.add(ServerEdit.delete(at.path));
      }
      edits.add(
        ServerEdit.put(
          ServerContent(
            path: target(at.path),
            mount: mount.withFiles({
              for (final MapEntry(:key, :value) in files.entries)
                key: target(value),
            }),
          ),
        ),
      );
      whole.addAll([
        for (final MapEntry(:key, :value) in files.entries)
          if (moves(value)) '${space.id}/$key',
      ]);
    }
    return (edits: edits, whole: whole);
  }

  /// Keeps shared what was moved from [from] to [to] on this device: only its
  /// place changes. The engine may move a folder file by file, and each file
  /// by itself would leave the share.
  Future<void> moveMounts(String from, String to) async {
    final (:edits, whole: _) = _mountMoves(from, to);
    if (edits.isNotEmpty) await root.commit(edits);
  }

  /// Moves the file or folder at [from] to [to], where nothing may be.
  ///
  /// Within a space it is one commit that sends no content. A folder or a
  /// note shared out of the library that moves whole stays shared
  /// ([moveMounts]). What moves across the edge of a space is written in one
  /// and then deleted from the other, so that nothing is ever in neither.
  Future<void> move(String from, String to) async {
    final paths = _files.containsKey(from) ? [from] : _under(from);
    String target(String path) => '$to${path.substring(from.length)}';
    final gone = <ServerSpace, List<ServerEdit>>{};
    final came = <ServerSpace, List<ServerEdit>>{};
    final (:edits, :whole) = _mountMoves(from, to);
    if (edits.isNotEmpty) came[root] = edits;
    final copies = <(ServerPlace, String)>[];
    for (final path in paths) {
      final place = _files[path]!;
      final inner = place.head.content.path;
      if (whole.contains(place.space.id) ||
          whole.contains('${place.space.id}/$inner')) {
        continue;
      }
      _refuseUnlessWritable(path);
      final next = target(path);
      _refuseUnlessWritable(next);
      final (space: into, inner: name) = locate(next);
      if (_files.containsKey(next)) throw const ServerFailure(412, 'taken');
      if (into == place.space) {
        (came[into] ??= []).add(
          ServerEdit.put(place.head.content.at(name), fresh: true),
        );
        (gone[into] ??= []).add(
          ServerEdit.delete(inner, expected: place.head.content.hash),
        );
      } else {
        copies.add((place, next));
        (gone[place.space] ??= []).add(
          ServerEdit.delete(inner, expected: place.head.content.hash),
        );
      }
    }
    for (final (place, next) in copies) {
      await write(
        next,
        place.space.read(place.head),
        modified: place.head.content.modified,
        fresh: true,
      );
    }
    for (final space in {...came.keys, ...gone.keys}) {
      await space.commit([...?came[space], ...?gone[space]]);
    }
    final folder = _folders[from];
    if (folder != null) {
      _folder(to).made = _folders[to]!.empty;
      folder.made = false;
      _prune(from);
    }
  }

  /// Gives [paths] of the library, a folder's files or a note and those that
  /// go with it, to the [into] space, and leaves the mount [at] in their
  /// place.
  Future<void> share(
    ServerSpace into,
    ServerContent at,
    Map<String, String> paths,
  ) async {
    // Deleted here only as they were when they were copied: one edited since
    // refuses the whole commit, and sharing is tried again.
    final copied = <String, String>{};
    for (final MapEntry(key: path, value: inner) in paths.entries) {
      final place = _files[path];
      if (place == null) continue;
      copied[path] = place.head.content.hash;
      if (place.space != root) throw const ServerFailure(409, 'shared-already');
      final (:content, :inline) = await into.upload(
        inner,
        root.read(place.head),
        modified: place.head.content.modified,
        personal: false,
      );
      await into.commit([ServerEdit.put(content)], inline);
    }
    await root.commit([
      ServerEdit.put(at, expected: copied[at.path]),
      for (final MapEntry(key: path, value: hash) in copied.entries)
        if (path != at.path) ServerEdit.delete(path, expected: hash),
    ]);
    await openMounts();
  }

  /// Brings what is in the mounted [name] back into the library itself.
  Future<void> unshare(String name) async {
    final open = mounts[name];
    if (open == null) return;
    final inline = <String, Uint8List>{};
    final copied = <String, ({String hash, ServerContent content})>{};
    List<(String, ServerPlace)> files;
    while (true) {
      files = [
        for (final MapEntry(:key, :value) in _files.entries)
          if (value.space == open.space) (key, value),
      ];
      final left = [
        for (final (path, place) in files)
          if (copied[path]?.hash != place.head.content.hash) (path, place),
      ];
      if (left.isEmpty) break;
      for (final (path, place) in left) {
        final up = await root.upload(
          path,
          place.space.read(place.head),
          modified: place.head.content.modified,
          personal: false,
        );
        copied[path] = (hash: place.head.content.hash, content: up.content);
        inline.addAll(up.inline);
      }
      // What was written there meanwhile comes along too.
      await open.space.refresh();
    }
    final edits = [
      for (final (path, _) in files) ServerEdit.put(copied[path]!.content),
    ];
    if (!edits.any((edit) => edit.path == open.at.path)) {
      edits.add(ServerEdit.delete(open.at.path));
    }
    // One commit: at no moment are the files in neither.
    await root.commit(edits, inline);
  }
}
