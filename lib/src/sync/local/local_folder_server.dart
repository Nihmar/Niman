/// A WebDAV server over one folder of this device, on the loopback (#1493).
///
/// A folder another tool keeps in sync is put behind the sync engine by
/// being served as what the engine already speaks: the engine, the planner,
/// the conflict merges, the record merges, the transfers' workers and the
/// probe all run as they do against a server, and nothing in them knows the
/// difference.
///
/// - **On an isolate of its own.** Serving reads and writes the disk, and
///   that is not the UI isolate's to do.
/// - **Loopback only, and a password.** The port is bound on `127.0.0.1` and
///   asks for a Basic password drawn at random for each server, so another
///   process of the device cannot read the library through it.
/// - **File ETags, no collection ETags.** A file's ETag is its size, its
///   modification time and a hash of its content. The time alone is not
///   enough: a FAT32 stick keeps it to two seconds, so a same-size rewrite by
///   another tool inside that window would keep the ETag and never be pulled.
///   The hash is kept per server by (path, size, time) so an unchanged file
///   is read once, but only for a file whose time is older than the moment it
///   was hashed by more than a few seconds: a younger one could still be
///   rewritten within the clock's resolution, and is read again each time. A
///   folder has no ETag, so the engine lists every folder as it does against
///   a server that gives none (#1492).
/// - **Writes are whole or absent.** A `PUT` goes to a temporary file in its
///   folder and is renamed onto the file once complete, so the tool watching
///   the folder never reads half a note. `If-Match` and `If-None-Match: *`
///   are honoured, `X-OC-Mtime` sets the file's time, `MOVE` renames.
library;

import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:isolate';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:niman/src/core/run_apart.dart';

/// The mount the folder is served at: `http://127.0.0.1:<port>/dav/`.
const String localFolderMount = 'dav';

/// The user the server asks for; the password is [LocalFolderServer.password].
const String localFolderUser = 'niman';

/// The suffix of the temporary file an upload is written to.
const String localFolderTempSuffix = '.niman-tmp';

/// The folder was not there to serve (a drive that is not connected, a
/// folder moved or deleted).
final class LocalFolderMissing implements Exception {
  /// The folder at [path] is not there.
  const new(this.path);

  /// The absolute path.
  final String path;

  @override
  String toString() => 'the folder is not there: $path';
}

/// A running server over [folder].
final class LocalFolderServer {
  new _(this.folder, this._port, this._isolate, this.password);

  /// Starts serving the folder at [folder]; throws [LocalFolderMissing] when
  /// it is not there.
  static Future<LocalFolderServer> start(String folder) async {
    final password = _token();
    final ready = ReceivePort();
    final isolate = await Isolate.spawn(inApart(_serve), (
      folder: folder,
      password: password,
      reply: ready.sendPort,
    ));
    final answer = await ready.first;
    ready.close();
    if (answer is int) {
      return LocalFolderServer._(folder, answer, isolate, password);
    }
    isolate.kill(priority: Isolate.immediate);
    throw LocalFolderMissing(folder);
  }

  /// The folder's absolute path.
  final String folder;

  /// What the server asks for with [localFolderUser].
  final String password;

  final int _port;
  final Isolate _isolate;
  bool _closed = false;

  /// The address the engine reaches the folder at.
  Uri get url => Uri.parse('http://127.0.0.1:$_port/$localFolderMount/');

  /// Whether [close] was called.
  bool get closed => _closed;

  /// Stops serving. Idempotent.
  Future<void> close() async {
    if (_closed) return;
    _closed = true;
    _isolate.kill();
  }

  static String _token() {
    final random = Random.secure();
    return base64Url.encode([for (var i = 0; i < 24; i++) random.nextInt(256)]);
  }
}

typedef _Start = ({String folder, String password, SendPort reply});

