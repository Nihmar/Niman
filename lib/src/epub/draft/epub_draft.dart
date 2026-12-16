/// The changes made to a book and not yet saved into it (#1535): a draft,
/// which lives on this device and nowhere else.
library;

/// What the draft holds of one chapter.
final class DraftChapter {
  /// A chapter's changes.
  const new({
    required this.original,
    required this.edited,
    this.unplaced = const [],
  });

  /// Reads a chapter from its JSON; null when it is not one.
  static DraftChapter? fromJson(Object? json) {
    if (json is! Map) return null;
    final original = json['original'];
    final edited = json['edited'];
    final unplaced = json['unplaced'];
    if (original is! String || edited is! String) return null;
    return DraftChapter(
      original: original,
      edited: edited,
      unplaced: [
        if (unplaced is List)
          for (final text in unplaced)
            if (text is String) text,
      ],
    );
  }

  /// The chapter's Markdown as the book had it when the draft was made.
  final String original;

  /// The chapter's Markdown with the changes.
  final String edited;

  /// Paragraphs of the user's that were not placed in a book that changed
  /// since, and wait to be put where they belong or dismissed.
  final List<String> unplaced;

  /// Whether the chapter holds nothing: it was edited back to what it was.
  bool get isEmpty => edited == original && unplaced.isEmpty;

  /// The JSON.
  Map<String, Object?> toJson() => {
    'original': original,
    'edited': edited,
    if (unplaced.isNotEmpty) 'unplaced': unplaced,
  };
}

/// The draft of one book.
final class EpubDraft {
  /// A draft of the book at [path] of the library at [root], made on the book
  /// that was [size] bytes and [modifiedMs] (milliseconds since the epoch).
  const new({
    required this.root,
    required this.path,
    required this.size,
    required this.modifiedMs,
    required this.chapters,
    required this.savedAt,
    this.merged = false,
  });

  /// The format's version: a file of another is not read.
  static const int version = 1;

  /// The library's absolute path.
  final String root;

  /// The book's path in the library.
  final String path;

  /// The size of the book the draft was made on.
  final int size;

  /// When that book was last written, in milliseconds since the epoch.
  final int modifiedMs;

  /// The chapters changed, by their path in the book's zip.
  final Map<String, DraftChapter> chapters;

  /// When the draft was written.
  final DateTime savedAt;

  /// Whether the book changed after the draft was made, and the draft was
  /// applied to the new text.
  final bool merged;

  /// Whether nothing is left in it.
  bool get isEmpty => chapters.values.every((chapter) => chapter.isEmpty);

  /// This draft with [chapters], the empty ones dropped.
  EpubDraft withChapters(Map<String, DraftChapter> chapters) => EpubDraft(
    root: root,
    path: path,
    size: size,
    modifiedMs: modifiedMs,
    chapters: {
      for (final entry in chapters.entries)
        if (!entry.value.isEmpty) entry.key: entry.value,
    },
    savedAt: DateTime.now(),
    merged: merged,
  );

  /// This draft for the book at [path] of the library at [root]: it moved.
  EpubDraft movedTo(String root, String path) => EpubDraft(
    root: root,
    path: path,
    size: size,
    modifiedMs: modifiedMs,
    chapters: chapters,
    savedAt: savedAt,
    merged: merged,
  );

  /// This draft for the book as it is now, [size] bytes written at
  /// [modifiedMs], its chapters as [chapters] have them.
  EpubDraft forBook({
    required int size,
    required int modifiedMs,
    required Map<String, DraftChapter> chapters,
  }) => EpubDraft(
    root: root,
    path: path,
    size: size,
    modifiedMs: modifiedMs,
    chapters: chapters,
    savedAt: DateTime.now(),
    merged: true,
  );

  /// The header line of the draft's file: all but the chapters, which can be
  /// big. Read alone to tell which book a file is the draft of.
  Map<String, Object?> headerJson() => {
    'version': version,
    'root': root,
    'path': path,
    'size': size,
    'modified': modifiedMs,
    'savedAt': savedAt.toUtc().toIso8601String(),
    if (merged) 'merged': true,
  };

  /// The chapters' JSON.
  Map<String, Object?> bodyJson() => {
    for (final entry in chapters.entries) entry.key: entry.value.toJson(),
  };

  /// The draft a file's [header] and [body] hold; null when they are not
  /// one of this version.
  static EpubDraft? fromJson(Object? header, Object? body) {
    if (header is! Map || body is! Map) return null;
    final root = header['root'];
    final path = header['path'];
    final size = header['size'];
    final modified = header['modified'];
    final saved = DateTime.tryParse('${header['savedAt']}');
    if (header['version'] != version ||
        root is! String ||
        path is! String ||
        size is! int ||
        modified is! int ||
        saved == null) {
      return null;
    }
    final chapters = <String, DraftChapter>{};
    for (final entry in body.entries) {
      final chapter = DraftChapter.fromJson(entry.value);
      if (entry.key is! String || chapter == null) return null;
      chapters[entry.key as String] = chapter;
    }
    return EpubDraft(
      root: root,
      path: path,
      size: size,
      modifiedMs: modified,
      chapters: chapters,
      savedAt: saved,
      merged: header['merged'] == true,
    );
  }
}
