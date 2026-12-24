/// How a card gets on a whiteboard (#1610): from the bar, a double tap, the
/// tree, the system's files or the clipboard.
library;

import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:niman/src/core/logging.dart';
import 'package:niman/src/editor/link_paste.dart' show clipboardUrl;
import 'package:niman/src/ui/strings.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_add_sheet.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_ask.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_clipboard.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_controller.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_files.dart';
import 'package:niman/src/whiteboard/whiteboard_document.dart';
import 'package:path/path.dart' as p;

/// Adds cards to one open whiteboard.
final class WhiteboardAdding {
  /// Adds to [controller], asking through [ask] and taking files through
  /// [files].
  const new({
    required this.controller,
    required this.ask,
    required this.files,
    required this.write,
  });

  /// The whiteboard.
  final WhiteboardController controller;

  /// The questions.
  final WhiteboardAsk ask;

  /// The files brought in.
  final WhiteboardFiles files;

  /// Opens a new text card to be written in.
  final void Function(String id) write;

  static const _log = AppLogger(name: 'whiteboard');

  static const Size _textSize = Size(224, 128);
  static const Size _fileSize = Size(256, 160);
  static const Size _pictureSize = Size(256, 192);
  static const Size _pageSize = Size(256, 96);

  /// Whether [url] is one a browser or the mail opens: a file that came from
  /// someone else says what a card opens, and it does not get to run anything.
  static bool opens(String url) => const {
    'http',
    'https',
    'mailto',
  }.contains(Uri.tryParse(url)?.scheme.toLowerCase());

  /// Offers everything that can be added, then adds it.
  Future<void> askWhatToAdd({required bool desktop}) async {
    final context = ask.context();
    if (context == null) return;
    final kind = await showWhiteboardAddSheet(context, desktop: desktop);
    if (kind != null) await add(kind);
  }

  /// Adds a card of [kind], asking what it takes, in the middle of the view.
  Future<void> add(WhiteboardAddKind kind) => switch (kind) {
    WhiteboardAddKind.text => Future.sync(addText),
    WhiteboardAddKind.libraryFile => _addFromLibrary(),
    WhiteboardAddKind.newNote => _addNewNote(),
    WhiteboardAddKind.systemFile => _addFromSystem(),
    WhiteboardAddKind.webPage => _addPage(),
    WhiteboardAddKind.group => addGroup(),
  };

  /// Adds a text card with its middle [at] a point, or in the middle of the
  /// view, and starts writing in it unless it has its [text] already.
  void addText({Offset? at, String text = ''}) {
    final id = controller.commands.add(
      (id, corner) => WhiteboardNode(
        id: id,
        type: 'text',
        text: text,
        x: corner.dx,
        y: corner.dy,
        width: _textSize.width,
        height: _textSize.height,
      ),
      size: _textSize,
      center: at ?? controller.viewport.center,
      prefix: 'text',
    );
    if (id != null && text.isEmpty) write(id);
  }

  /// Adds a card for each of the library's files at [paths].
  void addFiles(List<String> paths, {Offset? at}) {
    if (paths.isEmpty) return;
    controller.commands.addAll(
      [
        for (final path in paths)
          (id, corner) => WhiteboardNode(
            id: id,
            type: 'file',
            file: path,
            x: corner.dx,
            y: corner.dy,
            width: _sizeOf(path).width,
            height: _sizeOf(path).height,
          ),
      ],
      size: paths.any(_isPicture) ? _pictureSize : _fileSize,
      center: at ?? controller.viewport.center,
      prefix: 'file',
    );
  }

  /// Adds a card for each row of the tree at [paths], the folders among them
  /// left out.
  Future<void> addRows(List<String> paths, {required Offset at}) async {
    final root = files.root();
    if (paths.length < 2 || root == null) {
      addFiles(paths, at: at);
      return;
    }
    final rows = [
      for (final path in paths)
        if (!await FileSystemEntity.isDirectory(p.join(root, path))) path,
    ];
    if (!ask.gone) addFiles(rows, at: at);
  }

  static Size _sizeOf(String path) =>
      _isPicture(path) ? _pictureSize : _fileSize;

  static bool _isPicture(String path) => const {
    '.png',
    '.jpg',
    '.jpeg',
    '.gif',
    '.webp',
    '.bmp',
    '.svg',
  }.contains(p.posix.extension(path).toLowerCase());

  void _addPageAt(String url) => controller.commands.add(
    (id, corner) => WhiteboardNode(
      id: id,
      type: 'link',
      url: url,
      x: corner.dx,
      y: corner.dy,
      width: _pageSize.width,
      height: _pageSize.height,
    ),
    size: _pageSize,
    center: controller.viewport.center,
    prefix: 'link',
  );

  Future<void> _addFromLibrary() async {
    final path = await ask.note();
    if (path != null) addFiles([path]);
  }

  Future<void> _addNewNote() async {
    final create = ask.services().createMissingNote;
    final name = await ask.line(
      name: 'new-note',
      title: AppStrings.whiteboardNameNewNote,
      needed: true,
    );
    if (name == null || create == null) return;
    try {
      final path = await create(ask.beside(name));
      if (!ask.gone) addFiles([path]);
    } on Object catch (error) {
      _log.warning('note not made: $error');
      ask.say('whiteboard-note-failed', AppStrings.attachFailed(name));
    }
  }

  Future<void> _addFromSystem() async {
    await attach(await files.chosen());
  }

  /// Copies the files at [paths] into the library and adds a card for each.
  Future<bool> attach(List<String> paths) async {
    if (paths.isEmpty) return false;
    final held = await files.bring(paths);
    if (!ask.gone) addFiles(held);
    return held.isNotEmpty;
  }

  Future<void> _addPage() async {
    final address = await ask.line(
      name: 'link',
      title: AppStrings.whiteboardWebAddress,
      keyboardType: TextInputType.url,
      needed: true,
    );
    if (address == null) return;
    // As it is typed in a browser: the scheme may be left out.
    _addPageAt(clipboardUrl(address) ?? 'https://$address');
  }

  /// Puts a group around what is selected, or an empty one, asking its name
  /// first: it is one step of undo.
  Future<void> addGroup() async {
    final center = controller.viewport.center;
    final name = await ask.line(
      name: 'group',
      title: AppStrings.whiteboardGroupName,
    );
    if (name != null) controller.commands.group(name, center: center);
  }

  // The clipboard.

  /// Copies the selected cards, and removes them with [cut]: false with none.
  bool copy({bool cut = false}) {
    final text = controller.commands.copied();
    if (text == null) return false;
    unawaited(Clipboard.setData(ClipboardData(text: text)));
    if (cut) controller.commands.deleteSelected();
    return true;
  }

  /// Adds what the clipboard holds: files and pictures, cards of a whiteboard,
  /// a web address, else a text.
  Future<void> paste() async {
    final copied = await files.copied();
    if (copied.isNotEmpty && await attach(copied)) return;
    final text =
        (await Clipboard.getData(Clipboard.kTextPlain))?.text?.trim() ?? '';
    if (text.isEmpty || ask.gone) return;
    if (whiteboardCardsIn(text) case final cards?) {
      controller.commands.paste(cards, center: controller.viewport.center);
      return;
    }
    final url = clipboardUrl(text);
    if (url != null && opens(url)) return _addPageAt(url);
    addText(text: text);
  }
}
