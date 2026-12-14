/// How far a download has got (#1521).
library;

import 'package:meta/meta.dart';

/// The bytes received so far, and the total when the server said it.
@immutable
final class DownloadProgress {
  /// [received] bytes of [total], when it is known.
  const new(this.received, [this.total]);

  /// Nothing received yet.
  static const DownloadProgress none = DownloadProgress(0);

  /// The bytes written so far.
  final int received;

  /// The length the server announced; null when it did not.
  final int? total;

  /// How far along, 0 to 1; null when the total is not known.
  double? get fraction {
    final all = total;
    if (all == null || all <= 0) return null;
    return (received / all).clamp(0.0, 1.0);
  }

  @override
  bool operator ==(Object other) =>
      other is DownloadProgress &&
      other.received == received &&
      other.total == total;

  @override
  int get hashCode => Object.hash(received, total);

  @override
  String toString() => 'DownloadProgress($received/${total ?? '?'})';
}
