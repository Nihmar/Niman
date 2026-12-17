/// Reading an acquisition link.
library;

import 'package:niman/src/opds/opds_acquisition.dart';
import 'package:niman/src/opds/opds_acquisition_kind.dart';
import 'package:niman/src/opds/opds_drm.dart';
import 'package:niman/src/opds/opds_format.dart';
import 'package:niman/src/opds/opds_link.dart';
import 'package:niman/src/opds/opds_xml.dart';
import 'package:xml/xml.dart';

/// Turns an acquisition link, of either version of OPDS, into an
/// [OpdsAcquisition].
abstract final class OpdsAcquisitionParser {
  /// The acquisition [element] describes, as [link], or null when its `rel`
  /// is not an acquisition relation.
  static OpdsAcquisition? parse(XmlElement element, OpdsLink link) {
    final indirect = <String>[];
    _collect(element, indirect);
    return fromLink(link, indirect);
  }

  /// The acquisition [link] is, with [indirect] the media types behind it
  /// (nested ones flattened), or null when its `rel` is not an acquisition
  /// relation.
  static OpdsAcquisition? fromLink(OpdsLink link, List<String> indirect) {
    final kind = OpdsAcquisitionKind.fromRel(link.rel);
    if (kind == null) return null;
    return OpdsAcquisition(
      link: link,
      kind: kind,
      format: _format(link, indirect),
      indirectTypes: indirect,
    );
  }

  /// The media types of the `opds:indirectAcquisition` elements below
  /// [element], however deeply they nest.
  static void _collect(XmlElement element, List<String> into) {
    for (final child in element.childElements) {
      if (child.localName != 'indirectAcquisition') continue;
      final type = child.attribute('type');
      if (type != null && type.isNotEmpty) into.add(type);
      _collect(child, into);
    }
  }

  /// The format at the end of [link]: its media type first, then what is
  /// behind it, then the name of the file, then the link's title.
  static OpdsFormat _format(OpdsLink link, List<String> indirect) {
    final typed = OpdsDrm.isProtectedType(link.type)
        ? null
        : OpdsFormat.fromType(link.type);
    if (typed != null && typed != OpdsFormat.other) {
      return _refine(typed, link);
    }
    final behind = _behind(indirect);
    if (behind != null) return behind;
    return OpdsFormat.fromName(link.url.path) ??
        OpdsFormat.fromLabel(link.title) ??
        OpdsFormat.fromName(link.title) ??
        typed ??
        OpdsFormat.other;
  }

  /// Mobipocket and KF8 share a media type on some servers: the file's
  /// extension, or the link's title, tells them apart.
  static OpdsFormat _refine(OpdsFormat typed, OpdsLink link) {
    if (typed != OpdsFormat.mobi) return typed;
    final named =
        OpdsFormat.fromName(link.url.path) ?? OpdsFormat.fromLabel(link.title);
    return named == OpdsFormat.azw3 ? OpdsFormat.azw3 : typed;
  }

  /// The format of the publication behind a container or a protection
  /// wrapper: an openable one when there is one.
  static OpdsFormat? _behind(List<String> indirect) {
    OpdsFormat? first;
    for (final type in indirect) {
      if (OpdsDrm.isProtectedType(type)) continue;
      final format = OpdsFormat.fromType(type);
      if (format == null || format == OpdsFormat.other) continue;
      if (format.isOpenable) return format;
      first ??= format;
    }
    return first;
  }
}
