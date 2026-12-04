/// The isolate that reads one comic (#1420), for as long as it is open.
///
/// The UI isolate never touches the archive: it asks, and the worker answers.
/// The worker serves a page the moment it is asked for — a request goes
/// ahead of the pass — and between requests it makes the pass. Of the
/// requests waiting it serves first the ones for the pages the reader is
/// on, then the newest (`comic_request_order.dart`):
///
///  * a cheap archive (zip, tar, RAR by file) has each page's size read from
///    the first 64 KiB of the page, in reading order;
///  * a costly one (`comic_costly.dart`) is read once, page by page in the
///    order it is packed in, each page written whole to the cache and its
///    size read from it; once every page is cached the archive is closed,
///    its memory is given back, and the pages are served from the files.
///
/// The sizes are posted in batches as they are found. When the pass ends the
/// manifest is written to the cache, and the next time the comic is opened
/// there is no pass at all. The cache is kept within its bounds.
library;

import 'dart:async';
import 'dart:collection';
import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:niman/src/comic/comic_archive.dart';
import 'package:niman/src/comic/comic_cache.dart';
import 'package:niman/src/comic/comic_key.dart';
import 'package:niman/src/comic/comic_manifest.dart';
import 'package:niman/src/comic/comic_messages.dart';
import 'package:niman/src/comic/comic_refused.dart';
import 'package:niman/src/comic/comic_request_order.dart';
import 'package:niman/src/comic/picture_size.dart';

/// What a page's size is read from: enough for any header but a JPEG with a
/// large profile ahead of its frame.
const int _headLength = 64 << 10;

/// The most sizes found that are held back before they are posted.
const int _batchSize = 32;

/// The longest the sizes found are held back.
const Duration _batchAge = Duration(milliseconds: 100);

/// What a worker is started with.
typedef ComicWorkerStart = ({
  SendPort events,
  String path,
  String cacheDir,
  Duration passDelay,
});

/// The entry point of the worker isolate.
Future<void> comicWorkerMain(ComicWorkerStart start) =>
    ComicWorker(start).run();

/// What [body] gives, or the error it throws, or the one the reader throws
/// where no one awaits it: a zip entry with an unsupported method does, from
/// the stream of its page, which then never ends. Left alone it ends the
/// isolate, and the whole comic with it, for one page that cannot be read.
Future<T> _guarded<T>(Future<T> Function() body) {
  final done = Completer<T>();
  void fail(Object error, StackTrace stack) {
    if (!done.isCompleted) done.completeError(error, stack);
  }

  unawaited(
    runZonedGuarded(() async {
      try {
        done.complete(await body());
      } on Object catch (error, stack) {
        fail(error, stack);
      }
    }, fail),
  );
  return done.future;
}

/// A comic's archive, its cache and its pass, behind the port a session
/// talks to.
final class ComicWorker {
  /// A worker for the comic [_start] names.
  new(this._start);

  final ComicWorkerStart _start;
  final ReceivePort _requests = ReceivePort();
  final Queue<ComicPageRequest> _waiting = Queue();
  final Queue<int> _pending = Queue();
  final Map<int, PictureSize> _fresh = {};
  late final ComicManifest _manifest;
  late final List<PictureSize?> _sizes;
  late final String _folder;
  Set<int> _cached = {};
  ComicArchive? _archive;
  Completer<void>? _wake;
  Timer? _heartbeat;
  ({int first, int last})? _focus;
  DateTime _posted = DateTime.now();
  bool _closing = false;
  bool _settled = false;
  bool _manifestKept = false;

  void _post(ComicEvent event) => _start.events.send(event);

  /// Opens the comic, tells the session, and serves it until it is closed.
  Future<void> run() async {
    _requests.listen(_hear);
    _start.events.send(_requests.sendPort);
    try {
      if (await _open()) await _loop();
    } finally {
      if (_heartbeat != null) {
        _heartbeat!.cancel();
        endComicFolderBeat(_folder);
      }
      try {
        await _archive?.close();
      } on Object {
        // Closing what is already gone.
      }
      _post(const ComicClosed());
      _requests.close();
    }
  }

