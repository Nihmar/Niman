/// The text a replace in the whole book searches (#1537), kept up with the
/// edits: a chapter is read again only when what is written in it changed.
library;

import 'package:niman/src/epub/editing/epub_edit_session.dart';
import 'package:niman/src/epub/epub_document.dart';
import 'package:niman/src/epub/replace/replace_chapter.dart';

/// The chapters of one book as they are edited now.
final class ReplaceIndex {
  EpubDocument? _document;
  Map<String, Object> _versions = const {};
  List<ReplaceChapter> _chapters = const [];

  /// The chapters as last read, in reading order. One read again is another
  /// object; the others stay the same ones.
  List<ReplaceChapter> get chapters => _chapters;

  /// Whether [chapters] are those of [document] as [session] has it now.
  bool isCurrent(EpubDocument document, EpubEditSession? session) =>
      identical(document, _document) && _changed(_versionsOf(session)).isEmpty;

  /// Reads what changed since the last time, off the UI isolate.
  Future<void> read(EpubDocument document, EpubEditSession? session) async {
    final versions = _versionsOf(session);
    final all = !identical(document, _document);
    final changed = all ? null : _changed(versions);
    if (changed != null && changed.isEmpty) return;
    final read = await readReplaceChaptersInBackground(
      book: document.markdown,
      chapters: document.chapters,
      only: changed,
      edited: {
        for (final file in versions.keys)
          if (changed == null || changed.contains(file))
            file:
                session!.chapter(file)?.text ??
                session.draft!.chapters[file]!.edited,
      },
    );
    final again = {for (final chapter in read) chapter.file: chapter};
    _chapters = all
        ? read
        : [for (final chapter in _chapters) again[chapter.file] ?? chapter];
    _document = document;
    _versions = versions;
  }

  /// The chapters whose text is not the one [chapters] was read from.
  Set<String> _changed(Map<String, Object> versions) => {
    for (final entry in versions.entries)
      if (_versions[entry.key] != entry.value) entry.key,
    for (final file in _versions.keys)
      if (!versions.containsKey(file)) file,
  };

  /// What tells one state of a chapter's edits from another; nothing for a
  /// chapter that is as the book has it.
  static Map<String, Object> _versionsOf(EpubEditSession? session) => {
    ...?session?.draft?.chapters,
    if (session != null)
      for (final MapEntry(:key, value: editing) in session.opened.entries)
        key: (editing, editing.buffer.revision),
  };
}
