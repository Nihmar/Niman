/// Downloading and applying releases (issue #81: auto-update).
///
/// The metadata fetch runs in an isolate ([fetchLatestRelease], through
/// [Isolate.run]): no network I/O on the UI isolate. The download itself
/// streams to disk with [HttpClient], and its digest is computed on a
/// background isolate ([IsolateGauge.run]) so a 60-100 MB installer is
/// never read and hashed on the UI isolate (#495); drift writes stay on the
/// main isolate, in the scheduler's callbacks.
library;

import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:isolate';

import 'package:flutter/services.dart';
import 'package:niman/src/core/app_channel.dart';
import 'package:niman/src/core/changelog.dart';
import 'package:niman/src/core/files_blocking.dart' show hashFileSha256;
import 'package:niman/src/core/isolate_gauge.dart';
import 'package:niman/src/core/run_apart.dart';
import 'package:niman/src/update/app_version.dart';
import 'package:niman/src/update/cancellable_stream.dart';
import 'package:niman/src/update/release_asset.dart';
import 'package:niman/src/update/update_check.dart';
import 'package:path/path.dart' as p;

/// The GitHub API endpoint listing the latest Niman release.
const String latestReleaseUrl =
    'https://api.github.com/repos/Nihmar/Niman/releases/latest';

/// Fetches and decodes the latest-release payload.
///
/// A top-level function so the scheduler can run it in an isolate: it
/// takes nothing and touches no shared state.
Future<Map<String, dynamic>> fetchLatestReleaseJson() async {
  final client = HttpClient();
  try {
    final request = await client
        .getUrl(Uri.parse(latestReleaseUrl))
        .timeout(const Duration(seconds: 20));
    request.headers
      ..set(HttpHeaders.acceptHeader, 'application/vnd.github+json')
      ..set(HttpHeaders.userAgentHeader, 'niman-auto-update');
    final response = await request.close().timeout(const Duration(seconds: 20));
    final body = await response
        .transform(utf8.decoder)
        .join()
        .timeout(const Duration(seconds: 30));
    if (response.statusCode != HttpStatus.ok) {
      throw HttpException(
        'GitHub releases answered ${response.statusCode}',
        uri: Uri.parse(latestReleaseUrl),
      );
    }
    final decoded = jsonDecode(body);
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('GitHub releases answered no object');
    }
    return decoded;
  } finally {
    client.close();
  }
}

/// Fetches the latest published release off the UI isolate.
Future<LatestRelease> fetchLatestRelease() async {
  final json = await runApart(fetchLatestReleaseJson);
  return LatestRelease.fromJson(json);
}

/// The running app's version, through the changelog's [appVersion].
///
/// Throws when the version is unparseable or the platform channel is
/// unavailable: scheduled callers treat it as a quiet skip, display
/// callers catch it.
Future<AppVersion> currentAppVersion() async {
  final version = AppVersion.tryParse(await appVersion());
  if (version == null) {
    throw const FormatException('unparseable app version');
  }
  return version;
}

/// Runs the full update check for this device: latest release against the
/// running version, with this platform's asset selected.
///
/// Returns the available update, or null when current (or when the release
/// carries no asset for this device).
Future<UpdateAvailable?> checkNow({required AppVersion current}) async {
  final release = await fetchLatestRelease();
  final check = checkForUpdate(
    release: release,
    current: current,
    isAndroid: Platform.isAndroid,
  );
  return check is UpdateAvailable ? check : null;
}

/// The folder update downloads land in: the app support directory's
/// `updates/` folder on Android, the one platform that updates itself
/// (#1270). It needs no storage permission there, and the system installer
/// reads it through FileProvider (see `file_provider_paths.xml`).
Future<Directory> updateDownloadDirectory() => appSupportDirectory().then(
  (support) =>
      Directory(p.join(support.path, 'updates')).create(recursive: true),
);

