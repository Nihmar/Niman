/// What a book's pane wears: the books' look, and its contents' panel the
/// colours of it in the app's own face.
library;

import 'package:flutter/material.dart';
import 'package:niman/src/epub/epub_hyphens.dart';
import 'package:niman/src/ui/epub_own_look.dart';
import 'package:niman/src/ui/epub_theme.dart';
import 'package:niman/src/ui/overlay_messenger.dart';
import 'package:niman/src/ui/reader_contents/reader_contents.dart';
import 'package:niman/src/ui/reader_contents/reader_contents_pane.dart';

/// The whole [pane] in the books' look, its row included, built again as the
/// look changes, with [contents] to show in it.
final class EpubPaneLook extends StatelessWidget {
  /// The look around [pane].
  const new({
    required this.contents,
    required this.own,
    required this.language,
    required this.pane,
    super.key,
  });

  /// The contents of the book read.
  final ReaderContents contents;

  /// The look the book is drawn in.
  final EpubOwnLook own;

  /// The language of the book read, once it is read and when it says one.
  final String? language;

  /// Builds the pane.
  final WidgetBuilder pane;

  /// What the look is made of.
  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: Listenable.merge([own, EpubHyphens.instance]),
    builder: (context, _) => Theme(
      data: epubThemeOf(context, look: own.look, language: language),
      child: ReaderContentsScope(
        contents: contents,
        theme: epubPanelThemeOf(context),
        child: Builder(builder: pane),
      ),
    ),
  );
}

/// The [pane] over the whole window (#621), in the root overlay: with the keys
/// it has in its place, and snack bars of its own, the shell's being behind it.
final class EpubPaneOverWindow extends StatelessWidget {
  /// The [pane], left by [onLeave].
  const new({
    required this.focus,
    required this.onLeave,
    required this.keys,
    required this.pane,
    super.key,
  });

  /// The focus it takes.
  final FocusNode focus;

  /// Leaves the screen: Esc does, as it leaves Zen.
  final VoidCallback onLeave;

  /// Binds the pane's keys over a widget.
  final Widget Function(Widget child) keys;

  /// The pane.
  final Widget pane;

  @override
  Widget build(BuildContext context) => Positioned.fill(
    child: OverlayMessenger(
      child: keys(
        Actions(
          actions: <Type, Action<Intent>>{
            DismissIntent: CallbackAction<DismissIntent>(
              onInvoke: (_) => onLeave(),
            ),
          },
          child: Focus(focusNode: focus, child: pane),
        ),
      ),
    ),
  );
}
