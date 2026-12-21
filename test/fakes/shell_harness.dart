// What every widget test that drives the whole shell needs: the
// directory-picker stub the open flow goes through, the pump helpers for
// a shell full of streams and animations, and the finders for its
// dialogs and tree rows.
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/ui/tree.dart';

/// A [FilePickerPlatform] stub: [directory] is what `getDirectoryPath`
/// returns (null = the user canceled).
final class FakeFilePicker extends FilePickerPlatform {
  /// The folder the picker answers with.
  String? directory;

  /// The file the single-file picker answers with (null = canceled).
  String? file;

  /// The extensions the last single-file pick offered.
  List<String>? offeredExtensions;

  @override
  Future<PlatformFile?> pickFile({
    String? dialogTitle,
    String? initialDirectory,
    FileType type = FileType.any,
    List<String>? allowedExtensions,
    void Function(FilePickerStatus)? onFileLoading,
    int compressionQuality = 0,
    AndroidOptions androidOptions = const AndroidOptions(),
    DarwinOptions darwinOptions = const DarwinOptions(),
    WindowsOptions windowsOptions = const WindowsOptions(),
    LinuxOptions linuxOptions = const LinuxOptions(),
    WebOptions webOptions = const WebOptions(),
  }) async {
    offeredExtensions = allowedExtensions;
    final path = file;
    if (path == null) return null;
    return _PickedFile(path);
  }

  @override
  Future<String?> getDirectoryPath({
    String? dialogTitle,
    String? initialDirectory,
    AndroidOptions androidOptions = const AndroidOptions(),
    WindowsOptions windowsOptions = const WindowsOptions(),
    LinuxOptions linuxOptions = const LinuxOptions(),
    WebOptions webOptions = const WebOptions(),
  }) async {
    return directory;
  }
}

/// A picked file that is only its path: the flows under test read it
/// themselves.
final class _PickedFile extends PlatformFile {
  new(this._path);

  final String _path;

  @override
  String get name => _path.split('/').last;

  @override
  Uri get uri => Uri.file(_path);

  @override
  // Its type is cross_file's, which the app does not depend on, and
  // nothing under test asks for it.
  // ignore: always_declare_return_types, type_annotate_public_apis
  get xFile => throw UnimplementedError();

  @override
  int? lengthSync() => null;

  @override
  Future<int> length() async => 0;

  @override
  Future<Uint8List> readAsBytes() async => Uint8List(0);

  @override
  Stream<Uint8List> readAsByteStream() => const Stream.empty();
}

/// Installs a [FakeFilePicker] for the current test and restores the
/// previous platform after it.
///
/// Call it from `setUp` or from the test body; the teardown is
/// registered for you, so a test can never leak the stub into the next
/// one.
FakeFilePicker useFakeFilePicker() {
  final picker = FakeFilePicker();
  final previous = FilePickerPlatform.instance;
  FilePickerPlatform.instance = picker;
  addTearDown(() => FilePickerPlatform.instance = previous);
  return picker;
}

/// The text input of whichever dialog is open.
///
/// Scoped to the dialog because the note editor is a text field too, so
/// an unscoped finder is ambiguous inside the shell.
Finder dialogField() => find.descendant(
  of: find.byType(AlertDialog),
  matching: find.byType(TextField),
);

/// The tree pane itself: the width assertions measure its rect.
Finder noteTree() => find.byType(NoteTree);

/// The tree row (not the detail pane) showing [name].
///
/// With [offstage] true it also finds the tree under a pushed screen
/// (trash, settings): the shell keeps rebuilding underneath and stays
/// reachable.
Finder noteRow(String name, {bool offstage = false}) => find.descendant(
  of: find.byType(NoteTree, skipOffstage: !offstage),
  matching: find.text(name, skipOffstage: !offstage),
  skipOffstage: !offstage,
);

/// Pumps enough fake time for streams and dialogs to settle and
/// snackbars to auto-dismiss.
Future<void> settle(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(seconds: 4));
  await tester.pump(const Duration(seconds: 1));
}

/// Sends [key] with [modifiers] held down, as an accelerator is pressed:
/// the panes' keyboard walks read the modifier state for themselves and
/// must leave a modified key to the app's own bindings (#727).
Future<void> sendWithModifiers(
  WidgetTester tester,
  LogicalKeyboardKey key,
  List<LogicalKeyboardKey> modifiers,
) async {
  for (final modifier in modifiers) {
    await tester.sendKeyDownEvent(modifier);
  }
  await tester.sendKeyEvent(key);
  for (final modifier in modifiers.reversed) {
    await tester.sendKeyUpEvent(modifier);
  }
  await tester.pump();
}

/// Animates the New sheet to its resting state: Material's bottom sheet
/// takes 250 ms to come up.
Future<void> settleFabMenu(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
}

/// Taps a control at the foot of the screen, dismissing any snackbar first:
/// a fixed snackbar covers the strip under it.
Future<void> tapTreeFooterAction(WidgetTester tester, Finder finder) async {
  final messenger = find.byType(ScaffoldMessenger);
  if (messenger.evaluate().isNotEmpty) {
    tester.state<ScaffoldMessengerState>(messenger.first).clearSnackBars();
  }
  // Let any snackbar finish its exit before tapping the footer under it.
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 500));
  await tester.tap(finder);
}

/// Opens the create affordance of whichever layout is up: the phone's New
/// sheet, or the wide layout's rail's New (#1266). The
/// individual actions share their keys across layouts.
Future<void> openNewItemMenu(WidgetTester tester) async {
  final fab = find.byKey(const Key('new-note-fab'));
  if (fab.evaluate().isNotEmpty) {
    await tester.tap(fab);
    await settleFabMenu(tester);
    return;
  }
  await tester.tap(find.byKey(const Key('rail-new')));
  await settle(tester);
}

/// Opens a library at `<parent>/<name>` through the "Create new" flow.
Future<void> openLibrary(
  WidgetTester tester,
  FakeFilePicker picker, {
  String parent = '/fake',
  String name = 'library',
}) async {
  picker.directory = parent;
  await tester.tap(find.text('Create new'));
  await settle(tester);
  await tester.enterText(dialogField(), name);
  await tester.pump(); // Frame: "Create" tracks the (trimmed) name.
  await tester.tap(find.text('Create'));
  await settle(tester);
}

/// Emulates a [size] surface (logical pixels) for the current test.
void setSurfaceSize(WidgetTester tester, Size size) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

/// Runs a test as on a desktop: the pointer's density, the wide chrome at
/// its drawn sizes -- the rail of 80 px with its names, 42 without, the 8 px
/// divider strip. A test that
/// pins those numbers says so with `variant: desktopDensity`: the test
/// binding's default platform is Android, whose density is a thumb's
/// (#849), and the wide chrome follows it.
final desktopDensity = TargetPlatformVariant.only(TargetPlatform.windows);

/// Opens the library window from the rail's menu: a tap on the
/// library item, then **Switch library**.
Future<void> openLibraryWindow(WidgetTester tester) async {
  await tester.tap(find.byKey(const Key('rail-library')));
  await settle(tester);
  await tester.tap(find.byKey(const Key('library-menu-open')));
  await settle(tester);
}
