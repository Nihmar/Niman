/// One `response` of a multistatus document, as text: what
/// `MultistatusReader` takes from it and `parseMultistatus` makes a
/// `WebDavResource` of.
final class MultistatusResponse {
  /// The first `href`, or null when there is none.
  String? href;

  /// The response's own `status` line, or null: RFC 4918 lets a response
  /// carry one instead of propstats.
  String? status;

  /// Its propstats, in order.
  final List<MultistatusPropstat> propstats = [];
}

/// One `propstat` of a response: properties, and the status they share.
final class MultistatusPropstat {
  /// The `status` line, or null when the server left it out.
  String? status;

  /// The text of each property the sync reads, by local name; one the
  /// propstat names twice keeps the first.
  final Map<String, String> properties = {};

  /// Whether the `resourcetype` holds a `collection`.
  bool isCollection = false;
}
