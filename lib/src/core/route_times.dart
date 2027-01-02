import 'package:flutter/material.dart';
import 'package:niman/src/core/frame_log.dart';

/// Writes into the log what every sheet, dialog, menu and page costs to open
/// and to close ([logFrames]), from the navigator they all go through: a new
/// one is timed without a line of its own.
///
/// A navigator has an observer of its own: each takes a new one.
final class RouteTimes extends NavigatorObserver {
  /// The name of each route seen, found while it was on screen.
  static final Expando<String> _names = Expando();

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    // The first route is the navigator's own, not something opened.
    if (previousRoute == null) return;
    logFrames('ui', () => '${describeRoute(route)} open');
  }

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) {
    // Named now: it is gone when the lines are written.
    final name = describeRoute(route);
    logFrames('ui', () => '$name close');
  }

  @override
  void didReplace({Route<dynamic>? newRoute, Route<dynamic>? oldRoute}) {
    if (newRoute == null) return;
    logFrames('ui', () => '${describeRoute(newRoute)} open');
  }
}

/// What [route] is and what it is called in the code: `sheet NewSheet`.
///
/// The name is the first key or the first screen's class met in it; never a
/// text on it, which may be the user's own.
String describeRoute(Route<dynamic> route) {
  final kind = switch (route) {
    ModalBottomSheetRoute() => 'sheet',
    RawDialogRoute() => 'dialog',
    PopupRoute() => 'menu',
    _ => 'page',
  };
  final name = RouteTimes._names[route] ??= _nameIn(route);
  return '$kind ${name ?? '(unnamed)'}';
}

/// Flutter's own, which every sheet and dialog starts with.
const Set<String> _frames = {
  'BottomSheet',
  'DisplayFeatureSubScreen',
  'Dialog',
  'AlertDialog',
  'SimpleDialog',
};

final RegExp _screen = RegExp(r'^[A-Z]\w*(Screen|Page|Sheet|Dialog|Form)$');

String? _nameIn(Route<dynamic> route) {
  if (route.settings.name case final name?) return name;
  final context = route is ModalRoute ? route.subtreeContext : null;
  if (context == null || !context.mounted) return null;
  String? name;
  // A name is near the top, and a long page is not read to its end for one.
  var left = 600;
  void visit(Element element) {
    if (name != null || left-- <= 0) return;
    final widget = element.widget;
    final type = '${widget.runtimeType}';
    if (widget.key case ValueKey<String>(:final value)) {
      name = value;
    } else if (_screen.hasMatch(type) && !_frames.contains(type)) {
      name = type;
    } else {
      element.visitChildElements(visit);
    }
  }

  context.visitChildElements(visit);
  return name;
}
