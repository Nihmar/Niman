import 'package:niman/src/attachments/attachment.dart';
import 'package:niman/src/attachments/unused/attachment_mention.dart';

/// What the check right before a removal says of the files asked about
/// (#1581).
final class UnusedVerdict {
  /// Creates the verdict.
  const new({
    required this.unused,
    required this.used,
    required this.mentioned,
    required this.complete,
  });

  /// The files nothing uses and no text names, as the index has them now.
  final List<Attachment> unused;

  /// The paths nothing is to be done to: a file that got a use since it was
  /// listed, one that is a book, one that is not there any more.
  final List<String> used;

  /// The files nothing uses whose name a text has, by path.
  final Map<String, AttachmentMention> mentioned;

  /// Whether everything was read and the index is up with the disk. When it
  /// is not, a use may be missing: nothing at all may be removed.
  final bool complete;
}
