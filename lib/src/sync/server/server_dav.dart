import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:niman/src/core/logging.dart';
import 'package:niman/src/sync/server/server_cipher.dart';
import 'package:niman/src/sync/server/server_failure.dart';
import 'package:niman/src/sync/server/server_file.dart';
import 'package:niman/src/sync/server/server_tree.dart';
import 'package:niman/src/sync/webdav/webdav_probe.dart';

/// The mount the library is served at.
const String serverDavMount = 'dav';

/// The user the adapter asks for, on the loopback.
const String serverDavUser = 'niman';

/// Shows a library on a sync server to the sync engine as the WebDAV server it
/// speaks to, as `LocalFolderServer` does with a folder: the planner, the
/// merges and the transfers know no difference.
///
/// - A listing is answered from the tree in memory. What changed on the server
///   is asked for once, by the first request after a signal.
/// - A file's ETag is the hash of its content, so a folder that is shared, and
///   so moves to another space, is no change to the engine. A folder's ETag is
///   made from those under it: an unchanged one is not listed again (#1492).
/// - `GET` decrypts, `PUT` encrypts and commits, `MOVE` is one commit.
final class ServerDav {
  /// The adapter over [tree], for requests that carry [password]; [fresh]
  /// makes sure the tree is as the server has it.
  new(this.tree, {required String password, required this.fresh, this.liveMark})
    : _expected =
          'Basic ${base64.encode(utf8.encode('$serverDavUser:$password'))}';

  /// The library.
  final ServerTree tree;

  /// Completes once what the server has is in [tree].
  /// With `ask` the server is asked whatever was heard.
  final Future<void> Function({required bool ask}) fresh;

  /// The point of a live session the text with this hash was at, or null.
  final String? Function(String path, String hash)? liveMark;

  final String _expected;

  static const _log = AppLogger(name: 'sync');

