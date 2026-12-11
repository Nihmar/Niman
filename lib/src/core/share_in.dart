/// Share-in: what another Android app hands Niman (#40).
///
/// Android delivers `ACTION_SEND`/`ACTION_VIEW` to the activity; the
/// platform bridge turns the intent into one of the [ShareRequest]s here
/// and this channel carries it to the shell. Text goes to the quick note,
/// a file is imported into the library — see `_handleShare` in the shell.
/// A book another app *opens* Niman with (*Open with*, as against *Share*)
/// is read instead (#281): the service hands it to the launch requests, which
/// route it as a book a desktop launch carries.
///
/// The file half needs a copy: Android hands a `content://` URI, which no
/// file API can read or keep, so the platform side reads the bytes and
/// writes them to its own cache; Dart imports that copy and deletes it.
library;

import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:niman/src/core/launch_requests.dart';
import 'package:niman/src/core/logging.dart';
import 'package:niman/src/epub/epub_archive.dart';

/// One thing another app shared into Niman.
sealed class ShareRequest {
  /// Creates a share request.
  const new();
}

/// Text shared into Niman: a web page or a quote from one (#531), else
/// inserted into the quick note.
final class SharedText extends ShareRequest {
  /// Creates a text share.
  const new(this.text, {this.subject});

  /// The shared text, as the sender wrote it.
  final String text;

  /// The share's subject: a browser puts the page's title there.
  final String? subject;
}

/// A file shared into Niman, to import into the library.
final class SharedFile extends ShareRequest {
  /// Creates a file share; [opened] says it was *Open with*, not *Share*.
  const new({required this.path, required this.name, this.opened = false});

  /// Absolute path of the copy the platform made in its own cache.
  final String path;

  /// The display name the sender gave the file, extension included.
  final String name;

  /// Whether the file was opened with Niman (`ACTION_VIEW`) rather than sent
  /// to it (`ACTION_SEND`): a platform side that does not say sent it.
  final bool opened;
}

/// Reads a share payload off the channel, or null when it is not one this
/// app knows (an older platform side, a share kind not routed yet).
ShareRequest? shareRequestFrom(Object? payload) {
  if (payload is! Map) return null;
  switch (payload['type']) {
    case 'text':
      final text = payload['text'];
      if (text is! String || text.trim().isEmpty) return null;
      final subject = payload['subject'];
      return SharedText(
        text,
        subject: subject is String && subject.trim().isNotEmpty
            ? subject
            : null,
      );
    case 'file':
      final path = payload['path'];
      if (path is! String || path.isEmpty) return null;
      final name = payload['name'];
      return SharedFile(
        path: path,
        name: name is String && name.trim().isNotEmpty ? name : 'Shared.md',
        opened: payload['opened'] == 'true',
      );
    default:
      return null;
  }
}

/// What the shell needs from the platform share layer.
///
/// Implemented by [PlatformShareInService] (Android and iOS) and
/// [NoopShareInService] (elsewhere), plus a fake in widget tests.
abstract interface class ShareInService {
  /// Shares arriving while the app runs.
  Stream<ShareRequest> get requests;

  /// The share a cold start was launched with (once, then null).
  Future<ShareRequest?> consumeLaunchRequest();

  /// Sorts the share a cold start was launched with: a book it opened Niman
  /// with goes to the launch requests to be read, and is not the share
  /// [consumeLaunchRequest] gives. Asked for at start, since a book needs no
  /// library to be read in.
  Future<void> routeLaunchedBook();

  /// Releases resources.
  Future<void> dispose();
}

/// Creates the platform service: the Android share bridge, and on iOS the
/// share extension's inbox (#1496) over the same channel; a no-op elsewhere
/// (no desktop has a system share sheet; files arrive there through the
/// association and the drop, #41/#75).
///
/// [isAndroid] and [isIOS] override the host platform so a plain test can
/// cover the branches that do not run here. The books opened with Niman go to
/// [launches].
ShareInService createShareInService({
  bool? isAndroid,
  bool? isIOS,
  LaunchRequests? launches,
}) {
  if ((isAndroid ?? Platform.isAndroid) || (isIOS ?? Platform.isIOS)) {
    return PlatformShareInService(launches: launches);
  }
  return const NoopShareInService();
}

/// The app's share-in service.
final shareInServiceProvider = Provider<ShareInService>((ref) {
  final service = createShareInService(
    launches: ref.read(launchRequestsProvider),
  );
  ref.onDispose(() => unawaited(service.dispose()));
  return service;
});

