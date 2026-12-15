/// What is known of a comic without reading its pages (#1420).
library;

import 'package:meta/meta.dart';
import 'package:niman/src/comic/comic_info.dart';
import 'package:niman/src/comic/comic_page.dart';
import 'package:niman/src/comic/picture_size.dart';

/// A comic's pages, its description, its key and how it is read, as far as
/// the archive's directory says: what a session opens with, and what the
/// cache keeps so that a comic opened again does not read its archive.
@immutable
final class ComicManifest {
  /// A manifest.
  const new({
    required this.pages,
    required this.sizes,
    required this.key,
    required this.costly,
    this.info,
  });

  /// Reads the manifest from the JSON of [toJson]; null when it is not that,
  /// or is of another version.
  static ComicManifest? fromJson(Object? json) {
    if (json is! Map<String, Object?> || json['version'] != _version) {
      return null;
    }
    final names = json['names'];
    final bytes = json['bytes'];
    final crcs = json['crcs'];
    final sizes = json['sizes'];
    final key = json['key'];
    if (names is! List<Object?> ||
        bytes is! List<Object?> ||
        crcs is! List<Object?> ||
        sizes is! List<Object?> ||
        key is! String ||
        json['costly'] is! bool ||
        names.length != bytes.length ||
        names.length != crcs.length ||
        names.length != sizes.length) {
      return null;
    }
    final pages = <ComicPage>[];
    final measured = <PictureSize?>[];
    for (var i = 0; i < names.length; i++) {
      final name = names[i];
      final size = bytes[i];
      final crc = crcs[i];
      final shape = sizes[i];
      if (name is! String || size is! int || (crc != null && crc is! int)) {
        return null;
      }
      pages.add(ComicPage(name: name, size: size, crc32: crc as int?));
      measured.add(switch (shape) {
        [final int width, final int height] => (width: width, height: height),
        _ => null,
      });
    }
    return ComicManifest(
      pages: pages,
      sizes: measured,
      key: key,
      costly: json['costly']! as bool,
      info: ComicInfo.fromJson(json['info']),
    );
  }

  // 2: the description's writer and language (#1522); a manifest kept
  // before them would read as a comic without either.
  static const int _version = 2;

  /// The pages, in reading order.
  final List<ComicPage> pages;

  /// The pages' sizes: null for a page not measured yet, or one that could
  /// not be.
  final List<PictureSize?> sizes;

  /// The comic's key outside a library (`comicKey`).
  final String key;

  /// Whether the archive is costly to read a page from (`comic_costly.dart`).
  final bool costly;

  /// What its `ComicInfo.xml` says; null when it has none.
  final ComicInfo? info;

  /// This with [sizes] as the pages' sizes.
  ComicManifest withSizes(List<PictureSize?> sizes) => ComicManifest(
    pages: pages,
    sizes: sizes,
    key: key,
    costly: costly,
    info: info,
  );

  /// This as JSON, for the cache.
  Map<String, Object?> toJson() => {
    'version': _version,
    'key': key,
    'costly': costly,
    'names': [for (final page in pages) page.name],
    'bytes': [for (final page in pages) page.size],
    'crcs': [for (final page in pages) page.crc32],
    'sizes': [
      for (final size in sizes)
        if (size == null) null else [size.width, size.height],
    ],
    if (info case final value?) 'info': value.toJson(),
  };
}
