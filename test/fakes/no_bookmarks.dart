import 'package:niman/src/annotations/annotation.dart';
import 'package:niman/src/annotations/annotation_mark.dart';
import 'package:niman/src/annotations/annotation_mark_source.dart';
import 'package:niman/src/annotations/bookmark_notes.dart';

/// The bookmarks of a mark source whose test keeps none (#1573).
mixin NoBookmarks implements AnnotationMarkSource {
  @override
  Future<void> addBookmark(Annotation bookmark) => throw UnimplementedError();

  @override
  Future<void> renameBookmark(AnnotationMark mark, String name) =>
      throw UnimplementedError();

  @override
  Future<RemovedBookmark> removeBookmark(AnnotationMark mark) =>
      throw UnimplementedError();

  @override
  Future<void> putBackBookmark(RemovedBookmark removed) =>
      throw UnimplementedError();
}