  void _hear(Object? message) {
    switch (message) {
      case final ComicPageRequest request:
        _waiting.add(request);
      case final ComicFocusRequest focus:
        _focus = (first: focus.first, last: focus.last);
      case ComicCloseRequest():
        _closing = true;
    }
    final wake = _wake;
    if (wake != null && !wake.isCompleted) wake.complete();
  }

  Future<bool> _open() async {
    try {
      final path = _start.path;
      final stat = await File(path).stat();
      if (stat.type == FileSystemEntityType.notFound) {
        throw FileSystemException('The file is not there', path);
      }
      _folder = comicFolderOf(_start.cacheDir, path, stat.size, stat.modified);
      var manifest = await readManifest(_folder);
      final known = manifest != null;
      if (manifest == null) {
        final archive = _archive = await ComicArchive.open(path);
        manifest = ComicManifest(
          pages: archive.pages,
          sizes: List<PictureSize?>.filled(archive.pages.length, null),
          key: comicKey(archive.pages),
          costly: archive.costly,
          info: archive.info,
        );
      }
      _manifest = manifest;
      _manifestKept = known;
      _sizes = List<PictureSize?>.of(manifest.sizes);
      await keepComicFolder(_start.cacheDir, _folder);
      _heartbeat = Timer.periodic(
        comicHeartbeatEvery,
        (_) => beatComicFolder(_folder),
      );
      if (manifest.costly) _cached = await cachedPages(_folder);
      await _plan(known);
      _settled = _pending.isEmpty;
      _post(
        ComicOpened(
          manifest,
          settled: _settled,
          holdsArchive: _archive != null,
        ),
      );
      _posted = DateTime.now();
      return true;
    } on ComicRefused catch (error) {
      _post(ComicOpenFailed(error.reason, error.detail));
    } on FileSystemException catch (error) {
      _post(ComicOpenFailed(null, '$error'));
    } on Object catch (error) {
      _post(ComicOpenFailed(ComicRefusal.notAComic, '$error'));
    }
    return false;
  }

  /// What the pass has left to do. A comic whose manifest is in the cache
  /// has its sizes; a costly one may still miss pages, which are read in the
  /// order the archive stores them.
  Future<void> _plan(bool known) async {
    final count = _manifest.pages.length;
    if (!_manifest.costly) {
      if (!known) _pending.addAll(Iterable<int>.generate(count));
      return;
    }
    if (known && _cached.length >= count) return;
    final archive = _archive ??= await _openMatching();
    for (final index in archive.storageOrder) {
      if (!known || !_cached.contains(index)) _pending.add(index);
    }
  }

  Future<void> _loop() async {
    while (!_closing) {
      if (_waiting.isNotEmpty) {
        await _serve(takeNextComicRequest(_waiting, _focus));
      } else if (_pending.isNotEmpty) {
        await _step();
        if (_waiting.isEmpty && !_closing) await _sleep(_start.passDelay);
      } else if (!_settled) {
        await _settle();
      } else {
        await _sleep(null);
      }
    }
  }

  /// Waits until a request comes, or [limit] has passed.
  Future<void> _sleep(Duration? limit) async {
    final wake = _wake = Completer<void>();
    final timer = limit == null
        ? null
        : Timer(limit, () {
            if (!wake.isCompleted) wake.complete();
          });
    await wake.future;
    timer?.cancel();
    _wake = null;
  }

  Future<void> _serve(ComicPageRequest request) async {
    try {
      final bytes = await _guarded(() => _pageBytes(request.index));
      _post(ComicPageSent(request.id, TransferableTypedData.fromList([bytes])));
    } on Object catch (error) {
      _post(ComicPageFailed(request.id, '$error'));
    }
    _flushIfDue();
  }