/// The downloaded bytes did not match the release's published digest, or
/// the release published no digest to check them against.
///
/// Raised by [downloadAsset] after it deletes the artifact, so nothing
/// unverified is left on disk or handed to the platform (issue #384).
final class UpdateIntegrityException implements Exception {
  /// Creates the refusal for [message].
  const new(this.message);

  /// What went wrong, for the log.
  final String message;

  @override
  String toString() => 'UpdateIntegrityException: $message';
}

/// A download stopped by its own Cancel (#900): nothing was left on disk.
final class UpdateCancelled implements Exception {
  /// Creates the stop.
  const new();

  @override
  String toString() => 'UpdateCancelled';
}

/// Streams [asset] into [into] (default [updateDownloadDirectory]) and
/// verifies the bytes against the digest the release published.
///
/// [onProgress] hears the bytes received and the size the server gave, if
/// any, as they come (#900). [cancel] completes when the user gives up (#911):
/// the transfer is then ended on the spot — a stalled one too — and the
/// download is refused as [UpdateCancelled], the partial file removed. It is
/// asked again after the digest and before the rename, and before a file
/// already there is handed back, so a Cancel that lands while the file is
/// hashed does not become a download. A file already there under the asset's
/// name that passes the digest is the download: an install refused, or left
/// for a permission, does not fetch the same bytes again.
///
/// The body lands in `<name>.part` and is renamed to the asset's base name
/// only once its digest matches, so a file under the installer's name is
/// always a whole, verified download and never a half-written one an
/// interrupted transfer left behind (#495). That partial file is removed on
/// every failure — a transport error or a stall, not only a digest
/// mismatch. The body is bounded in silence, not in time: a server that
/// sends its headers and then goes quiet fails within [stallTimeout]
/// instead of holding the check open forever.
///
/// The file name is the asset's base name, so a hostile release cannot
/// escape the folder. A download whose sha256 does not match the digest
/// the release published, or an asset that published none, is deleted and
/// rethrown as [UpdateIntegrityException]; the caller then neither offers
/// nor applies it (issue #384).
Future<File> downloadAsset(
  ReleaseAsset asset, {
  Directory? into,
  Duration stallTimeout = const Duration(seconds: 30),
  void Function(int received, int? total)? onProgress,
  Future<void>? cancel,
}) async {
  var stopped = false;
  if (cancel != null) {
    unawaited(cancel.then((_) => stopped = true));
  }
  void checkCancelled() {
    if (stopped) throw const UpdateCancelled();
  }

  final dir = into ?? await updateDownloadDirectory();
  final file = File(p.join(dir.path, p.basename(asset.name)));
  // Hashed off the UI isolate, as a download is; a file that is not there
  // fails the read and is fetched.
  var cached = false;
  try {
    await _verifyDownload(asset, file);
    cached = true;
  } on Object {
    await _deleteQuietly(file);
  }
  checkCancelled();
  if (cached) return file;
  final part = File('${file.path}.part');
  final client = HttpClient();
  try {
    final request = await client
        .getUrl(Uri.parse(asset.downloadUrl))
        .timeout(const Duration(seconds: 20));
    final response = await request.close().timeout(const Duration(seconds: 20));
    if (response.statusCode != HttpStatus.ok) {
      throw HttpException(
        'download answered ${response.statusCode}',
        uri: Uri.parse(asset.downloadUrl),
      );
    }
    final total = response.contentLength < 0 ? null : response.contentLength;
    var received = 0;
    final sink = part.openWrite();
    try {
      var body = response
          .timeout(
            stallTimeout,
            onTimeout: (events) => events.addError(
              TimeoutException('no data for ${stallTimeout.inMilliseconds} ms'),
            ),
          )
          .map((chunk) {
            received += chunk.length;
            onProgress?.call(received, total);
            return chunk;
          });
      if (cancel != null) {
        body = untilCancelled(
          body,
          cancel,
          onCancel: () => const UpdateCancelled(),
        );
      }
      await sink.addStream(body);
    } finally {
      await _closeQuietly(sink);
    }
    await _verifyDownload(asset, part);
    checkCancelled();
    await part.rename(file.path);
    return file;
  } on Object {
    // Whatever failed — the transport, a stall, the digest — nothing
    // unverified is left on disk.
    await _deleteQuietly(part);
    rethrow;
  } finally {
    client.close(force: true);
  }
}

