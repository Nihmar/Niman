import 'dart:io' show HttpDate, HttpException;

import 'package:meta/meta.dart';
import 'package:niman/src/sync/webdav/multistatus_reader.dart';
import 'package:niman/src/sync/webdav/multistatus_response.dart';
import 'package:niman/src/sync/webdav/webdav_failure.dart';
import 'package:xml/xml.dart' show XmlException;

/// The PROPFIND body the client sends: the properties the sync reads, by
/// name. Never `allprop`, which makes some servers compute expensive
/// properties (quota, dead properties) for every item.
const String propfindBody =
    '<?xml version="1.0" encoding="utf-8"?> '
    '<d:propfind xmlns:d="DAV:" xmlns:oc="http://owncloud.org/ns"> '
    '<d:prop>'
    '<d:resourcetype/>'
    '<d:getetag/>'
    '<d:getcontentlength/>'
    '<d:getlastmodified/>'
    '<oc:fileid/>'
    '<oc:checksums/>'
    '</d:prop>'
    '</d:propfind>';

/// One item of a PROPFIND answer.
@immutable
final class WebDavResource {
  /// Describes the item at [path].
  const new({
    required this.path,
    required this.isCollection,
    this.etag,
    this.size,
    this.modified,
    this.fileId,
    this.checksums = const {},
  });

  /// Relative to the client's base URL, decoded, `/`-separated, with no
  /// leading or trailing slash; `''` is the base folder itself.
  final String path;

  /// Whether the item is a folder.
  final bool isCollection;

  /// `getetag` exactly as sent (quotes included; a weak `W/` is kept
  /// too, since change detection compares it as it is), or null when the
  /// server has none. A weak validator is never replayed as `If-Match`:
  /// strong comparison could not match it ([guardEtag]).
  final String? etag;

  /// [etag] when it can guard an `If-Match`, or null when it cannot: there
  /// is none, or it is weak ([ifMatchGuard]). What a write that relies on
  /// the precondition must ask, rather than [etag] — a write planned on a
  /// weak one goes out unguarded and needs the remote checked first.
  String? get guardEtag => ifMatchGuard(etag);

  /// `getcontentlength`, or null (folders, servers that omit it).
  final int? size;

  /// `getlastmodified` in UTC (one-second resolution), or null.
  final DateTime? modified;

  /// `oc:fileid`, or null.
  final String? fileId;

  /// `oc:checksums` as lowercase algorithm → lowercase hex, e.g.
  /// `{'sha1': '…'}`; empty when the server offers none.
  final Map<String, String> checksums;

  /// The last path segment; `''` for the base folder.
  String get name => path.substring(path.lastIndexOf('/') + 1);

  @override
  bool operator ==(Object other) =>
      other is WebDavResource &&
      other.path == path &&
      other.isCollection == isCollection &&
      other.etag == etag &&
      other.size == size &&
      other.modified == modified &&
      other.fileId == fileId &&
      _sameMap(other.checksums, checksums);

  @override
  int get hashCode =>
      Object.hash(path, isCollection, etag, size, modified, fileId);

  @override
  String toString() =>
      'WebDavResource(${path.isEmpty ? '.' : path}'
      '${isCollection ? '/' : ', ${size ?? '?'} b'}'
      '${etag == null ? '' : ', etag $etag'})';
}

bool _sameMap(Map<String, String> a, Map<String, String> b) =>
    a.length == b.length && a.entries.every((e) => b[e.key] == e.value);

/// [etag] when it can guard an `If-Match`, or null when it cannot.
///
/// `If-Match` uses strong comparison (RFC 7232, 3.1), and a weak validator
/// (`W/"x"`, which servers like Nextcloud hand out) is never strong, so it
/// can never match: sent, it turns every guarded `PUT`/`DELETE` into a 412,
/// forever. There is no legal way to make it strong, so it guards nothing —
/// and the planner, the engine and the client all read it through here, so
/// a write that cannot carry the precondition is one they all know is
/// unguarded, and checks the remote itself first.
String? ifMatchGuard(String? etag) {
  if (etag == null || etag.startsWith('W/') || etag.startsWith('w/')) {
    return null;
  }
  return etag;
}

