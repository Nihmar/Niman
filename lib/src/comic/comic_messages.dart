/// What a comic's session and its worker isolate say to each other (#1420).
///
/// One family of small immutable messages, each sent as it is: they hold
/// numbers, text, and a page's bytes as a [TransferableTypedData], which
/// moves between the isolates without a copy.
library;

import 'dart:isolate';

import 'package:meta/meta.dart';
import 'package:niman/src/comic/comic_manifest.dart';
import 'package:niman/src/comic/comic_refused.dart';
import 'package:niman/src/comic/picture_size.dart';

/// What the session asks of the worker.
@immutable
sealed class ComicRequest {
  const new();
}

/// Page [index]'s bytes, to be answered as [id].
final class ComicPageRequest extends ComicRequest {
  /// Asks for page [index], answered with [id].
  const new(this.id, this.index);

  /// What the answer is matched to the request by.
  final int id;

  /// The page, from 0.
  final int index;
}

/// The pages the reader is on, which the worker serves first.
final class ComicFocusRequest extends ComicRequest {
  /// The reader is on pages [first] to [last], from 0.
  const new(this.first, this.last);

  /// The first page in view.
  final int first;

  /// The last page in view.
  final int last;
}

/// Close the archive and end.
final class ComicCloseRequest extends ComicRequest {
  /// Asks the worker to end.
  const new();
}

/// What the worker tells the session, after the port it takes requests on.
@immutable
sealed class ComicEvent {
  const new();
}

/// The comic is open.
final class ComicOpened extends ComicEvent {
  /// The comic is open, its pages [manifest].
  const new(this.manifest, {required this.settled, required this.holdsArchive});

  /// What is known of it.
  final ComicManifest manifest;

  /// Whether nothing is left to measure or to cache: the manifest was in the
  /// cache, whole.
  final bool settled;

  /// Whether the archive is open.
  final bool holdsArchive;
}

/// The comic could not be opened.
final class ComicOpenFailed extends ComicEvent {
  /// The comic was refused for [refusal], or, when that is null, its file
  /// could not be read; [detail] says what.
  const new(this.refusal, this.detail);

  /// Why it is not a comic; null for a file that could not be read.
  final ComicRefusal? refusal;

  /// What exactly.
  final String detail;
}

/// A page's bytes.
final class ComicPageSent extends ComicEvent {
  /// The answer to request [id].
  const new(this.id, this.bytes);

  /// The request answered.
  final int id;

  /// The bytes, moved.
  final TransferableTypedData bytes;
}

/// A page that could not be read.
final class ComicPageFailed extends ComicEvent {
  /// The answer to request [id]: [detail] is what went wrong.
  const new(this.id, this.detail);

  /// The request answered.
  final int id;

  /// What went wrong.
  final String detail;
}

/// Pages measured since the last of these.
final class ComicSizesFound extends ComicEvent {
  /// Pages measured: [sizes], by their index.
  const new(this.sizes);

  /// The sizes found.
  final Map<int, PictureSize> sizes;
}

/// The archive was opened or closed.
final class ComicArchiveHeld extends ComicEvent {
  /// Whether the archive is [held] open now.
  const new({required this.held});

  /// Whether it is.
  final bool held;
}

/// Every page is measured, and every page of a costly archive is cached.
final class ComicPassDone extends ComicEvent {
  /// The pass is done.
  const new();
}

/// The worker closed the archive and ends.
final class ComicClosed extends ComicEvent {
  /// The worker is done.
  const new();
}
