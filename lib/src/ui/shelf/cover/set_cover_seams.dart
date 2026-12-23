import 'dart:typed_data';

import 'package:niman/src/capture/paste/platform_clipboard_files.dart';
import 'package:niman/src/epub/cover/epub_cover_fetch.dart';
import 'package:niman/src/epub/cover/epub_cover_picture.dart';
import 'package:niman/src/epub/cover/epub_cover_prepare.dart';
import 'package:niman/src/library/session.dart';
import 'package:niman/src/ui/shelf/cover/cover_picture_from_clipboard.dart';
import 'package:niman/src/ui/shelf/cover/cover_picture_from_file.dart';
import 'package:niman/src/ui/shelf/cover/cover_picture_from_library.dart';
import 'package:niman/src/ui/shelf/cover/cover_picture_source.dart';

/// What the Set cover dialog asks of the world; a test gives its own.
final class SetCoverSeams {
  /// The app's own, unless given.
  const new({
    this.sources = _sources,
    this.fetch = fetchCoverPicture,
    this.prepare = prepareEpubCover,
  });

  /// The app's own, with the pictures of the library [session] has open.
  factory of(LibrarySession session) => SetCoverSeams(
    sources: [
      _sources.first,
      CoverPictureFromLibrary(session),
      ..._sources.skip(1),
    ],
  );

  static const List<CoverPictureSource> _sources = [
    CoverPictureFromFile(),
    CoverPictureFromClipboard(platformClipboardFiles),
  ];

  /// The buttons that give a picture, in their order.
  final List<CoverPictureSource> sources;

  /// Downloads the picture at an address.
  final Future<Uint8List> Function(Uri url) fetch;

  /// Makes a picture one a book can have.
  final Future<EpubCoverPicture> Function(Uint8List bytes) prepare;
}
