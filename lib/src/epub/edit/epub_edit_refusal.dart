/// Why a book may not be edited.
enum EpubEditRefusal {
  /// DRM: something in the book encrypts it or licenses it. Never worked
  /// around.
  protected,

  /// The book is signed: any change breaks the signature.
  signed,

  /// Its zip is not one that can be written back safely (Zip64, entries
  /// encrypted by the zip, duplicate names, bytes before the first record,
  /// a directory that disagrees with the records).
  unsupportedZip,

  /// The file is not a zip.
  notABook,

  /// The file could not be read.
  unreadable,
}
