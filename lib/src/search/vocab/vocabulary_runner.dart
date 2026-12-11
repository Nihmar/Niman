/// Where the vocabulary questions are answered (#1503, #1504).
///
/// The vocabulary is `fts5vocab` over `notes_fts`: a walk of it reads the
/// document list of every term it passes, so a piece with few or no terms
/// costs a pass over the whole index — milliseconds on a small library,
/// seconds on a large one. The index's own connection answers one statement
/// at a time and cannot be told to stop, so that walk would hold every
/// search and save behind it: `IsolateVocabulary` asks on an isolate of its
/// own, `InlineVocabulary` on the calling one.
library;

import 'package:niman/src/search/vocab/vocabulary_job.dart';
import 'package:niman/src/search/vocab/vocabulary_request.dart';

/// Where the vocabulary questions are answered.
abstract interface class VocabularyRunner {
  /// Starts answering [request].
  VocabularyJob<T> start<T>(VocabularyRequest<T> request);
}