/// Whether ETags [a] and [b] name the same version, by weak comparison
/// (RFC 7232, 2.3.2): a `W/` does not count, and neither do the quotes
/// `OC-ETag` leaves out. What a `PUT` answered is compared with what a
/// listing serves, and a server may say the one with the other's
/// spelling.
bool sameEtag(String a, String b) => _bareEtag(a) == _bareEtag(b);

String _bareEtag(String etag) {
  final strong = etag.startsWith('W/') || etag.startsWith('w/')
      ? etag.substring(2)
      : etag;
  return strong.replaceAll('"', '');
}

/// The items of a `207 Multi-Status` [body], with paths made relative to
/// [base] (the folder URL the client was created with, trailing slash
/// included).
///
/// Tolerant the way real servers need: any namespace prefix, elements
/// with no namespace at all, hrefs as absolute URLs or absolute paths,
/// percent-encoded in any style, property values in several propstats.
/// Only `200` propstats count, and a response that answers for nothing
/// is not an item: one whose own `status` is not a 2xx, or whose every
/// propstat failed. Some servers answer a `PROPFIND` for a missing file
/// that way — a `207` with a `404` inside — and taking it for the file
/// made a new file look taken on the server, so it never uploaded
/// (#163). A response whose href lies outside [base]
/// is reported through [onSkipped] and left out; an unparsable document
/// throws [WebDavProtocolFailure].
///
/// A server behind a reverse proxy that mounts it under a path prefix
/// answers with the hrefs it knows — its own, without the prefix the
/// client asked through. [_prefixDrop] works out how many leading
/// segments of [base] the answer leaves off, so those hrefs still
/// resolve; see its doc for what keeps that from accepting anything.
List<WebDavResource> parseMultistatus(
  String body,
  Uri base, {
  void Function(String href)? onSkipped,
}) {
  final List<MultistatusResponse> responses;
  try {
    responses = MultistatusReader.read(
      body,
      onWrongRoot: (name) =>
          throw WebDavProtocolFailure('expected a multistatus, got <$name>'),
    );
  } on XmlException catch (e) {
    throw WebDavProtocolFailure('unparsable multistatus: ${e.message}');
  }
  final hrefs = [for (final response in responses) response.href?.trim() ?? ''];
  // Resolved once each: which prefix the server leaves off is asked of all of
  // them, once per segment of the base.
  final paths = [for (final href in hrefs) _hrefSegments(href, base)];
  final baseSegments = _segments(base);
  final expected = baseSegments.sublist(_prefixDrop(paths, baseSegments));
  final resources = <WebDavResource>[];
  for (var i = 0; i < responses.length; i++) {
    final response = responses[i];
    final href = hrefs[i];
    if (href.isEmpty) continue;
    final relative = _relativePath(paths[i], expected);
    if (relative == null) {
      onSkipped?.call(href);
      continue;
    }
    if (!_answers(response)) continue;
    final answered = response.propstats.where((p) => _isOk(p.status));
    // The first propstat that has the property, as the server ordered them.
    MultistatusPropstat? holding(String name) => answered
        .where((propstat) => propstat.properties.containsKey(name))
        .firstOrNull;
    String? text(String name) {
      final value = holding(name)?.properties[name]?.trim();
      return value == null || value.isEmpty ? null : value;
    }

    resources.add(
      WebDavResource(
        path: relative,
        isCollection:
            (holding('resourcetype')?.isCollection ?? false) ||
            href.endsWith('/'),
        etag: text('getetag'),
        size: int.tryParse(text('getcontentlength') ?? ''),
        modified: _date(text('getlastmodified')),
        fileId: text('fileid'),
        checksums: _checksums(text('checksums')),
      ),
    );
  }
  return resources;
}

