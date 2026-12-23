import 'package:niman/src/epub/contents/contents_entry.dart';
import 'package:niman/src/epub/contents/contents_find.dart';
import 'package:niman/src/epub/contents/epub_contents_list.dart';
import 'package:niman/src/epub/contents/epub_contents_save.dart';
import 'package:niman/src/epub/rewrite/epub_rewrite_result.dart';

/// What a book's contents were and what they are to be.
typedef EpubContentsChange = ({EpubContentsList was, List<ContentsEntry> now});

/// The book whose contents are edited, as the editor asks things of it.
final class ContentsDesk {
  /// A book.
  const new({
    required this.load,
    required this.apply,
    required this.here,
    required this.headings,
    required this.relocated,
    required this.titleOf,
  });

  /// Reads its contents, or says why they cannot be edited.
  final Future<EpubContentsLoad> Function() load;

  /// Writes them.
  final Future<EpubRewriteResult> Function(EpubContentsChange change) apply;

  /// The place being read, in a book whose navigation document is the one
  /// given; null when the book has it no more.
  final Future<ContentsHere?> Function(String? navigation) here;

  /// The headings of its text.
  final Future<List<ChapterHeadings>> Function() headings;

  /// The entries given, their places found again in the book as it is now.
  final Future<List<ContentsEntry>> Function(List<ContentsEntry> entries)
  relocated;

  /// What a chapter is called.
  final String Function(String file) titleOf;
}
