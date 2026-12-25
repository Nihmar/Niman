/// What a `view` block found (#1599), as it is drawn on the screen and printed.
library;

import 'package:meta/meta.dart';
import 'package:niman/src/projects/project_overview.dart';
import 'package:niman/src/views/view_block.dart';
import 'package:niman/src/views/view_grouping.dart';

/// One value of a row, as it reads.
@immutable
final class ViewCell {
  /// The value reading [text]; [picture] when it names one, as written.
  const new(this.text, {this.picture});

  /// What it says.
  final String text;

  /// The picture it names, as the note writes it.
  final String? picture;
}

/// One note a block found.
@immutable
final class ViewRow {
  /// The note at [path].
  const new({
    required this.path,
    required this.title,
    required this.cells,
    required this.modified,
    this.groups = const [],
  });

  /// Its library-relative path.
  final String path;

  /// What it is called.
  final String title;

  /// The block's fields, in the block's order.
  final List<ViewCell> cells;

  /// When the index last saw it change.
  final DateTime modified;

  /// What it holds of the field the block groups by, as written.
  final List<String> groups;

  /// It with [value] in the place of its [groups].
  ViewRow inGroup(String value) => ViewRow(
    path: path,
    title: title,
    cells: cells,
    modified: modified,
    groups: [value],
  );
}

/// The notes with one value of the field a block groups by.
@immutable
final class ViewGroup {
  /// The [rows] of [value], which reads [name].
  const new({
    required this.name,
    required this.value,
    required this.count,
    this.rows = const [],
  });

  /// The value as it reads; empty for the notes that have none.
  final String name;

  /// The value as a note writes it.
  final String value;

  /// How many notes have it.
  final int count;

  /// Its rows, in the block's order; none for a block that counts.
  final List<ViewRow> rows;
}

/// The answer to a block.
@immutable
final class ViewAnswer {
  /// The answer to [block], which looks for [about].
  new({
    required this.block,
    required this.about,
    this.labels = const [],
    this.rows = const [],
    this.choices = const [],
    this.counts = const [],
    this.more = false,
    this.overview,
  });

  /// The block.
  final ViewBlock block;

  /// What it looks for, in words, a piece at a time.
  final List<String> about;

  /// What the block's fields are called, in its order.
  final List<String> labels;

  /// The notes it shows, in its order.
  final List<ViewRow> rows;

  /// What the field it groups by is picked from, in that order.
  final List<String> choices;

  /// How many notes have each value, for a block that counts.
  final List<({String? value, int count})> counts;

  /// Whether there are more notes than [rows].
  final bool more;

  /// The project, for a block that shows it; null when the note is in none.
  final ProjectOverview? overview;

  /// Whether it shows a project and there is none.
  bool get noProject => block.show.ofProject && overview == null;

  /// The notes by the value of the field it groups by; one group, with no
  /// name, for a block that does not.
  late final List<ViewGroup> groups = switch (block) {
    ViewBlock(show: ViewShow.counts) => groupCounts(counts, choices: choices),
    ViewBlock(group: null) => [
      if (rows.isNotEmpty)
        ViewGroup(name: '', value: '', rows: rows, count: rows.length),
    ],
    ViewBlock(:final show) => groupRows(
      rows,
      choices: choices,
      board: show == ViewShow.columns,
    ),
  };

  /// Whether it found nothing.
  bool get isEmpty => switch (block.show) {
    _ when noProject => true,
    ViewShow.progress => false,
    ViewShow.projects => overview!.parts.isEmpty,
    ViewShow.chapters => overview!.chapters.isEmpty,
    ViewShow.checks => overview!.checks.isEmpty,
    _ => rows.isEmpty && counts.isEmpty,
  };

  /// What it is headed: what it looks for, and how many it shows.
  String get head => [
    ...about,
    if (!noProject)
      ?switch (block.show) {
        ViewShow.counts || ViewShow.progress => null,
        ViewShow.projects => '${overview!.parts.length}',
        ViewShow.chapters => '${overview!.chapters.length}',
        ViewShow.checks =>
          '${overview!.checks.fold(0, (sum, it) => sum + it.notes.length)}',
        _ => '${rows.length}${more ? '+' : ''}',
      },
  ].join(' · ');

  /// The same answer with its rows as [place] puts them.
  ViewAnswer placed(ViewRow Function(ViewRow row) place) => ViewAnswer(
    block: block,
    about: about,
    labels: labels,
    rows: [for (final row in rows) place(row)],
    choices: choices,
    counts: counts,
    more: more,
    overview: overview,
  );
}