/// The isolate's entry: binds the loopback and serves until killed.
Future<void> _serve(_Start start) async {
  if (!Directory(start.folder).existsSync()) {
    start.reply.send('missing');
    return;
  }
  final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
  final handler = _Handler(start.folder, start.password);
  server.listen((request) => unawaited(handler.handle(request)));
  start.reply.send(server.port);
}

/// Answers the requests for one folder.
final class _Handler {
  new(String folder, String password)
    : root = folder.length > 1 && folder.endsWith(Platform.pathSeparator)
          ? folder.substring(0, folder.length - 1)
          : folder,
      _expected =
          'Basic ${base64.encode(utf8.encode('$localFolderUser:$password'))}';

  final String root;
  final String _expected;

  Future<void> handle(HttpRequest request) async {
    final response = request.response;
    try {
      response.headers.date = DateTime.now();
      if (request.headers.value('authorization') != _expected) {
        await request.drain<void>();
        response
          ..statusCode = 401
          ..headers.set('WWW-Authenticate', 'Basic realm="niman"');
      } else {
        await _route(request);
      }
    } on Object {
      try {
        response.statusCode = 500;
      } on Object {
        // The answer had started: the connection is all that is left to end.
      }
    }
    try {
      await response.close();
    } on Object {
      // The client went away.
    }
  }

  Future<void> _route(HttpRequest request) async {
    final response = request.response;
    final segments = request.uri.pathSegments.where((s) => s.isNotEmpty);
    if (segments.isEmpty || segments.first != localFolderMount) {
      await request.drain<void>();
      response.statusCode = 404;
      return;
    }
    final path = _local(segments.skip(1));
    if (path == null) {
      await request.drain<void>();
      response.statusCode = 400;
      return;
    }
    switch (request.method) {
      case 'OPTIONS':
        await request.drain<void>();
        response.headers
          ..set('DAV', '1')
          ..set('Allow', 'OPTIONS, GET, PUT, DELETE, MKCOL, PROPFIND, MOVE');
      case 'PROPFIND':
        await _propfind(request, path);
      case 'GET':
        await _get(request, path);
      case 'PUT':
        await _put(request, path);
      case 'MKCOL':
        await request.drain<void>();
        _mkcol(response, path);
      case 'DELETE':
        await request.drain<void>();
        await _delete(request, path);
      case 'MOVE':
        await request.drain<void>();
        _move(request, path);
      default:
        await request.drain<void>();
        response.statusCode = 405;
    }
  }

