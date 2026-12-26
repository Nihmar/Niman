/// A run while the app is off the screen (#1548). On Android it goes on, under
/// a service that keeps the app's work alive and shows it as a notification.
/// Where there is none — an iPhone, a run that needs the screen, a service the
/// system refused or took away — leaving the app pauses the work between two
/// files and returning goes on: the system takes the app's work away in the
/// background, as it does text recognition's.
library;

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:niman/src/convert/convert_report.dart';
import 'package:niman/src/convert/convert_runner.dart';
import 'package:niman/src/core/background_work.dart';
import 'package:niman/src/ui/convert/convert_report_dialog.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:path/path.dart' as p;

/// Keeps [runner] going, or holds it, while the app is off the screen.
final class ConvertLifecycle with WidgetsBindingObserver {
  /// Watches the app for [runner]; [enabled] is whether this platform is one
  /// that loses its work in the background, the phones, and [background] what
  /// keeps this run going there; null pauses it.
  new(this.runner, {bool? enabled, this.background})
    : enabled =
          enabled ??
          (defaultTargetPlatform == TargetPlatform.android ||
              defaultTargetPlatform == TargetPlatform.iOS);

  /// The run that is kept or held.
  final ConvertRunner runner;

  /// Whether the app is watched at all.
  final bool enabled;

  /// What keeps the run going in the background.
  final BackgroundWork? background;

  bool _kept = false;
  bool _away = false;
  bool _over = false;
  Timer? _next;

  /// Starts watching.
  void attach() {
    if (!enabled) return;
    WidgetsBinding.instance.addObserver(this);
    if (background == null) return;
    runner.progress.addListener(_say);
    unawaited(_keep());
  }

  /// Stops watching; a run that is held is let go. A [report] nobody is there
  /// to read is said by a notification.
  void detach([ConvertReport? report]) {
    if (!enabled) return;
    _over = true;
    WidgetsBinding.instance.removeObserver(this);
    runner.resume();
    if (background case final background?) {
      runner.progress.removeListener(_say);
      _next?.cancel();
      unawaited(
        background.end(
          result: _away && report != null && !report.isSilent
              ? (
                  title: convertReportTitle(report),
                  text: [
                    AppStrings.convertReportConverted(report.converted),
                    if (report.failures.isNotEmpty)
                      AppStrings.convertReportFailed(report.failures.length),
                  ].join(' · '),
                  channel: AppStrings.convertStart,
                )
              : null,
        ),
      );
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused) {
      _away = true;
      if (!_kept) runner.pause();
    } else if (state == AppLifecycleState.resumed) {
      _away = false;
      runner.resume();
      // One refused or taken away can be had again from the screen.
      if (background != null && !_kept) unawaited(_keep());
    }
  }

  Future<void> _keep() async {
    final kept = await background!.start(
      _notice,
      onStop: () => unawaited(runner.stop()),
      onLost: () {
        _kept = false;
        if (_away) runner.pause();
      },
    );
    if (_over) return;
    _kept = kept;
    // The app was left before the answer came.
    if (kept) runner.resume();
  }

  /// Says where the run is, twice a second at most: Android drops the updates
  /// of an app that sends more than a few.
  void _say() => _next ??= Timer(const Duration(milliseconds: 500), () {
    _next = null;
    if (_kept) unawaited(background!.update(_notice));
  });

  WorkNotice get _notice {
    final progress = runner.progress.value;
    return (
      title: progress.stopping
          ? AppStrings.convertStopping
          : progress.several
          ? AppStrings.convertProgress(progress.done, progress.total)
          : AppStrings.convertPreparing,
      text: p.posix.basename(progress.current.replaceAll(r'\', '/')),
      done: progress.done,
      total: progress.total,
      stop: AppStrings.convertStop,
      channel: AppStrings.convertStart,
    );
  }
}
