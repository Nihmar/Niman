/// Reading a manifest of pictures (#1526).
library;

import 'dart:convert';
import 'dart:typed_data';

import 'package:niman/src/core/run_apart.dart';
import 'package:niman/src/opds/opds_failure.dart';
import 'package:niman/src/opds/pages/online_pages.dart';

/// The most pages a manifest is read for, as an archive is.
const int maxManifestPages = 20000;

/// The pages the Readium manifest in [body] lists, on a background isolate:
/// a manifest of pictures (`application/divina+json`, a comic of OPDS 2.0
/// feeds) whose `readingOrder` is the pages. [base] is the address the
/// manifest came from, which relative links resolve against.
///
/// Tolerant: an item with no address, or whose `type` says it is not a
/// picture, is left out; a size is kept when it is a positive number. Throws
/// an [OpdsParseFailure] when the body is not a manifest or lists no page.
Future<OnlinePages> readPageManifest(Uint8List body, Uri base) async {
  final text = base.toString();
  final listed = await runApart(() => _parse(body, text));
  if (listed == null || listed.isEmpty) {
    throw const OpdsParseFailure('the manifest lists no pages');
  }
  return OnlinePages.listed([
    for (final (url, width, height) in listed)
      (
        url: Uri.parse(url),
        size: width != null && height != null
            ? (width: width, height: height)
            : null,
      ),
  ]);
}

typedef _Listed = (String url, int? width, int? height);

List<_Listed>? _parse(Uint8List body, String base) {
  final Object? json;
  try {
    json = jsonDecode(utf8.decode(body, allowMalformed: true));
  } on FormatException {
    return null;
  }
  if (json is! Map) return null;
  final order = json['readingOrder'];
  if (order is! List) return null;
  final root = Uri.parse(base);
  final pages = <_Listed>[];
  for (final item in order) {
    if (item is! Map) continue;
    final href = item['href'];
    if (href is! String || href.trim().isEmpty) continue;
    final type = item['type'];
    if (type is String &&
        type.isNotEmpty &&
        !type.toLowerCase().startsWith('image/')) {
      continue;
    }
    final Uri url;
    try {
      url = root.resolve(href.trim());
    } on FormatException {
      continue;
    }
    pages.add((
      url.toString(),
      _positive(item['width']),
      _positive(item['height']),
    ));
    if (pages.length >= maxManifestPages) break;
  }
  return pages;
}

int? _positive(Object? value) {
  if (value is num && value.isFinite && value > 0) return value.round();
  return null;
}
