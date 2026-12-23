import 'package:niman/src/annotations/annotation.dart';
import 'package:niman/src/annotations/annotation_mark.dart';
import 'package:niman/src/annotations/annotation_mark_source.dart';
import 'package:niman/src/annotations/bookmark_notes.dart';

/// The bookmarks of a mark source kept in memory (#1573), among its other
/// [marks], as the companion note keeps them.
mixin KeptBookmarks implements AnnotationMarkSource {
  /// The file's marks, the bookmarks among them.
  List<AnnotationMark> get marks;
  set marks(List<AnnotationMark> marks);

  /// Whether the note refuses what is written to it.
  bool refuses = false;

  int _written = 1000;
  final Map<String, (int, AnnotationMark)> _removed = {};

  void _refuse() {
    if (refuses) throw StateError('the note is not written');
  }

  AnnotationMark _bookmark(Annotation from, int offset) => AnnotationMark(
    note: 'Annotations/note.md',
    offset: offset,
    end: offset + 1,
    place: from.place,
    bookmark: true,
    label: from.label,
    quote: from.quote,
  );

  @override
  Future<void> addBookmark(Annotation bookmark) async {
    _refuse();
    marks = [...marks, _bookmark(bookmark, _written += 10)];
  }

  @override
  Future<void> renameBookmark(AnnotationMark mark, String name) async {
    _refuse();
    marks = [
      for (final m in marks)
        if (m == mark)
          AnnotationMark(
            note: m.note,
            offset: m.offset,
            end: m.end,
            place: m.place,
            bookmark: true,
            label: name,
            quote: m.quote,
          )
        else
          m,
    ];
  }

  @override
  Future<RemovedBookmark> removeBookmark(AnnotationMark mark) async {
    _refuse();
    final at = marks.indexOf(mark);
    final section = '${mark.offset}';
    _removed[section] = (at, mark);
    marks = [...marks]..removeAt(at);
    return (note: mark.note, before: '', after: '', section: section);
  }

  @override
  Future<void> putBackBookmark(RemovedBookmark removed) async {
    _refuse();
    final (at, mark) = _removed.remove(removed.section)!;
    marks = [...marks]..insert(at, mark);
  }
}
