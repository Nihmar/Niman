/// Choosing a publication's cover and thumbnail.
library;

import 'package:niman/src/opds/opds_json.dart';
import 'package:niman/src/opds/opds_json_link_parser.dart';
import 'package:niman/src/opds/opds_link.dart';

/// The cover and the thumbnail of a publication, chosen from its `images`.
///
/// OPDS 2.0 lists the same cover at several sizes and names none of them the
/// thumbnail: the largest is the cover and a smaller one the thumbnail.
final class OpdsJsonImages {
  const new _({this.cover, this.thumbnail});

  /// Chooses from the image objects [json] lists, their addresses resolved
  /// against [base].
  ///
  /// A link that says it is a thumbnail (`http://opds-spec.org/image/
  /// thumbnail`, or `thumbnail`) is the thumbnail. The cover is the largest
  /// of the pictures that say they are covers, or of all of them when none
  /// does; the thumbnail, when none says so, is the smallest picture if that
  /// is smaller than the cover. A picture that does not say its size ranks
  /// last, and two of one size make no thumbnail.
  factory choose(Object? json, Uri base) {
    final pictures = <_Picture>[
      for (final raw in OpdsJson.list(json)) ?_picture(raw, base),
    ];
    final thumbnails = [
      for (final picture in pictures)
        if (picture.isThumbnail) picture,
    ];
    final covers = [
      for (final picture in pictures)
        if (!picture.isThumbnail) picture,
    ];
    if (covers.isEmpty) {
      return OpdsJsonImages._(
        cover: thumbnails.isEmpty ? null : thumbnails.first.link,
      );
    }
    final named = [
      for (final picture in covers)
        if (picture.isCover) picture,
    ];
    final cover = _largest(named.isEmpty ? covers : named);
    if (thumbnails.isNotEmpty) {
      return OpdsJsonImages._(
        cover: cover.link,
        thumbnail: thumbnails.first.link,
      );
    }
    final smallest = _smallest(covers);
    return OpdsJsonImages._(
      cover: cover.link,
      thumbnail: smallest != null && smallest.area < cover.area
          ? smallest.link
          : null,
    );
  }

  /// The picture to show large, or null when there is none.
  final OpdsLink? cover;

  /// The picture to show in a list, or null when no smaller one is offered.
  final OpdsLink? thumbnail;

  static _Picture? _picture(Object? raw, Uri base) {
    final link = OpdsJsonLinkParser.parse(raw, base);
    if (link == null) return null;
    final type = (link.type ?? '').toLowerCase();
    if (type.isNotEmpty && !type.startsWith('image/')) return null;
    final object = OpdsJson.map(raw)!;
    return _Picture(
      link,
      width: OpdsJson.integer(object['width']),
      height: OpdsJson.integer(object['height']),
    );
  }

  static _Picture _largest(List<_Picture> pictures) {
    var best = pictures.first;
    for (final picture in pictures) {
      if (picture.area > best.area) best = picture;
    }
    return best;
  }

  static _Picture? _smallest(List<_Picture> pictures) {
    _Picture? best;
    for (final picture in pictures) {
      if (picture.area > 0 && (best == null || picture.area < best.area)) {
        best = picture;
      }
    }
    return best;
  }
}

final class _Picture {
  const new(this.link, {this.width, this.height});

  final OpdsLink link;
  final int? width;
  final int? height;

  int get area => (width ?? height ?? 0) * (height ?? width ?? 0);

  bool get isThumbnail =>
      link.hasRel('http://opds-spec.org/image/thumbnail') ||
      link.hasRel('thumbnail');

  bool get isCover =>
      link.hasRel('http://opds-spec.org/image') || link.hasRel('cover');
}
