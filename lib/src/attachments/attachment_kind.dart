/// The kinds the attachments of a library are filtered by (#1580).
library;

import 'package:path/path.dart' as p;

/// What an attachment is, by its extension. [stored] is what the index writes:
/// never renumber.
///
/// The extensions are here once: the index sorts the files by them too
/// (`attachments_table.dart`).
enum AttachmentKind {
  /// A picture.
  image(0, {
    '.png', '.jpg', '.jpeg', '.gif', '.webp', '.bmp', //
    '.svg', '.tif', '.tiff', '.heic', '.avif',
  }),

  /// A sound.
  audio(1, {
    '.mp3', '.wav', '.m4a', '.ogg', '.oga', '.opus', '.aac', '.flac', //
    '.3gp',
  }),

  /// Something to read: text, a page of the web, an office document, a book.
  document(2, {
    '.txt', '.text', '.markdown', //
    '.html', '.htm', '.xhtml',
    '.csv', '.tsv', '.xls', '.xlsx', '.ods',
    '.doc', '.docx', '.odt', '.rtf',
    '.ppt', '.pptx', '.odp',
    ...bookExtensions,
  }),

  /// Anything else: a video, an archive, code.
  other(3, {});

  new(this.stored, this.extensions);

  /// The value of the index's `kind` column.
  final int stored;

  /// The extensions of the kind, lowercase, each with its dot; none for
  /// [other], which is what no other kind has.
  final Set<String> extensions;

  /// What the Shelf holds. Being read is their use, so they are never among
  /// the unused files (#1581).
  static const Set<String> bookExtensions = {
    '.pdf', '.epub', '.cbz', '.cbr', '.cb7', '.cbt', //
  };

  /// The kind the index stored as [value].
  static AttachmentKind fromStored(int value) =>
      values.firstWhere((kind) => kind.stored == value);

  /// The kind of the file at [path].
  static AttachmentKind of(String path) {
    final extension = p.extension(path).toLowerCase();
    return values.firstWhere(
      (kind) => kind.extensions.contains(extension),
      orElse: () => other,
    );
  }
}
