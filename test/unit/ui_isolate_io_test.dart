// No synchronous file call on the UI isolate (AGENTS.md, #1143): on Android
// every `statSync` or `listSync` is a round trip through FUSE, and the frame
// waits for it. This lists where the synchronous calls are allowed: files
// whose calls all run on a background isolate, and where each runs.
//
// The list is per file, so a file on it must be isolate-only: a file that
// also holds code the UI isolate runs would let a new `existsSync()` pass
// there. Such a file keeps its blocking helpers in a `<name>_blocking.dart`
// beside it (`files_blocking.dart`, `note_ops_blocking.dart`, ...) and the
// list names that. A synchronous call in any other file is either moved off
// the UI isolate (the asynchronous call, or the `Isolate.run` its caller
// makes) or goes into such a file, with the isolate it runs on: a decision,
// not an accident.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

/// The files whose synchronous file calls run off the UI isolate, and where.
const Map<String, String> _offTheUiIsolate = {
  'annotations/companion_notes.dart': "the listing in freshIn's Isolate.run",
  'calendar/calendar_store.dart': 'the reads its Isolate.run calls',
  'calendar/ics_files.dart': 'the import and the export, in Isolate.run',
  'comic/comic_cache.dart':
      "a comic folder's heartbeat, in the comic worker's isolate",
  'convert/convert_count_blocking.dart':
      "the count's walk, in countNotesOnDisk's Isolate.run",
  'core/bounded_folder_cache_blocking.dart':
      "the cache folder's walks, in Isolate.run",
  'core/download/download_files.dart': 'the scan and deletes it Isolate.runs',
  'core/download/file_download.dart': "the download's spawned isolate",
  'core/disk_stamp.dart':
      'DiskStamp.of and matches, the synchronous form for isolates '
      '(ofAsync for the UI): the one file here that mixes, a value class '
      'with nothing else in it',
  'core/files_blocking.dart':
      'the hash and the name check, in isolates (files.dart is not allowed)',
  'core/library_state_file.dart': 'the load its Isolate.run calls',
  'core/sealed/library_seal.dart': 'the work on every file, in Isolate.run',
  'core/sealed/open_pdf.dart':
      'pdfium asking for a part of an encrypted PDF, where the PDF is open',
  'core/sealed/outside_file.dart':
      "the synchronous half of dart:io's File, for whoever calls it",
  'core/sealed/sealed_directory.dart':
      "the synchronous half of dart:io's Directory, for whoever calls it",
  'core/sealed/sealed_file.dart':
      "the synchronous half of dart:io's File, for whoever calls it",
  'core/sealed/sealed_files.dart':
      "dart:io's own synchronous look, for whoever calls it",
  'core/sealed/sealed_piece_file.dart':
      'a file of an encrypted library open in pieces: 64 KB a call, where '
      'its owner runs',
  'core/temp_sweep_blocking.dart': "the sweep's walk, in Isolate.run",
  'db/index_note_content.dart': 'the note reads of the reader isolate',
  'db/index_scan.dart': 'the walk, the listing and the probes, in isolates',
  'dictionary/dictionary_disk.dart':
      'the scan, the install and the removal, in Isolate.run',
  'dictionary/tar_unpacker.dart':
      "unpackSync, in DictionaryDisk.install's Isolate.run",
  'epub/contents/contents_find.dart':
      'what ends in Now, each in its Isolate.run',
  'epub/contents/epub_contents_plan.dart':
      "planEpubContents and its verifier, in the save's Isolate.run",
  'epub/contents/epub_contents_save.dart':
      'readEpubContentsNow, in Isolate.run',
  'epub/cover/epub_cover_plan.dart': "planEpubCover, in the save's Isolate.run",
  'epub/details/epub_details_plan.dart':
      "planEpubDetails, in the save's Isolate.run",
  'epub/details/epub_details_read.dart':
      'readEpubDetailsNow, which callers run in Isolate.run',
  'epub/draft/epub_drafts_blocking.dart':
      "the drafts' files, in EpubDrafts' Isolate.run",
  'epub/edit/epub_edit_check.dart':
      "the verdict, which callers run in Isolate.run, and the save's isolate",
  'epub/edit/epub_edit_prepare.dart': "the save's Isolate.run",
  'epub/edit/epub_edit_verify.dart': "the save's Isolate.run",
  'epub/edit/epub_font_key_guard.dart': "the save's Isolate.run",
  'epub/edit/partial_file_blocking.dart': "the save's Isolate.run",
  'epub/edit/zip_layout.dart': "the save's and the verdict's Isolate.run",
  'epub/edit/zip_patch.dart': "the save's Isolate.run",
  'epub/editing/chapter_load.dart': 'loadChapterToEditNow, in Isolate.run',
  'epub/editing/draft_reconcile.dart': 'reconcileDraftNow, in Isolate.run',
  'epub/editing/epub_edit_review.dart': 'reviewEditsNow, in Isolate.run',
  'epub/replace/replace_locks.dart': 'readReplaceLocks, in its Isolate.run',
  'epub/rewrite/epub_rewrite.dart': "_prepare, in _prepared's Isolate.run",
  'epub/epub_book.dart': "parseEpubParallel's Isolate.run",
  'epub/epub_document.dart': 'readEpub, in its Isolate.run',
  'epub/epub_document_cache.dart':
      "the kept book's read and write, called by readEpub in its Isolate.run",
  'epub/epub_picture_cache.dart':
      "the pictures' writes and the pruning, in"
      " openEpub's Isolate.run",
  'epub/epub_convert_job.dart': "the conversion's spawned isolate",
  'export/export_sources.dart': 'the image reads, in Isolate.run',
  'export/export_tree.dart': "the export's spawned isolate",
  'export/export_tree_book.dart': "the metadata check's Isolate.run",
  'export/export_tree_pages.dart': "the export's spawned isolate",
  'export/export_tree_printer.dart': "the export's spawned isolate",
  'export/held_print_page.dart': "writePage, in export_pdf's Isolate.run",
  'flashcards/deck_catalog.dart': 'the deck reads, in Isolate.run',
  'flashcards/review_store.dart': 'the reads its Isolate.run calls',
  'frontmatter/edit_in_file.dart': 'editFrontmatterKeyInFile, in Isolate.run',
  'history/external_write_check.dart': 'the snapshot, in the writer isolates',
  'history/history_store.dart': "every call, from NoteHistory's isolates",
  'history/history_legacy.dart': 'the old history moved in, by the store',
  'history/history_log.dart': 'the log, read and written by the store',
  'history/history_objects.dart': 'the objects, read and written by the store',
  'history/history_upkeep.dart': "the upkeep, in NoteHistory's isolates",
  'history/history_access.dart': 'the log, read and written by the store',
  'history/history_generation.dart': "the move's token, in the store's moves",
  'history/history_lock_file.dart': "the note's lock, taken by the store",
  'history/history_moves.dart':
      "moves and deletes, from NoteHistory's isolates",
  'history/history_pins.dart': "pins, from NoteHistory's isolates",
  'home/note_preview.dart': 'the preview read, in Isolate.run',
  'import/book/book_move_in.dart':
      "the moving in, from a book conversion's spawned isolate",
  'import/folder/folder_job.dart': "the import's spawned isolate",
  'import/folder/folder_scan.dart': 'the walk, in IsolateGauge.run',
  'import/html/book/html_book_job.dart': "the conversion's spawned isolate",
  'import/html/html_convert_job.dart': "the conversion's spawned isolate",
  'import/html/html_picture_sink.dart': "the staged and in-memory sinks, in the conversion jobs' spawned isolates",
  'import/html/html_picture_store.dart':
      "the pictures' keeping, in the conversion's isolate",
  'library/attachment_store.dart': 'the copy its Isolate.run calls',
  'library/audio_import.dart': 'the copy and the rename, in Isolate.run',
  'library/markdown_import.dart': "the folder's name, in the import's isolate",
  'library/note_ops_blocking.dart':
      'the listing, the outline and the preview reads, in isolates',
  'library/note_tidy.dart': 'the tidy read, in Isolate.run',
  'library/note_write_stream.dart': "the stream writer's spawned isolate",
  'library/note_writer_blocking.dart':
      'replaceFileFrom and writeNoteFile, in the writer isolates',
  'library/trash_erase_blocking.dart': 'the deletes, in its Isolate.run',
  'library/trash_manifest.dart':
      "the manifest and the trash's listing, in Isolate.run",
  'library/wav_duration.dart': 'the probe, in Isolate.run',
  'library/wav_peaks.dart':
      "the waveform's probe, in readWavPeaks' Isolate.run",
  'library/wav_trim.dart': "the cut, in trimWavFile's Isolate.run",
  'links/link_spot_slices.dart': 'the slice read, in Isolate.run',
  'markdown/note_load.dart': 'loadNoteSync, in Isolate.run',
  'opds/download/book_origin_index_blocking.dart':
      "books.json and its files' stats, in Isolate.run",
  'projects/book_text.dart': "the assembly, in ProjectBook.text's Isolate.run",
  'reading/outside_book_key.dart': 'the package read, in Isolate.run',
  'search/replace.dart': 'the preview and replace chunks, in Isolate.run',
  'shelf/book/book_copies.dart': 'the copies, in Isolate.run',
  'spellcheck/hunspell_spell_checker.dart':
      'the dictionary search and load, in Isolate.run',
  'sync/local/local_folder_server.dart':
      "every request, on the server's own spawned isolate",
  'sync/server/live_base.dart': "readLiveFile's read, in Isolate.run",
  'sync/server/server_library_copy.dart': "the copy's zip, in Isolate.run",
  'sync/state_file_merge.dart': 'the two sides, in Isolate.run',
  'sync/sync_probe.dart': "the watcher batch's probe, in Isolate.run",
  'sync/sync_scanner_blocking.dart': 'scanLocalFiles, in Isolate.run',
  'sync/sync_sides.dart':
      'hashLocalFiles and the agreed state text, in Isolate.run',
  'sync/sync_steps.dart': 'the look at a state file, in Isolate.run',
  'todo/todo_store_blocking.dart': 'the reads and probes, in Isolate.run',
  'ui/drop_target.dart': 'foldersAmong, in Isolate.run',
  'ui/file_tree_context.dart': 'the exists check, in Isolate.run',
  'ui/kinds/flashcards/review_run.dart': 'the deck reads, in Isolate.run',
  'ui/picture_edit.dart': "the picture's read, in editPicture's Isolate.run",
  'ui/known_library_list.dart': 'the folder checks, in Isolate.run',
  'ui/library_picker_blocking.dart':
      "libraryFolderNames, in _chooseInDocuments' Isolate.run",
  'ui/theme/theme_files.dart': 'the theme read, in Isolate.run',
  'widget/widget_note_ops.dart': 'the note read, in Isolate.run',
};

