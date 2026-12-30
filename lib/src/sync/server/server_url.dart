/// How a library's destination names a space on a sync server: the address
/// of the server, with the space at the end, in the one column WebDAV
/// addresses are in (`niman+https://notes.example.org/s/<space>`).
library;

/// Whether [url], a destination's address, is of a sync server.
bool isServerUrl(String url) => serverPlace(url) != null;

/// The server and the space [url] names, or null when it is no such address.
({Uri server, String space})? serverPlace(String url) {
  final uri = Uri.tryParse(url.trim());
  if (uri == null || !uri.scheme.startsWith('niman+')) return null;
  final segments = [
    for (final s in uri.pathSegments)
      if (s.isNotEmpty) s,
  ];
  if (segments.length < 2 || segments[segments.length - 2] != 's') return null;
  return (
    server: uri.replace(
      scheme: uri.scheme.substring('niman+'.length),
      pathSegments: segments.sublist(0, segments.length - 2),
    ),
    space: segments.last,
  );
}

/// The destination address of [space] on [server].
Uri serverUrl(Uri server, String space) => server.replace(
  scheme: 'niman+${server.scheme}',
  pathSegments: [...server.pathSegments.where((s) => s.isNotEmpty), 's', space],
);

/// The address a person typed: `https://` when they gave no scheme, no path
/// slash at the end. Null when it is none.
Uri? parseServerAddress(String text) {
  final trimmed = text.trim();
  if (trimmed.isEmpty) return null;
  final uri = Uri.tryParse(
    trimmed.contains('://') ? trimmed : 'https://$trimmed',
  );
  if (uri == null ||
      (uri.scheme != 'http' && uri.scheme != 'https') ||
      uri.host.isEmpty ||
      uri.userInfo.isNotEmpty) {
    return null;
  }
  return Uri(
    scheme: uri.scheme,
    host: uri.host,
    port: uri.hasPort ? uri.port : null,
    pathSegments: uri.pathSegments.where((s) => s.isNotEmpty),
  );
}
