/// A way to obtain a publication.
library;

import 'package:meta/meta.dart';
import 'package:niman/src/opds/opds_acquisition_kind.dart';
import 'package:niman/src/opds/opds_drm.dart';
import 'package:niman/src/opds/opds_format.dart';
import 'package:niman/src/opds/opds_link.dart';

/// One acquisition link of an entry: a file the catalog offers, in one
/// format, with the DRM it carries.
@immutable
final class OpdsAcquisition {
  /// An acquisition over [link], offering [format]; [indirectTypes] are the
  /// media types its `opds:indirectAcquisition` elements name, nested ones
  /// flattened.
  const new({
    required this.link,
    required this.kind,
    required this.format,
    this.indirectTypes = const [],
  });

  /// The link to follow.
  final OpdsLink link;

  /// How the link says the publication is obtained.
  final OpdsAcquisitionKind kind;

  /// The format of the file at the end of the link.
  final OpdsFormat format;

  /// The media types behind the link, when it is not the file itself: the
  /// final publication of a protected or bundled acquisition.
  final List<String> indirectTypes;

  /// The address to fetch.
  Uri get url => link.url;

  /// Whether the file is protected: the link's own type or any indirect
  /// type is Adobe ADEPT or Readium LCP.
  bool get isProtected =>
      OpdsDrm.isProtectedType(link.type) ||
      indirectTypes.any(OpdsDrm.isProtectedType);

  /// Whether the link leads to the file through something else (a store
  /// page, a bundle, a license): [format] is then the publication behind it.
  bool get isIndirect => indirectTypes.isNotEmpty;

  /// Whether Niman can take this one: a format it opens, no DRM, and a link
  /// that leads straight to the file.
  bool get isOpenable =>
      format.isOpenable && !isProtected && !isIndirect && kind.isDirect;
}
