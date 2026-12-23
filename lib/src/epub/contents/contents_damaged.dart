/// A book whose contents list is in a document that is not well-formed: a
/// reader makes what it can of it, but it cannot be edited in place.
final class ContentsDamaged implements Exception {
  /// Refuses for [detail], for the log.
  const new(this.detail);

  /// What exactly.
  final String detail;

  @override
  String toString() => 'ContentsDamaged: $detail';
}
