/// What a `ComicInfo.xml` says of a comic's reading direction (#1420).
library;

/// The `Manga` field of a `ComicInfo.xml`.
enum ComicManga {
  /// Not said, or not a value the schema knows.
  unknown,

  /// Said not to be a manga.
  no,

  /// A manga: read right to left, in ComicRack's use of the field.
  yes,

  /// A manga, said to be read right to left.
  yesAndRightToLeft;

  /// The value written as [text], ignoring its case; [unknown] for any
  /// other.
  static ComicManga parse(String? text) => switch (text?.trim().toLowerCase()) {
    'no' => no,
    'yes' => yes,
    'yesandrighttoleft' => yesAndRightToLeft,
    _ => unknown,
  };
}
