import 'package:flutter/foundation.dart';
import 'package:niman/src/core/name_sort_key.dart';

/// An app that takes a selection's text (Android's `ACTION_PROCESS_TEXT`),
/// as *Other apps* lists it.
@immutable
final class TextApp {
  /// The activity [activity] of the app [package], called [name].
  const new({
    required this.package,
    required this.activity,
    required this.name,
    this.appName = '',
    this.icon,
  });

  /// Reads an entry of the platform's list; null when it names no activity.
  static TextApp? fromMap(Map<Object?, Object?> map) {
    final package = map['package'];
    final activity = map['activity'];
    if (package is! String || activity is! String) return null;
    final label = map['label'];
    final app = map['appLabel'];
    final icon = map['icon'];
    final appName = app is String ? app.trim() : '';
    final own = label is String ? label.trim() : '';
    return TextApp(
      package: package,
      activity: activity,
      // An app with no name at all is told by its package, as the system's
      // own settings do.
      name: own.isNotEmpty
          ? own
          : appName.isNotEmpty
          ? appName
          : package,
      appName: appName,
      icon: icon is Uint8List && icon.isNotEmpty ? icon : null,
    );
  }

  /// The app's package.
  final String package;

  /// The activity's class: what starts it, never what is shown.
  final String activity;

  /// What the reader sees.
  final String name;

  /// The app's own name, where the activity's is another.
  final String appName;

  /// The icon as a PNG, null when it could not be read.
  final Uint8List? icon;

  /// What a pin is kept under.
  String get id => '$package/$activity';

  TextApp _called(String name) => TextApp(
    package: package,
    activity: activity,
    name: name,
    appName: appName,
    icon: icon,
  );
}

/// [apps] with no two called the same, by name: an activity named as another
/// app's takes its app's name too, and what is still the same — two
/// activities of one app — a number.
List<TextApp> toldApart(List<TextApp> apps) {
  final byApp = _renamed(
    apps,
    (group) => group.map((app) => app.package).toSet().length < 2
        ? group
        : [
            for (final app in group)
              if (app.appName.isEmpty || app.appName == app.name)
                app
              else
                app._called('${app.name} · ${app.appName}'),
          ],
  );
  final numbered = _renamed(byApp, (group) {
    // By activity, so that a number stays with its activity.
    final sorted = [...group]..sort((a, b) => a.id.compareTo(b.id));
    return [
      for (final (i, app) in sorted.indexed)
        if (i == 0) app else app._called('${app.name} (${i + 1})'),
    ];
  });
  return numbered..sort((a, b) {
    final names = foldName(a.name).compareTo(foldName(b.name));
    return names != 0 ? names : a.id.compareTo(b.id);
  });
}

/// [apps] with each group of the same name passed through [rename].
List<TextApp> _renamed(
  List<TextApp> apps,
  List<TextApp> Function(List<TextApp> group) rename,
) {
  final groups = <String, List<TextApp>>{};
  for (final app in apps) {
    groups.putIfAbsent(foldName(app.name), () => []).add(app);
  }
  return [
    for (final group in groups.values)
      ...group.length < 2 ? group : rename(group),
  ];
}
