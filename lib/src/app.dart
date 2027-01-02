import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:niman/src/core/app_channel.dart';
import 'package:niman/src/core/app_theme.dart';
import 'package:niman/src/core/changelog.dart';
import 'package:niman/src/core/drop_in.dart';
import 'package:niman/src/core/language.dart';
import 'package:niman/src/core/launch_requests.dart';
import 'package:niman/src/core/route_times.dart';
import 'package:niman/src/core/text_scale.dart';
import 'package:niman/src/core/week_start.dart';
import 'package:niman/src/ui/changelog.dart';
import 'package:niman/src/ui/close_guard.dart';
import 'package:niman/src/ui/device_shape.dart';
import 'package:niman/src/ui/drop_target.dart';
import 'package:niman/src/ui/library_home.dart';
import 'package:niman/src/ui/pointer_menu_scope.dart';
import 'package:niman/src/ui/theme/device_colors.dart';
import 'package:niman/src/ui/theme/palettes.dart';
import 'package:niman/src/ui/theme/toast_width_scope.dart';
import 'package:niman/src/ui/unsaved_notes.dart';
import 'package:niman/src/ui/week_start_localizations.dart';
import 'package:niman/src/ui/window_controller.dart';

/// Root widget of the Niman application.
///
/// Owns the [MaterialApp], the theme, the app language and the interface
/// text size: it keeps [AppLanguages.system] in step with the OS and
/// rebuilds everything below when the resolved language, either text
/// scale or the theme changes, so a settings change reaches every open
/// screen at once.
class NimanApp extends StatefulWidget {
  /// Creates the application root.
  const new({super.key});

  @override
  State<NimanApp> createState() => _NimanAppState();
}

class _NimanAppState extends State<NimanApp> with WidgetsBindingObserver {
  final List<NavigatorObserver> _observers = [RouteTimes()];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _readSystemLanguage();
    // Material You: what the OS answers arrives a frame or two in, and
    // the app wears its own seed until then (T-M6-05).
    unawaited(readDeviceColors());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  /// The OS language changed while the app was running.
  @override
  void didChangeLocales(List<Locale>? locales) {
    super.didChangeLocales(locales);
    _readSystemLanguage();
  }

  void _readSystemLanguage() {
    AppLanguages.system = AppLanguages.fromLocales(
      WidgetsBinding.instance.platformDispatcher.locales,
    );
    AppWeekStart.systemChanged();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([
        AppLanguages.revision,
        AppTextScales.revision,
        AppThemes.revision,
        AppWeekStart.revision,
      ]),
      builder: (context, _) => MaterialApp(
        navigatorObservers: _observers,
        title: isTestingBuild ? 'Niman (testing)' : 'Niman',
        theme: buildAppTheme(AppThemes.effective, Brightness.light),
        darkTheme: buildAppTheme(AppThemes.effective, Brightness.dark),
        themeMode: AppThemes.mode,
        // The device class is told once, above every route and override
        // (#849). The interface slider, applied once for the whole app
        // (T-M6-12).
        // It multiplies the platform scaler rather than replacing it, so
        // the OS accessibility setting still counts; the note text does
        // not come through here — the note pane carries the note scale in
        // a MediaQuery of its own. Every menu is the pointer's compact one
        // on a desktop, from the theme as the app is drawn with it, and a
        // desktop toast is kept inside the window (#1499).
        builder: (context, child) => ToastWidthScope(
          child: PointerMenuScope(
            child: DeviceShapeScope(
              child: AppTextScaleScope(
                child: MediaQuery(
                  data: MediaQuery.of(context).copyWith(
                    textScaler: ComposedTextScaler(
                      MediaQuery.textScalerOf(context),
                      AppTextScales.ui,
                    ),
                  ),
                  // Files and folders dropped anywhere on the window (#75),
                  // over whichever screen is up.
                  child: Consumer(
                    builder: (context, ref, _) => AppDropTarget(
                      requests: ref.watch(launchRequestsProvider),
                      drops: ref.watch(dropTargetServiceProvider),
                      child: child ?? const SizedBox.shrink(),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        locale: AppLanguages.locale,
        supportedLocales: [
          for (final language in AppLanguages.supported) Locale(language.id),
        ],
        localizationsDelegates: [
          // Flutter's, the week starting on the day in force (#566).
          WeekStartMaterialLocalizations.current(),
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        // The close guard sits directly under the MaterialApp, not above
        // it: the ask is a dialog, so it needs the Navigator and the
        // ScaffoldMessenger the app provides.
        home: Consumer(
          builder: (context, ref, _) {
            // The update notice (issue #80): what changed since the
            // launch the user last saw. The provider marks the version
            // seen before it reports, so a force-quit with the dialog up
            // does not re-ask on the next launch.
            ref.listen<AsyncValue<List<ChangelogVersion>?>>(
              changelogUpdateProvider,
              (previous, next) {
                final versions = next.value;
                if (versions == null || versions.isEmpty) return;
                // The dialog needs the Navigator, which exists only once
                // the home is in the tree: defer to the next frame.
                SchedulerBinding.instance.addPostFrameCallback((_) {
                  if (!context.mounted) return;
                  unawaited(showChangelogUpdateDialog(context, versions));
                });
              },
            );
            return CloseGuard(
              tracker: ref.watch(unsavedTrackerProvider),
              window: ref.watch(windowControllerProvider),
              child: const LibraryHome(),
            );
          },
        ),
      ),
    );
  }
}
