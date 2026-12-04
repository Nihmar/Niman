/// The picture an annotation of a comic carries (#1420): the page, or the area
/// of it that was annotated, as a JPEG.
///
/// It is made when the reader asks to annotate, so that the sheet can show
/// it; it is written into the library's attachments folder only when the
/// annotation is saved (`storeAnnotationPicture`), and the note embeds it from
/// there, written as every other embed of the library is (`attachmentEmbed`).
library;

import 'dart:typed_data';

import 'package:meta/meta.dart';
import 'package:niman/src/core/settings/library_settings.dart' show LinkType;
import 'package:niman/src/library/attachment_store.dart';
import 'package:niman/src/links/attachment_embed.dart';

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

  /// The line that embeds the stored picture in the note at library-relative
  /// [note], as [linkType] writes an embed (`attachmentEmbed`):
  /// `![[Attachments/Saga - p12 - 4f3a.jpg]]` for wikilinks,
  /// `![](../Attachments/Saga%20-%20p12%20-%204f3a.jpg)` for Markdown links,
  /// written from the note's folder; null while the picture is not stored.
  String? embed(LinkType linkType, {required String note}) {
    final stored = path;
    if (stored == null) return null;
    return attachmentEmbed(
      relativePath: stored,
      label: '',
      linkType: linkType,
      note: note,
    );
  }
}

/// A picture written by `storeAnnotationPicture`: where it is, and whether
/// that save made the file, as against finding the same picture already
/// there (a file this save did not make is not this save's to remove).
typedef StoredAnnotationPicture = ({AnnotationPicture picture, bool created});

/// Writes [picture] into the attachments [folder] of the library at
/// [libraryRoot] and gives it back with its path: a name from the comic and
/// the page, and a few characters of the picture's own hash (the same crop
/// is one file).
Future<StoredAnnotationPicture> storeAnnotationPicture(
  AnnotationPicture picture, {
  required String libraryRoot,
  required String folder,
}) async {
  final stored = await storeNamedAttachmentBytes(
    libraryRoot: libraryRoot,
    bytes: picture.bytes,
    name: picture.name,
    extension: '.jpg',
    attachmentsFolder: folder,
  );
  return (picture: picture.storedAt(stored.path), created: stored.created);
}
