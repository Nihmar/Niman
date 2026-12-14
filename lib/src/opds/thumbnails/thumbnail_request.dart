/// One thumbnail asked for (#1521).
library;

import 'dart:async';
import 'dart:typed_data';

/// A thumbnail on its way: its [bytes] when they come, null when there is
/// none — the entry has no thumbnail, the catalog would not give it, the
/// request was cancelled — and a row draws its placeholder.
///
/// A row that scrolls out of sight [cancel]s: a request that has not begun
/// then never goes to the catalog.
final class ThumbnailRequest {
  /// A request answered by [bytes]; `onCancel` is told when it is cancelled.
  const new(this.bytes, [this._onCancel]);

  /// A request already answered with [bytes] (null for none).
  factory answered(Uint8List? bytes) =>
      ThumbnailRequest(Future<Uint8List?>.value(bytes));

  /// The image's bytes, or null. Never throws.
  final Future<Uint8List?> bytes;

  final void Function()? _onCancel;

  /// Gives the request up. Safe to call after it ended, and twice.
  void cancel() => _onCancel?.call();
}
