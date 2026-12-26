/// The Manuscript of a project (#1592): a `##` heading is a chapter, a list
/// item that is one link is a scene, a `#` heading is the part the chapters
/// under it belong to.
///
/// It is the format of a kanban board, read by the board's own reader, so the
/// moves of its cards are the board's. What it adds is what a card is: a scene
/// or a line of the writer's own, and the lines that are neither.
library;

import 'dart:isolate';

import 'package:meta/meta.dart';
import 'package:niman/src/kanban/board_parser.dart';
import 'package:niman/src/kanban/kanban_board.dart';
import 'package:niman/src/links/link_query.dart';
import 'package:niman/src/links/parser.dart';
import 'package:niman/src/links/property_links.dart' show wholeLinkOf;
import 'package:niman/src/links/resolver.dart';

/// One item under a chapter.
@immutable
final class ManuscriptLine {
  /// Creates the item of [text], which links with [link].
  const new({
    required this.chapter,
    required this.index,
    required this.text,
    required this.link,
    required this.number,
  });

  /// The chapter it is in.
  final int chapter;

  /// Its place in the chapter, every item counted.
  final int index;

  /// The item's text.
  final String text;

  /// The link it is, when it is a scene; null for a line of another kind.
  final ParsedLink? link;

  /// The scene's place in the book, from 1; 0 for a line that is no scene.
  final int number;
}

/// One chapter.
@immutable
final class ManuscriptChapter {
  /// Creates a chapter.
  const new({
    required this.index,
    required this.name,
    required this.part,
    required this.lines,
    required this.asides,
  });

  /// Its place in the book.
  final int index;

  /// Its title.
  final String name;

  /// The part it is in, a place in [Manuscript.parts]; -1 before the first.
  final int part;

  /// Its items, scenes and others.
  final List<ManuscriptLine> lines;

  /// The lines under it that are no items, as written: they stay where they
  /// are and are shown.
  final List<String> asides;

  /// Its scenes.
  Iterable<ManuscriptLine> get scenes =>
      lines.where((line) => line.link != null);
}

/// A part of the book: a title over chapters.
@immutable
final class ManuscriptPart {
  /// Creates a part.
  const new({required this.name, required this.asides});

  /// Its title.
  final String name;

  /// What is written under the title, before its first chapter.
  final List<String> asides;
}

/// A manuscript read from its note.
@immutable
final class Manuscript {
  const new _({
    required this.board,
    required this.parts,
    required this.chapters,
    required this.asides,
  });

  /// The manuscript [text] holds.
  factory of(String text) {
    final board = parseKanban(text);
    final titles = {for (final title in board.titles) title.line: title.text};
    final headings = {
      for (final (index, column) in board.columns.indexed)
        column.headingLine: index,
    };
    final cards = <int>{
      for (final column in board.columns)
        for (final card in column.cards)
          for (var line = card.line; line < card.end; line++) line,
    };
    // Every line that is no heading and no item is said by what it is under.
    final before = <String>[];
    final parts = <ManuscriptPart>[];
    final under = [for (final _ in board.columns) <String>[]];
    final partOf = [for (final _ in board.columns) -1];
    var here = before;
    for (var line = board.frontmatterEnd; line < board.contentEnd; line++) {
      if (titles[line] case final name?) {
        parts.add(ManuscriptPart(name: name, asides: here = []));
      } else if (headings[line] case final chapter?) {
        here = under[chapter];
        partOf[chapter] = parts.length - 1;
      } else if (!cards.contains(line)) {
        final text = board.lines[line].trim();
        if (text.isNotEmpty) here.add(text);
      }
    }
    var number = 0;
    return Manuscript._(
      board: board,
      parts: parts,
      asides: before,
      chapters: [
        for (final (index, column) in board.columns.indexed)
          ManuscriptChapter(
            index: index,
            name: column.name,
            part: partOf[index],
            asides: under[index],
            lines: [
              for (final (at, card) in column.cards.indexed)
                if (wholeLinkOf(card.title) case final link)
                  ManuscriptLine(
                    chapter: index,
                    index: at,
                    text: card.title,
                    link: link,
                    number: link == null ? 0 : ++number,
                  ),
            ],
          ),
      ],
    );
  }

  /// The board it was read as, whose lines the edits move.
  final KanbanBoard board;

  /// Its parts, in order.
  final List<ManuscriptPart> parts;

  /// Its chapters, in order.
  final List<ManuscriptChapter> chapters;

  /// What is written before the first chapter and is no title of a part.
  final List<String> asides;

  /// Its scenes, in the order of the book.
  Iterable<ManuscriptLine> get scenes =>
      chapters.expand((chapter) => chapter.scenes);
}

/// The Manuscript [text] is, read off the UI isolate when it is a long one:
/// two thousand scenes are two frames of parsing.
Future<Manuscript> readManuscript(String text) async =>
    text.length < _inlineManuscript
    ? Manuscript.of(text)
    : await Isolate.run(() => Manuscript.of(text));

/// The characters under which a Manuscript is read where it is asked for: less
/// work than an isolate is.
const int _inlineManuscript = 16384;

/// The path of the note each scene of [manuscript] links to, a null for the
/// ones that name nothing; [path] is the manuscript's own.
Future<Map<ManuscriptLine, ResolvedNote?>> scenesOf(
  Manuscript manuscript,
  String path,
  QueryResolver links,
) async {
  final queries = {
    for (final scene in manuscript.scenes)
      scene: linkQueryOf(scene.link!, path),
  };
  final found = await links.resolveQueries([
    for (final query in queries.values) ?query,
  ]);
  return {
    for (final MapEntry(key: scene, value: query) in queries.entries)
      scene: switch (found[query]) {
        final ResolvedNote note => note,
        _ => null,
      },
  };
}

/// Where a scene is in the book: its chapter's title and its number, from 1.
typedef ScenePlace = ({String chapter, int number});

/// Where each scene of [manuscript] is, by the path of its note; a scene that
/// is in it twice is where it comes first.
Future<Map<String, ScenePlace>> scenePlaces(
  Manuscript manuscript,
  String path,
  QueryResolver links,
) async {
  final found = await scenesOf(manuscript, path, links);
  final out = <String, ScenePlace>{};
  for (final MapEntry(key: scene, value: note) in found.entries) {
    if (note == null) continue;
    out[note.note.path] ??= (
      chapter: manuscript.chapters[scene.chapter].name,
      number: scene.number,
    );
  }
  return out;
}
