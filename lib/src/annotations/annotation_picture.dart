/// The picture an annotation of a comic carries (#1420): the page, or the area
/// of it that was annotated, as a JPEG.
///
/// It is made when the reader asks to annotate, so that the sheet can show
/// it; it is written into the library's attachments folder only when the
/// annotation is saved (`storeAnnotationPicture`), and the note embeds it from
/// there.
library;

import 'dart:typed_data';

import 'package:meta/meta.dart';
import 'package:niman/src/core/settings/library_settings.dart' show LinkType;
import 'package:niman/src/library/attachment_store.dart';
import 'package:niman/src/links/place_link.dart';
import 'package:path/path.dart' as p;

/// A JPEG that goes with an annotation, and where it is once stored.
@immutable
final class AnnotationPicture {
  /// A picture [bytes] long, to be stored under a name that starts with
  /// [name].
  const new({required this.bytes, required this.name, this.path});

  /// The JPEG.
  final Uint8List bytes;

  /// What the file's name starts with: the comic and the page, `Saga - p12`.
  final String name;

  /// The picture's library-relative path once it is stored; null before.
  final String? path;

  /// This picture, stored at [path].
  AnnotationPicture storedAt(String path) =>
      AnnotationPicture(bytes: bytes, name: name, path: path);

  /// The line that embeds the stored picture in a note, as [linkType] writes
  /// an embed: `![[Saga - p12 - 4f3a.jpg]]` for wikilinks, `![](path)` with
  /// the library-relative path for Markdown links; null while the picture is
  /// not stored.
  String? embed(LinkType linkType) {
    final stored = path;
    if (stored == null) return null;
    return linkType == LinkType.markdown
        ? '![](${markdownHref(stored)})'
        : '![[${p.posix.basename(stored)}]]';
  }
}

/// Writes [picture] into the attachments [folder] of the library at
/// [libraryRoot] and gives it back with its path: a name from the comic and
/// the page, and a few characters of the picture's own hash (the same crop
/// is one file).
Future<AnnotationPicture> storeAnnotationPicture(
  AnnotationPicture picture, {
  required String libraryRoot,
  required String folder,
}) async => picture.storedAt(
  await storeNamedAttachmentBytes(
    libraryRoot: libraryRoot,
    bytes: picture.bytes,
    name: picture.name,
    extension: '.jpg',
    attachmentsFolder: folder,
  ),
);