  /// The path the URL's [segments] name inside the folder; null for one
  /// that would leave it.
  String? _local(Iterable<String> segments) {
    final parts = <String>[root];
    for (final segment in segments) {
      if (segment == '.' ||
          segment == '..' ||
          segment.contains('/') ||
          segment.contains(r'\') ||
          segment.contains('\u0000') ||
          segment.endsWith(localFolderTempSuffix)) {
        return null;
      }
      parts.add(segment);
    }
    return parts.join(Platform.pathSeparator);
  }

  /// How much older than the moment it was hashed a file's time must be for
  /// the hash to be kept: past the coarsest clock a synced folder lives on
  /// (FAT's two seconds) and a little more for a clock that is off.
  static const Duration _settle = Duration(seconds: 4);

  /// The most hashes kept; past it the cache starts over.
  static const int _cacheLimit = 200000;

  final Map<String, ({int size, int modified, String hash, int hashedAt})>
  _hashes = {};

  /// The ETag of the file at [path], whose stat is [stat]: its size, its time
  /// and a hash of what is in it.
  Future<String> _etag(String path, FileStat stat) async {
    final modified = stat.modified.microsecondsSinceEpoch;
    final kept = _hashes[path];
    var hash = kept?.hash;
    if (kept == null ||
        kept.size != stat.size ||
        kept.modified != modified ||
        kept.hashedAt - modified <= _settle.inMicroseconds) {
      final hashedAt = DateTime.now().microsecondsSinceEpoch;
      hash = (await sha1.bind(File(path).openRead()).first)
          .toString()
          .substring(0, 16);
      if (_hashes.length >= _cacheLimit) _hashes.clear();
      _hashes[path] = (
        size: stat.size,
        modified: modified,
        hash: hash,
        hashedAt: hashedAt,
      );
    }
    return '"${stat.size.toRadixString(16)}-${modified.toRadixString(16)}-'
        '$hash"';
  }

  /// Forgets the hashes of [path] and of what is under it.
  void _forget(String path) {
    final under = '$path${Platform.pathSeparator}';
    _hashes.removeWhere((key, _) => key == path || key.startsWith(under));
  }

  Future<bool> _ifMatchHolds(String header, String path, FileStat? stat) async {
    if (stat == null || stat.type != FileSystemEntityType.file) return false;
    final tags = header.split(',').map((tag) => tag.trim());
    return tags.contains('*') || tags.contains(await _etag(path, stat));
  }

  Future<void> _propfind(HttpRequest request, String path) async {
    await request.drain<void>();
    final response = request.response;
    final stat = FileStat.statSync(path);
    if (stat.type == FileSystemEntityType.notFound) {
      response.statusCode = 404;
      return;
    }
    final depth = request.headers.value('depth');
    final items = <String>[path];
    if (depth == '1' && stat.type == FileSystemEntityType.directory) {
      for (final entry in Directory(path).listSync(followLinks: false)) {
        final name = entry.uri.pathSegments.lastWhere((s) => s.isNotEmpty);
        if (name.endsWith(localFolderTempSuffix)) continue;
        items.add(entry.path);
      }
    }
    final out = StringBuffer(
      '<?xml version="1.0" encoding="utf-8"?> '
      '<d:multistatus xmlns:d="DAV:">',
    );
    for (final item in items) {
      final info = item == path ? stat : FileStat.statSync(item);
      if (info.type == FileSystemEntityType.notFound) continue;
      final folder = info.type == FileSystemEntityType.directory;
      final etag = folder ? null : await _etag(item, info);
      final relative = item.length <= root.length
          ? const <String>[]
          : item
                .substring(root.length)
                .split(Platform.pathSeparator)
                .where((s) => s.isNotEmpty)
                .toList();
      final href =
          '/${Uri(pathSegments: [localFolderMount, ...relative, if (folder) '']).path}';
      out
        ..write('<d:response><d:href>$href</d:href><d:propstat><d:prop>')
        ..write(
          folder
              ? '<d:resourcetype><d:collection/></d:resourcetype>'
              : '<d:resourcetype/>'
                    '<d:getcontentlength>${info.size}</d:getcontentlength>'
                    '<d:getetag>$etag</d:getetag>',
        )
        ..write(
          '<d:getlastmodified>${HttpDate.format(info.modified.toUtc())}'
          '</d:getlastmodified>',
        )
        ..write('</d:prop><d:status>HTTP/1.1 200 OK</d:status></d:propstat>')
        ..write('</d:response>');
    }
    out.write('</d:multistatus>');
    response
      ..statusCode = 207
      ..headers.contentType = ContentType(
        'application',
        'xml',
        charset: 'utf-8',
      )
      ..write(out);
  }

  Future<void> _get(HttpRequest request, String path) async {
    await request.drain<void>();
    final response = request.response;
    final stat = FileStat.statSync(path);
    if (stat.type == FileSystemEntityType.notFound) {
      response.statusCode = 404;
    } else if (stat.type != FileSystemEntityType.file) {
      response.statusCode = 405;
    } else {
      response
        ..statusCode = 200
        ..contentLength = stat.size
        ..headers.set('ETag', await _etag(path, stat))
        ..headers.set('Last-Modified', HttpDate.format(stat.modified.toUtc()));
      await response.addStream(File(path).openRead());
    }
  }

  Future<void> _put(HttpRequest request, String path) async {
    final response = request.response;
    final parent = FileStat.statSync(File(path).parent.path);
    final existing = FileStat.statSync(path);
    if (parent.type != FileSystemEntityType.directory) {
      await request.drain<void>();
      response.statusCode = 409;
      return;
    }
    if (existing.type == FileSystemEntityType.directory) {
      await request.drain<void>();
      response.statusCode = 405;
      return;
    }
    final found = existing.type == FileSystemEntityType.file;
    final ifMatch = request.headers.value('if-match');
    if ((ifMatch != null && !await _ifMatchHolds(ifMatch, path, existing)) ||
        (request.headers.value('if-none-match') == '*' && found)) {
      await request.drain<void>();
      response.statusCode = 412;
      return;
    }
    final temp = File(
      '$path${Random().nextInt(1 << 30)}$localFolderTempSuffix',
    );
    try {
      final sink = temp.openWrite();
      await sink.addStream(request);
      await sink.close();
      final seconds = int.tryParse(request.headers.value('x-oc-mtime') ?? '');
      if (seconds != null) {
        temp.setLastModifiedSync(
          DateTime.fromMillisecondsSinceEpoch(seconds * 1000, isUtc: true),
        );
        response.headers.set('X-OC-MTime', 'accepted');
      }
      _forget(path);
      temp.renameSync(path);
    } on Object {
      if (temp.existsSync()) temp.deleteSync();
      rethrow;
    }
    response
      ..statusCode = found ? 204 : 201
      ..headers.set('ETag', await _etag(path, FileStat.statSync(path)));
  }

  void _mkcol(HttpResponse response, String path) {
    if (FileStat.statSync(path).type != FileSystemEntityType.notFound) {
      response.statusCode = 405;
    } else if (FileStat.statSync(File(path).parent.path).type !=
        FileSystemEntityType.directory) {
      response.statusCode = 409;
    } else {
      Directory(path).createSync();
      response.statusCode = 201;
    }
  }

  Future<void> _delete(HttpRequest request, String path) async {
    final response = request.response;
    final stat = FileStat.statSync(path);
    if (path == root || stat.type == FileSystemEntityType.notFound) {
      response.statusCode = 404;
      return;
    }
    final ifMatch = request.headers.value('if-match');
    if (ifMatch != null && !await _ifMatchHolds(ifMatch, path, stat)) {
      response.statusCode = 412;
      return;
    }
    _forget(path);
    if (stat.type == FileSystemEntityType.directory) {
      Directory(path).deleteSync(recursive: true);
    } else {
      File(path).deleteSync();
    }
    response.statusCode = 204;
  }

  void _move(HttpRequest request, String path) {
    final response = request.response;
    final destination = Uri.tryParse(
      request.headers.value('destination') ?? '',
    );
    final segments = (destination?.pathSegments ?? const <String>[]).where(
      (s) => s.isNotEmpty,
    );
    final target = segments.isEmpty || segments.first != localFolderMount
        ? null
        : _local(segments.skip(1));
    if (target == null || target == root || path == root) {
      response.statusCode = 400;
      return;
    }
    final source = FileStat.statSync(path);
    if (source.type == FileSystemEntityType.notFound) {
      response.statusCode = 404;
      return;
    }
    if (FileStat.statSync(File(target).parent.path).type !=
        FileSystemEntityType.directory) {
      response.statusCode = 409;
      return;
    }
    final existing = FileStat.statSync(target);
    final replaced = existing.type != FileSystemEntityType.notFound;
    if (replaced && request.headers.value('overwrite') == 'F') {
      response.statusCode = 412;
      return;
    }
    _forget(path);
    _forget(target);
    if (existing.type == FileSystemEntityType.directory) {
      Directory(target).deleteSync(recursive: true);
    }
    if (source.type == FileSystemEntityType.directory) {
      Directory(path).renameSync(target);
    } else {
      File(path).renameSync(target);
    }
    response.statusCode = replaced ? 204 : 201;
  }
}