  /// Answers [request].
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
    } on Object catch (e) {
      _refuse(response, request, e);
    }
    try {
      await response.close();
    } on Object {
      // The client went away.
    }
  }

  void _refuse(HttpResponse response, HttpRequest request, Object error) {
    final status = switch (error) {
      ServerFailure(offline: true, status: 0) => 503,
      // Out of the library, or its server is another: nothing to do here
      // until the user looks.
      ServerFailure(status: 410 || 422) => 503,
      ServerFailure(:final status) when status > 0 => status,
      ServerFailure() => 503,
      // Not a passing trouble: the run says so and stops.
      ServerTooNew() => 501,
      _ => 500,
    };
    if (status != 412) {
      _log.warning('server: ${request.method} failed ($status): $error');
    }
    try {
      response.statusCode = status;
    } on Object {
      // The answer had started: closed short of the length it said, it breaks
      // the line, and half a file is not taken for one.
    }
  }

  Future<void> _route(HttpRequest request) async {
    final response = request.response;
    final segments = [
      for (final s in request.uri.pathSegments)
        if (s.isNotEmpty) s,
    ];
    if (segments.isEmpty ||
        segments.first != serverDavMount ||
        segments.any((s) => s == '.' || s == '..' || s.contains('/'))) {
      await request.drain<void>();
      response.statusCode = 404;
      return;
    }
    final path = segments.skip(1).join('/');
    if (request.method != 'PUT') await request.drain<void>();
    // Every run starts by looking at the library itself, and asks then; the
    // rest of it hears from the live channel, or asks too.
    if (request.method == 'PROPFIND') await fresh(ask: path.isEmpty);
    switch (request.method) {
      case 'OPTIONS':
        response.headers
          ..set('DAV', '1')
          ..set('Allow', 'OPTIONS, GET, PUT, DELETE, MKCOL, PROPFIND, MOVE');
      case 'PROPFIND':
        _propfind(request, path);
      case 'GET':
        await _get(response, path);
      case 'PUT':
        await _put(request, path);
      case 'MKCOL':
        if (tree.hasFolder(path) || tree.file(path) != null) {
          response.statusCode = 405;
        } else {
          tree.makeFolder(path);
          response.statusCode = 201;
        }
      case 'DELETE':
        if (path.isEmpty ||
            (tree.file(path) == null && !tree.hasFolder(path))) {
          response.statusCode = 404;
        } else {
          await tree.delete(path, expected: _match(request, path));
          response.statusCode = 204;
        }
      case 'MOVE':
        await _move(request, path);
      default:
        response.statusCode = 405;
    }
  }

  static String _etag(ServerHead head) => '"${head.content.hash}"';

  /// The hash an `If-Match` asks for, or null with none; throws a 412 when
  /// the file is another already.
  String? _match(HttpRequest request, String path) {
    final header = request.headers.value('if-match');
    if (header == null) return null;
    final head = tree.file(path)?.head;
    final tags = header.split(',').map((tag) => tag.trim());
    if (head == null || !(tags.contains('*') || tags.contains(_etag(head)))) {
      throw const ServerFailure(412, 'moved');
    }
    return head.content.hash;
  }

  void _propfind(HttpRequest request, String path) {
    final response = request.response;
    final file = tree.file(path);
    if (file == null && !tree.hasFolder(path)) {
      response.statusCode = 404;
      return;
    }
    final out = StringBuffer(
      '<?xml version="1.0" encoding="utf-8"?><d:multistatus xmlns:d="DAV:" '
      'xmlns:oc="http://owncloud.org/ns">',
    );
    if (file != null) {
      _file(out, path, file.head.content);
    } else {
      _folder(out, path);
      if (request.headers.value('depth') == '1') {
        final inside = path.isEmpty ? '' : '$path/';
        final (:files, :folders) = tree.list(path)!;
        for (final name in folders) {
          _folder(out, '$inside$name');
        }
        for (final name in files) {
          _file(out, '$inside$name', tree.file('$inside$name')!.head.content);
        }
      }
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

  // An address may hold a `&` as it is, and XML may not.
  static String _href(String path, {bool folder = false}) =>
      const HtmlEscape(HtmlEscapeMode.element).convert(
        Uri(
          pathSegments: [
            '',
            serverDavMount,
            ...path.split('/').where((s) => s.isNotEmpty),
            if (folder) '',
          ],
        ).path,
      );

  void _folder(StringBuffer out, String path) => out.write(
    '<d:response><d:href>${_href(path, folder: true)}</d:href><d:propstat>'
    '<d:prop><d:resourcetype><d:collection/></d:resourcetype>'
    '<d:getetag>"f${tree.folderTag(path)}"</d:getetag></d:prop>'
    '<d:status>HTTP/1.1 200 OK</d:status></d:propstat></d:response>',
  );

  static void _file(StringBuffer out, String path, ServerContent content) =>
      out.write(
        '<d:response><d:href>${_href(path)}</d:href><d:propstat><d:prop>'
        '<d:resourcetype/>'
        '<d:getcontentlength>${content.size}</d:getcontentlength>'
        '<d:getetag>"${content.hash}"</d:getetag>'
        '<d:getlastmodified>${HttpDate.format(_time(content))}'
        '</d:getlastmodified><oc:checksums><oc:checksum>SHA1:${content.hash}'
        '</oc:checksum></oc:checksums></d:prop>'
        '<d:status>HTTP/1.1 200 OK</d:status></d:propstat></d:response>',
      );

  static DateTime _time(ServerContent content) =>
      DateTime.fromMillisecondsSinceEpoch(content.modified * 1000, isUtc: true);

  Future<void> _get(HttpResponse response, String path) async {
    final place = tree.file(path);
    if (place == null) {
      response.statusCode = tree.hasFolder(path) ? 405 : 404;
      return;
    }
    final content = place.head.content;
    // The first piece before the headers: what cannot be read is then an
    // answer, and not a line that breaks.
    final pieces = StreamIterator(place.space.read(place.head));
    try {
      var more = await pieces.moveNext();
      response
        ..statusCode = 200
        ..contentLength = content.size
        ..headers.set('ETag', _etag(place.head))
        ..headers.set('Last-Modified', HttpDate.format(_time(content)));
      while (more) {
        response.add(pieces.current);
        await response.flush();
        more = await pieces.moveNext();
      }
    } finally {
      await pieces.cancel();
    }
  }

  Future<void> _put(HttpRequest request, String path) async {
    final response = request.response;
    final (folder, _) = splitPath(path);
    final there = tree.file(path) != null;
    final fresh = request.headers.value('if-none-match') == '*';
    int? refused;
    String? expected;
    try {
      expected = _match(request, path);
    } on ServerFailure catch (e) {
      refused = e.status;
    }
    if (path.isEmpty || tree.hasFolder(path)) {
      refused = 405;
    } else if (!tree.hasFolder(folder)) {
      refused = 409;
    } else if (fresh && there) {
      refused = 412;
    } else if (!tree.writable(path)) {
      refused = 403;
    }
    if (refused != null) {
      await request.drain<void>();
      response.statusCode = refused;
      return;
    }
    final modified =
        int.tryParse(request.headers.value('x-oc-mtime') ?? '') ??
        DateTime.now().millisecondsSinceEpoch ~/ 1000;
    final content = await tree.write(
      path,
      request,
      modified: modified,
      expected: expected,
      fresh: fresh,
      mark: liveMark,
    );
    response
      ..statusCode = there ? 204 : 201
      ..headers.set('X-OC-MTime', 'accepted')
      ..headers.set('ETag', '"${content.hash}"');
  }

  Future<void> _move(HttpRequest request, String path) async {
    final response = request.response;
    final segments = [
      for (final s
          in Uri.tryParse(request.headers.value('destination') ?? '')
                  ?.pathSegments ??
              const <String>[])
        if (s.isNotEmpty) s,
    ];
    if (path.isEmpty ||
        segments.length < 2 ||
        segments.first != serverDavMount) {
      response.statusCode = 400;
      return;
    }
    final to = segments.skip(1).join('/');
    if (tree.file(path) == null && !tree.hasFolder(path)) {
      response.statusCode = 404;
    } else if (!tree.hasFolder(splitPath(to).$1)) {
      response.statusCode = 409;
    } else if (tree.file(to) != null || tree.hasFolder(to)) {
      // The sync never asks to overwrite: it says what it wants gone.
      response.statusCode = 412;
    } else {
      await tree.move(path, to);
      response.statusCode = 201;
    }
  }
}

/// What [ServerDav] can do, which nobody has to measure.
WebDavCapabilities serverCapabilities(DateTime now) => WebDavCapabilities(
  probedAt: now,
  davClasses: const {'1'},
  fileEtags: true,
  collectionEtags: true,
  ifMatch: true,
  ifNoneMatch: true,
  move: true,
  checksums: true,
  ocMtime: true,
  putEtags: true,
  folderMove: true,
);
