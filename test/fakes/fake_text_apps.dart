import 'package:niman/src/ui/selection_bar/text_app.dart';
import 'package:niman/src/ui/selection_bar/text_app_pins.dart';
import 'package:niman/src/ui/selection_bar/text_app_source.dart';

/// The app [package] called [name], for a test's list.
TextApp textApp(String package, String name, {String appName = ''}) => TextApp(
  package: package,
  activity: '$package.Main',
  name: name,
  appName: appName,
);

/// The apps of a device that is not there.
final class FakeTextAppSource implements TextAppSource {
  /// A device with [apps] installed.
  new(this.apps);

  /// What is installed.
  final List<TextApp> apps;

  /// How many times they were listed.
  int listed = 0;

  /// Whether the system answers with an error.
  bool fails = false;

  /// What was handed over, and to which app.
  final List<({String app, String text})> opened = [];

  @override
  Future<List<TextApp>> list() async {
    listed++;
    if (fails) throw StateError('no list');
    return [...apps];
  }

  @override
  Future<bool> open(TextApp app, String text) async {
    if (!apps.any((installed) => installed.id == app.id)) return false;
    opened.add((app: app.id, text: text));
    return true;
  }
}

/// Pins kept in memory.
final class MemoryTextAppPins implements TextAppPins {
  /// The ids pinned.
  List<String> ids = const [];

  @override
  Future<List<String>> read() async => ids;

  @override
  Future<void> write(List<String> ids) async => this.ids = ids;
}
