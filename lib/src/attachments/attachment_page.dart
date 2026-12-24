import 'package:flutter/foundation.dart';
import 'package:niman/src/attachments/attachment.dart';

/// Some attachments in an order, and where the ones after them start.
@immutable
final class AttachmentPage {
  /// The page of [files]; [next] is null on the last.
  const new(this.files, {this.next});

  /// The files.
  final List<Attachment> files;

  /// What the page after is asked with.
  final AttachmentCursor? next;
}

/// The last row of a page: what the order goes by, and the row's id.
typedef AttachmentCursor = ({Object key, int id});

/// How many files a filter lists, and the bytes they take.
typedef AttachmentTotal = ({int files, int bytes});
