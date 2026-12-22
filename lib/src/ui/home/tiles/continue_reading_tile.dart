/// The Home's *Continue reading* tile (#1473): the books, comics and PDFs
/// read last, the latest first, each with how far the reader got.
library;

import 'dart:io';

import 'package:flutter/material.dart';
import 'package:niman/src/reading/reading_finished.dart';
import 'package:niman/src/reading/reading_positions.dart';
import 'package:niman/src/reading/reading_progress.dart';
import 'package:niman/src/ui/home/home_host.dart';
import 'package:niman/src/ui/home/home_tile_loader.dart';
import 'package:niman/src/ui/home/tiles/home_note_list.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:path/path.dart' as p;

/// The files read last, and how far they were read.
final class ContinueReadingTile extends StatelessWidget {
  /// The tile over [host]'s library, reloaded on [revision] and whenever a
  /// reader writes a position down.
  const new({required this.host, required this.revision, super.key});

  /// The shell's side of the Home.
  final HomeHost host;

  /// The Home's revision.
  final int revision;

  /// How many files it lists: the tallest tile's rows.
  static const int limit = 12;

  /// The files of [entries] (the library at [root]'s, latest first) to
  /// continue, within the [limit]: the ones read through, or deleted since,
  /// are left out.
  static Future<List<ReadingEntry>> toContinue(
    String root,
    List<ReadingEntry> entries,
  ) async {
    final out = <ReadingEntry>[];
    for (final entry in entries) {
      if (out.length == limit) break;
      if ((entry.progress ?? 0) >= readingFinished) continue;
      if (await File(p.join(root, entry.path)).exists()) out.add(entry);
    }
    return out;
  }

  Future<List<ReadingEntry>> _load() async {
    final root = host.controller.root;
    if (root == null) return const [];
    return await toContinue(root, await ReadingPositions(root).entries());
  }

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<int>(
    valueListenable: ReadingProgress.written,
    builder: (context, written, _) => HomeTileLoader<List<ReadingEntry>>(
      revision: revision + written,
      load: _load,
      builder: (context, entries) => HomeNoteList(
        rows: [
          for (final entry in entries)
            (
              path: entry.path,
              title: p.basenameWithoutExtension(entry.path),
              end: switch (entry.progress) {
                final progress? => '${(progress * 100).floor()}%',
                null => null,
              },
            ),
        ],
        onOpen: host.openNote,
        empty: AppStrings.homeReadingEmpty,
        // How far is half of what the tile says, and a short half.
        endFrom: 110,
      ),
    ),
  );
}