/// The blocking calls of `dart:io`'s files, directories, links and
/// processes — every method that has an asynchronous twin, listed by name:
/// a pattern for any `...Sync(` would catch `changedBySync` and the like.
final RegExp _syncCall = RegExp(
  r'(\.(existsSync|statSync|listSync|readAsStringSync|readAsBytesSync|'
  'readAsLinesSync|writeAsStringSync|writeAsBytesSync|createSync|'
  'createTempSync|deleteSync|renameSync|copySync|lengthSync|'
  'lastModifiedSync|lastAccessedSync|setLastModifiedSync|setLastAccessedSync|'
  'openSync|resolveSymbolicLinksSync|typeSync|isDirectorySync|isFileSync|'
  'isLinkSync|identicalSync|readSync|readIntoSync|readByteSync|writeFromSync|'
  'writeByteSync|setPositionSync|positionSync|truncateSync|flushSync|'
  r'closeSync|lockSync|unlockSync|targetSync|updateSync)\('
  r'|Process\.runSync\()',
);

/// The files that call the Windows creation-time helpers
/// (`core/creation_time.dart`), which reach the file system through `kernel32`
/// over FFI — a blocking call the pattern above cannot see — and why each is
/// allowed to.
///
/// **A decided exception, not an accident**: the three calls
/// (`GetFileAttributesEx`, `CreateFile`, `SetFileTime`) run on Windows only,
/// on the file a save just wrote, a few microseconds in all; the FUSE round
/// trip the rule exists for (#1143) is Android's. Moving them to an isolate
/// would cost the spawn of one (milliseconds) per save to save microseconds,
/// and the callers that save from the UI isolate (the todo files, the
/// attachment swap, the editor-only documents) do it rarely. The saves that
/// are frequent, the notes', already run them on the writer's isolate.
const Map<String, String> _creationTimeCallers = {
  'core/files.dart':
      'publishTempFile: the UI isolate (todo files, editor-only '
      "documents) and the writers' isolates",
  'frontmatter/edit_in_file.dart': 'editFrontmatterKeyInFile, in Isolate.run',
  'library/note_writer.dart':
      'swapFileIn and copyFileOver: the UI isolate '
      '(attachments, sync downloads)',
  'library/note_writer_blocking.dart':
      'replaceFileFrom, in the writer isolates',
};