  /// Page [index]: from its file when it is cached, else from the archive,
  /// and kept, with its size, for the pass has no need to read it again.
  Future<Uint8List> _pageBytes(int index) async {
    if (index < 0 || index >= _manifest.pages.length) {
      throw RangeError.index(index, _manifest.pages);
    }
    if (_cached.contains(index)) {
      try {
        return await cachedPageFile(_folder, index).readAsBytes();
      } on FileSystemException {
        _cached.remove(index);
      }
    }
    final bytes = await (await _openMatching()).pageBytes(index);
    _keep(index, bytes);
    return bytes;
  }

  /// The archive, opened if it is not: for a comic whose manifest came from
  /// the cache it is not until a page needs it.
  Future<ComicArchive> _openMatching() async {
    final held = _archive;
    if (held != null) return held;
    final archive = await ComicArchive.open(_start.path);
    final pages = _manifest.pages;
    var same = archive.pages.length == pages.length;
    for (var i = 0; same && i < pages.length; i++) {
      same = archive.pages[i] == pages[i];
    }
    if (!same) {
      await archive.close();
      throw const ComicRefused(
        ComicRefusal.notAComic,
        'the comic changed on disk',
      );
    }
    _archive = archive;
    _post(const ComicArchiveHeld(held: true));
    return archive;
  }

  /// One page of the pass; a page that cannot be read keeps no size.
  Future<void> _step() async {
    final index = _pending.removeFirst();
    try {
      await _guarded(() async {
        if (_cached.contains(index)) {
          _learn(index, await _cachedSize(index));
        } else if (_manifest.costly) {
          _keep(index, await (await _openMatching()).pageBytes(index));
        } else {
          final head = await (await _openMatching()).pageHead(
            index,
            _headLength,
          );
          _learn(index, pictureSizeOf(head));
        }
      });
    } on Object {
      // The page is corrupt, or the reader fails on it; the others are not
      // the worse for it.
    }
    _flushIfDue();
  }

  Future<PictureSize?> _cachedSize(int index) async {
    final file = await cachedPageFile(_folder, index).open();
    try {
      return pictureSizeOf(await file.read(_headLength));
    } finally {
      await file.close();
    }
  }

  /// Page [index] was read whole: a costly archive's is written to the
  /// cache, and its size is taken, and it is no longer the pass's to read.
  void _keep(int index, Uint8List bytes) {
    if (_manifest.costly) {
      try {
        writeCachedPage(_folder, index, bytes);
        _cached.add(index);
      } on FileSystemException {
        // No room, or no folder: the archive keeps serving the page.
      }
    }
    _pending.remove(index);
    _learn(index, pictureSizeOf(bytes));
  }

  void _learn(int index, PictureSize? size) {
    if (size == null || _sizes[index] == size) return;
    _sizes[index] = size;
    _fresh[index] = size;
  }

  void _flushIfDue() {
    if (_fresh.isEmpty) return;
    if (_fresh.length < _batchSize &&
        DateTime.now().difference(_posted) < _batchAge) {
      return;
    }
    _flush();
  }

  void _flush() {
    if (_fresh.isEmpty) return;
    _post(ComicSizesFound(Map<int, PictureSize>.of(_fresh)));
    _fresh.clear();
    _posted = DateTime.now();
  }

  /// Ends the pass: the archive of a costly comic whose pages are all cached
  /// is let go, the manifest is kept, and the cache is brought within its
  /// bounds.
  Future<void> _settle() async {
    _settled = true;
    _flush();
    final archive = _archive;
    if (archive != null &&
        _manifest.costly &&
        _cached.length >= _manifest.pages.length) {
      _archive = null;
      await archive.close();
      _post(const ComicArchiveHeld(held: false));
    }
    try {
      if (!_manifestKept) {
        writeManifest(_folder, _manifest.withSizes(_sizes));
        _manifestKept = true;
      }
      pruneComicCache(_start.cacheDir, _folder);
    } on FileSystemException {
      // The next open reads the pages again; nothing is lost but the time.
    }
    _post(const ComicPassDone());
  }
}
