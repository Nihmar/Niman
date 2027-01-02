import 'dart:convert';
import 'dart:io';
import 'dart:isolate';

import 'package:niman/src/activity/activity_store.dart';
import 'package:niman/src/flashcards/review_store.dart';
import 'package:niman/src/home/home_file.dart';
import 'package:niman/src/library/note_ops.dart';
import 'package:niman/src/opds/download/book_origins.dart';
import 'package:niman/src/reading/reading_positions.dart';
import 'package:niman/src/shelf/duplicates/dismissed_books.dart';
import 'package:niman/src/sync/state_merge.dart';

const String _personalDictionaryPath = '.niman/dictionary.txt';

/// The two sides of a state file, and the `text` they merge into: null when a
/// side is not a JSON object. `clash` when only the clock could tell which
/// one a key is taken from.
typedef StateFileMerge = ({
  String localText,
  String remoteText,
  String? text,
  bool clash,
});

/// Merges the library state file [path], whose two sides are the files
/// [local] and [remote], over [base], the text they last agreed on.
///
/// In an isolate, the reads with it: the reviews of ten thousand cards are
/// two megabytes of JSON on each of the three sides, and a fifth of a second
/// of work.
Future<StateFileMerge> mergeStateFiles(
  String path, {
  required String? base,
  required String local,
  required String remote,
}) => Isolate.run(() => _merged(path, base, local, remote));

StateFileMerge _merged(
  String path,
  String? base,
  String localFile,
  String remoteFile,
) {
  String read(String file) =>
      utf8.decode(File(file).readAsBytesSync(), allowMalformed: true);
  final local = read(localFile);
  final remote = read(remoteFile);
  var clash = false;
  final String? text;
  if (path == NoteOps.settingsFilePath || path == HomeFile.filePath) {
    // The clock's vote each way: when the two merges differ, the clock
    // was what picked the disputed key's side — no outcome may rest on
    // it, so the key is left for the user instead.
    String? newer({required bool localNewer}) => mergeSettingsJson(
      base: base,
      local: local,
      remote: remote,
      localNewer: localNewer,
    );
    text = newer(localNewer: true);
    final asRemote = newer(localNewer: false);
    clash = text != null && asRemote != null && text != asRemote;
  } else if (path == _personalDictionaryPath) {
    text = mergeWordList(base: base, local: local, remote: remote);
  } else if (path == ReadingPositions.filePath) {
    text = mergeReadingJson(base: base, local: local, remote: remote);
  } else if (path == BookOrigins.filePath || path == DismissedBooks.filePath) {
    text = mergeBooksJson(base: base, local: local, remote: remote);
  } else if (path == ReviewStore.filePath) {
    text = mergeReviewJson(base: base, local: local, remote: remote);
  } else if (path == ActivityStore.filePath) {
    text = mergeActivityJson(base: base, local: local, remote: remote);
  } else {
    text = mergeCountersJson(local: local, remote: remote);
  }
  return (localText: local, remoteText: remote, text: text, clash: clash);
}