final RegExp _creationTimeCall = RegExp(
  r'\b(keepCreationTime|readCreationTime|writeCreationTime)\(',
);

void main() {
  final sources = p.join('lib', 'src');
  final calls = <String, List<String>>{};
  final creationTimeCalls = <String, List<String>>{};
  for (final entity in Directory(sources).listSync(recursive: true)) {
    if (entity is! File || !entity.path.endsWith('.dart')) continue;
    if (entity.path.endsWith('.g.dart')) continue;
    final rel = p.posix.joinAll(
      p.split(p.relative(entity.path, from: sources)),
    );
    for (final (i, line) in entity.readAsLinesSync().indexed) {
      if (line.trimLeft().startsWith('//')) continue;
      if (_syncCall.hasMatch(line)) {
        (calls[rel] ??= []).add('lib/src/$rel:${i + 1}: ${line.trim()}');
      }
      if (rel != 'core/creation_time.dart' &&
          _creationTimeCall.hasMatch(line)) {
        (creationTimeCalls[rel] ??= []).add(
          'lib/src/$rel:${i + 1}: ${line.trim()}',
        );
      }
    }
  }

  test('no synchronous file call outside the files that run them on a '
      'background isolate', () {
    final offenders = [
      for (final MapEntry(key: file, value: lines) in calls.entries)
        if (!_offTheUiIsolate.containsKey(file)) ...lines,
    ];
    expect(
      offenders,
      isEmpty,
      reason:
          'a synchronous file call blocks the UI isolate on a FUSE round '
          "trip (#1143): use the asynchronous call or the caller's "
          'Isolate.run — or, when it runs on a background isolate, list its '
          'file in this test with where it runs',
    );
  });

  test('every file on the list still makes a synchronous call', () {
    final stale = [
      for (final file in _offTheUiIsolate.keys)
        if (!calls.containsKey(file)) file,
    ];
    expect(stale, isEmpty, reason: 'take the files that no longer do off');
  });

  test('the Windows FFI file calls are made only where it was decided', () {
    final offenders = [
      for (final MapEntry(key: file, value: lines) in creationTimeCalls.entries)
        if (!_creationTimeCallers.containsKey(file)) ...lines,
    ];
    expect(
      offenders,
      isEmpty,
      reason:
          'keepCreationTime is a blocking kernel32 call made over FFI: '
          'a new caller either runs on a background isolate or is decided '
          'here, with the reason (see _creationTimeCallers)',
    );
    final stale = [
      for (final file in _creationTimeCallers.keys)
        if (!creationTimeCalls.containsKey(file)) file,
    ];
    expect(stale, isEmpty, reason: 'take the files that no longer call off');
  });
}