/// Share-in over the `niman/share` method channel: Android's share intents,
/// and the inbox of iOS's share extension (`ShareInbox.swift`), which sends
/// the same payloads.
final class PlatformShareInService implements ShareInService {
  /// Creates the service; [channel] is injected in tests. With [launches],
  /// a book opened with Niman is handed to it to be read; without, it is
  /// a share like any other file.
  new({MethodChannel? channel, this.launches})
    : _channel = channel ?? const MethodChannel('niman/share') {
    _channel.setMethodCallHandler(_onCall);
  }

  static const AppLogger _log = AppLogger(name: 'share');

  final MethodChannel _channel;

  /// Where the books opened with Niman go.
  final LaunchRequests? launches;

  /// The cold start's share, asked of the platform once and sorted.
  Future<ShareRequest?>? _launch;
  bool _launchTaken = false;

  /// Shares that arrived before anyone listened — a share that lands while
  /// the library picker is up has no shell to take it yet, and dropping it
  /// would lose the user's text or file.
  final List<ShareRequest> _waiting = <ShareRequest>[];

  late final StreamController<ShareRequest> _requests =
      StreamController<ShareRequest>.broadcast(onListen: _flush);

  @override
  Stream<ShareRequest> get requests => _requests.stream;

  void _flush() {
    if (_waiting.isEmpty) return;
    final queued = List<ShareRequest>.of(_waiting);
    _waiting.clear();
    queued.forEach(_requests.add);
  }

  @override
  Future<ShareRequest?> consumeLaunchRequest() async {
    final request = await (_launch ??= _askLaunch());
    if (_launchTaken) return null;
    _launchTaken = true;
    return request;
  }

  @override
  Future<void> routeLaunchedBook() async {
    await (_launch ??= _askLaunch());
  }

  /// The share the platform kept for the cold start, a book it opened
  /// handed on to be read and none left to give.
  Future<ShareRequest?> _askLaunch() async {
    final ShareRequest? request;
    final Object? payload;
    try {
      payload = await _channel.invokeMethod<Object?>('consumeLaunchRequest');
      request = shareRequestFrom(payload);
    } on PlatformException catch (error) {
      _log.warning('launch share unavailable ($error)');
      return null;
    } on MissingPluginException {
      return null;
    }
    final routed = request is SharedFile && await _readsOpened(request);
    await _ack(payload);
    return routed ? null : request;
  }

  /// Tells the platform side it may let go of a share it sent (iOS's inbox
  /// keeps an item until then, and sends it again at the next run if the
  /// hand-off failed): Android's payloads carry no `id` and need none.
  Future<void> _ack(Object? payload) async {
    if (payload is! Map || payload['id'] is! String) return;
    try {
      await _channel.invokeMethod<void>('ack', payload['id']);
    } on PlatformException catch (error) {
      _log.warning('share not acknowledged ($error)');
    } on MissingPluginException {
      // No host handler: nothing is kept for it.
    }
  }

  /// Hands [file] to the launch requests when it is a book or a comic opened
  /// with Niman, and says whether it did. Its copy in the cache is the
  /// book's to delete once it is let go. An EPUB is also told by how the
  /// file begins; a comic only by its name, which the platform side gives
  /// the extension its type says.
  Future<bool> _readsOpened(SharedFile file) async {
    final launches = this.launches;
    if (launches == null || !file.opened) return false;
    if (!isReadableBook(file.name) && !await looksLikeEpub(file.path)) {
      return false;
    }
    launches.openBook((path: file.path, name: file.name, consume: true));
    return true;
  }

  /// The host forwards a share that reached an already-running app.
  Future<void> _onCall(MethodCall call) async {
    if (call.method != 'share') return;
    final request = shareRequestFrom(call.arguments);
    if (request == null) {
      _log.warning('unusable share ${call.arguments}');
      // An item that cannot be read would come back at every run.
      await _ack(call.arguments);
      return;
    }
    _log.debug('shared in: ${request.runtimeType}');
    if (request is SharedFile && await _readsOpened(request)) {
      await _ack(call.arguments);
      return;
    }
    if (_requests.hasListener) {
      _requests.add(request);
    } else {
      _waiting.add(request);
    }
    // In the service's hands: a listener now, or the queue until one comes.
    await _ack(call.arguments);
  }

  @override
  Future<void> dispose() async {
    _channel.setMethodCallHandler(null);
    await _requests.close();
  }
}

/// The off-Android service: nothing is ever shared in.
final class NoopShareInService implements ShareInService {
  /// Creates the no-op service.
  const new();

  @override
  Stream<ShareRequest> get requests => const Stream<ShareRequest>.empty();

  @override
  Future<ShareRequest?> consumeLaunchRequest() async => null;

  @override
  Future<void> routeLaunchedBook() async {}

  @override
  Future<void> dispose() async {}
}