/// Closes [sink], swallowing a failure: the transfer's own error is the one
/// the caller needs, and a sink that was already aborted must not replace it.
Future<void> _closeQuietly(IOSink sink) async {
  try {
    await sink.close();
  } on Object {
    // The write already failed; the reason below is what matters.
  }
}

/// Removes [file] if it is there, ignoring a failure: the caller is already
/// unwinding an error.
Future<void> _deleteQuietly(File file) async {
  try {
    await file.delete();
  } on FileSystemException {
    // Already gone, or its handle is not released yet.
  }
}

/// Checks [file]'s bytes against [asset]'s published digest.
///
/// The file is read and hashed on a background isolate ([IsolateGauge.run]),
/// never on the UI isolate: a 60-100 MB installer hashed with `readSync` in
/// Dart froze the UI for a second or more (#495). Throws
/// [UpdateIntegrityException] on a mismatch, or when the release carried no
/// sha256 digest at all: an unverifiable download is not silently trusted.
/// The caller removes the file.
Future<void> _verifyDownload(ReleaseAsset asset, File file) async {
  final expected = asset.expectedSha256;
  if (expected == null) {
    throw UpdateIntegrityException(
      'asset ${asset.name} published no sha256 digest to verify against',
    );
  }
  // The closure carries only the path string: [IsolateGauge] spawns the
  // read, and the gauge makes a stuck one visible in an exported log.
  final path = file.path;
  final actual = await IsolateGauge.run(
    () => hashFileSha256(File(path)),
    'verify ${asset.name}',
  );
  if (actual != expected) {
    throw UpdateIntegrityException(
      'asset ${asset.name} failed its digest check '
      '(downloaded $actual, published $expected)',
    );
  }
}

/// Hands a downloaded [file] to the platform: opens Android's package
/// installer for the APK (issue #81) and returns whether it launched; the
/// user still confirms there.
Future<bool> applyDownloadedUpdate(File file) => installApk(file);

/// Whether Android lets the app install a package now: "Install unknown
/// apps" for Niman (#900). True off Android, and where the bridge is not
/// there (tests): the installer is then the one to say so.
Future<bool> canInstallPackages() async {
  if (!Platform.isAndroid) return true;
  try {
    return await const MethodChannel('niman/update')
            .invokeMethod<bool>('canInstallPackages') ??
        true;
  } on Object {
    return true;
  }
}

/// Opens Android's "Install unknown apps" page for Niman (#900); false
/// when it could not be opened.
Future<bool> openInstallPermission() async {
  try {
    return await const MethodChannel('niman/update')
            .invokeMethod<bool>('openInstallPermission') ??
        false;
  } on Object {
    return false;
  }
}

/// Removes what earlier downloads left in Android's updates folder (#900):
/// run at launch, when an installed update has done its work and a refused
/// one is fetched again only if it is still wanted. Nothing else downloads
/// an update.
Future<void> clearUpdateDownloads() async {
  if (!Platform.isAndroid) return;
  try {
    final dir = await updateDownloadDirectory();
    await for (final entry in dir.list()) {
      if (entry is File) await _deleteQuietly(entry);
    }
  } on FileSystemException {
    // Nothing to clear, or not now: the next launch tries again.
  }
}

/// Opens the system package installer for the downloaded [apk].
///
/// False when the bridge is unreachable (tests) or the installer
/// refuses the file; the APK stays in the updates folder either way.
Future<bool> installApk(File apk) async {
  try {
    final launched = await const MethodChannel('niman/update')
        .invokeMethod<bool>('installApk', {'path': apk.path});
    return launched ?? false;
  } on Object {
    return false;
  }
}
