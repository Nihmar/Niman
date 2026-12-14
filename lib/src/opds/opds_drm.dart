/// Which media types mean a publication is protected by DRM.
library;

/// The media types of a protected acquisition: Adobe ADEPT and Readium LCP.
abstract final class OpdsDrm {
  /// The Adobe ADEPT rights file.
  static const String adept = 'application/vnd.adobe.adept+xml';

  /// The Readium LCP license.
  static const String lcp = 'application/vnd.readium.lcp.license.v1.0+json';

  /// Whether [type], a link's or an indirect acquisition's, marks
  /// protection: an ADEPT or LCP file, or any type with the `+lcp` suffix
  /// LCP-protected publications carry (`application/pdf+lcp`).
  static bool isProtectedType(String? type) {
    if (type == null) return false;
    final end = type.indexOf(';');
    final media = (end < 0 ? type : type.substring(0, end))
        .trim()
        .toLowerCase();
    return media == adept || media == lcp || media.endsWith('+lcp');
  }
}