/// The three digits of a `status` line (`HTTP/1.1 200 OK`).
final _statusCode = RegExp(r'\s(\d{3})\b');

/// Whether a `status` line, when there is one, is a 2xx.
bool _isOk(String? status) {
  if (status == null) return true;
  final code = _statusCode.firstMatch(' $status')?.group(1);
  return code != null && code.startsWith('2');
}

/// Whether a `response` answers for a resource that is there: its own
/// status (RFC 4918 lets a response carry one instead of propstats) is a
/// 2xx, and when it has propstats, at least one of them succeeded.
bool _answers(MultistatusResponse response) {
  if (!_isOk(response.status)) return false;
  final propstats = response.propstats;
  return propstats.isEmpty || propstats.any((p) => _isOk(p.status));
}

DateTime? _date(String? text) {
  if (text == null) return null;
  try {
    return HttpDate.parse(text);
  } on HttpException {
    return DateTime.tryParse(text)?.toUtc();
  }
}

final _whitespace = RegExp(r'\s+');

/// `SHA1:ab MD5:cd` → `{sha1: ab, md5: cd}`.
Map<String, String> _checksums(String? text) {
  if (text == null) return const {};
  final result = <String, String>{};
  for (final token in text.split(_whitespace)) {
    final colon = token.indexOf(':');
    if (colon <= 0 || colon == token.length - 1) continue;
    result[token.substring(0, colon).toLowerCase()] = token
        .substring(colon + 1)
        .toLowerCase();
  }
  return result;
}

/// Decoded, non-empty path segments of [uri].
List<String> _segments(Uri uri) => [
  for (final segment in uri.pathSegments)
    if (segment.isNotEmpty) segment,
];

/// A `%` not followed by two hex digits, which decoding would reject.
final _badEscape = RegExp('%(?![0-9a-fA-F]{2})');

/// How many leading segments of [baseSegments] the server's hrefs leave
/// off, which is what a reverse proxy mounting it under a path prefix
/// costs: the client asks through `/omv/webdav/…`, the server answers
/// about `/webdav/…` because that is the only path it knows.
///
/// Chosen as the drop that places the most hrefs inside the
/// destination, ties going to the smallest — so a server that needs no
/// allowance keeps the exact match, and one href cannot move the
/// mapping for the rest. The last segment of the base is never dropped:
/// the destination folder's own name always has to appear, so this
/// widens what counts as inside the destination by a known prefix
/// rather than accepting anything the server cares to name.
int _prefixDrop(List<List<String>?> paths, List<String> baseSegments) {
  var best = 0;
  var bestMatches = -1;
  for (var drop = 0; drop < baseSegments.length; drop++) {
    final expected = baseSegments.sublist(drop);
    var matches = 0;
    for (final path in paths) {
      if (_isUnder(path, expected)) matches++;
    }
    if (matches > bestMatches) {
      bestMatches = matches;
      best = drop;
    }
  }
  return best;
}

/// The decoded path segments [href] names, seen from [base], or null for an
/// href that is empty or no URL.
List<String>? _hrefSegments(String href, Uri base) {
  if (href.isEmpty || _badEscape.hasMatch(href)) return null;
  try {
    return _segments(base.resolve(href));
  } on FormatException {
    return null;
  }
}

/// Whether [path] is [folder] or lies in it.
bool _isUnder(List<String>? path, List<String> folder) {
  if (path == null || path.length < folder.length) return false;
  for (var i = 0; i < folder.length; i++) {
    if (path[i] != folder[i]) return false;
  }
  return true;
}

/// [path] below the [expected] segments, or null when it is elsewhere.
String? _relativePath(List<String>? path, List<String> expected) =>
    _isUnder(path, expected) ? path!.sublist(expected.length).join('/') : null;
