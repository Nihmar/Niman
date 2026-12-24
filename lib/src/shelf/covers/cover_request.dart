/// One cover asked for (#1522).
library;

import 'dart:typed_data';

import 'package:niman/src/shelf/shelf_book.dart';

/// Asks for the cover of [ShelfBook]: `BookCovers.request`.
typedef BookCoverSource = CoverRequest Function(ShelfBook book);

/// A picture on its way (a book's cover, an attachment's thumbnail): the bytes
/// of its JPEG when they come, null when the file has none, could not be read
/// just now, or the request was cancelled.
///
/// A tile that leaves the screen [cancel]s: a picture that has not begun to
/// be made then never is.
final class CoverRequest {
  /// A request answered by [bytes]; `onCancel` is told when it is cancelled.
  const new(this.bytes, [this._onCancel]);

  /// A request already answered with [bytes] (null for none).
  factory answered(Uint8List? bytes) =>
      CoverRequest(Future<Uint8List?>.value(bytes));

  /// The JPEG's bytes, or null. Never throws.
  final Future<Uint8List?> bytes;

  final void Function()? _onCancel;

  /// Gives the request up. Safe to call after it ended, and twice.
  void cancel() => _onCancel?.call();
}
