// A real library in a temp folder, with its index, its operations and a
// book in it, for the tests of saving a book's text (#1535).
import 'dart:io';

import 'package:drift/native.dart';
import 'package:niman/src/annotations/epub_place_follow.dart';
import 'package:niman/src/core/settings/library_config_repo.dart';
import 'package:niman/src/db/index_database.dart';
import 'package:niman/src/db/indexer.dart';
import 'package:niman/src/epub/draft/epub_drafts.dart';
import 'package:niman/src/epub/editing/epub_edit_saver.dart';
import 'package:niman/src/frontmatter/fields.dart';
import 'package:niman/src/library/note_ops.dart';
import 'package:niman/src/links/mention_reader.dart';
import 'package:niman/src/links/resolver.dart';
import 'package:niman/src/reading/reading_positions.dart';
import 'package:path/path.dart' as p;

import 'epub_builder.dart';

/// The path of the test book in the library.
const String epubTestRel = 'Books/Dune.epub';

/// The chapters of the test book in its zip.
const String epubTestOne = 'OEBPS/ch1.xhtml';
const String epubTestTwo = 'OEBPS/ch2.xhtml';

/// The paragraphs of the first chapter.
const String epubTestA =
    'The first paragraph says nothing of interest to anyone.';
const String epubTestB =
    'Second, a long sentence about quokkas and other marsupials.';
const String epubTestC =
    'Third has the walrus, the carpenter and some oysters.';

/// A library with a book, for a test to save into.
final class EpubTestLibrary {
  new _(
    this.root,
    this.device,
    this.dbDir,
    this.db,
    this.indexer,
    this.ops,
    this.follow,
    this.positions,
    this.drafts,
    this.seams,
  );

  /// Makes the library and its book, and indexes it.
  static Future<EpubTestLibrary> make({bool trash = true}) async {
    final root = await Directory.systemTemp.createTemp('niman_lib_');
    final device = await Directory.systemTemp.createTemp('niman_lib_dev_');
    final dbDir = await Directory.systemTemp.createTemp('niman_lib_db_');
    final db = IndexDatabase(NativeDatabase(File(p.join(dbDir.path, 't.db'))));
    final indexer = Indexer(db);
    if (!trash) {
      await LibraryConfigRepo(root.path)
          .update((c) => c.copyWith(trashEnabled: false));
    }
    final ops = NoteOps(
      root: root.path,
      db: db,
      indexer: indexer,
      config: LibraryConfigRepo(root.path),
    );
    final positions = ReadingPositions(root.path);
    final resolver = LinkResolver(db);
    final follow = EpubPlaceFollow(
      ops: ops,
      fields: FieldRepo(db),
      links: resolver,
      mentions: MentionReader(db, resolver),
      positions: positions,
    );
    final drafts = EpubDrafts(() async => device.path);
    final library = EpubTestLibrary._(
      root,
      device,
      dbDir,
      db,
      indexer,
      ops,
      follow,
      positions,
      drafts,
      EpubSaveSeams(
        ops: ops,
        follow: follow,
        flushOpen: null,
        syncs: () => false,
      ),
    );
    Directory(p.dirname(library.bookPath)).createSync(recursive: true);
    library.makeBook();
    await indexer.fullScan(root.path);
    return library;
  }

  /// The library's folder.
  final Directory root;

  /// Where this device's drafts are.
  final Directory device;

  /// The index's folder.
  final Directory dbDir;

  /// The index.
  final IndexDatabase db;

  /// Its indexer.
  final Indexer indexer;

  /// The library's operations.
  final NoteOps ops;

  /// What follows places.
  final EpubPlaceFollow follow;

  /// Where books were left.
  final ReadingPositions positions;

  /// The drafts.
  final EpubDrafts drafts;

  /// What a save is given.
  final EpubSaveSeams seams;

  /// The book's absolute path.
  String get bookPath => p.join(root.path, epubTestRel);

  /// Writes the book, its third paragraph [c].
  File makeBook({String c = epubTestC}) => writeTestEpub(
    bookPath,
    chapters: [
      (path: 'ch1.xhtml', body: '<p>$epubTestA</p><p>$epubTestB</p><p>$c</p>'),
      (path: 'ch2.xhtml', body: '<p>Chapter two, the quiet one.</p>'),
    ],
    files: {
      'OEBPS/cover.png': const [1, 2, 3, 4],
    },
  );

  /// Closes it and removes its folders.
  Future<void> dispose() async {
    await ops.writer.indexed;
    await db.close();
    await root.delete(recursive: true);
    await device.delete(recursive: true);
    await dbDir.delete(recursive: true);
  }
}
