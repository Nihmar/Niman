/// What a book's pane wears: the books' look, and its contents' panel the
/// colours of it in the app's own face.
library;

import 'package:flutter/material.dart';
import 'package:niman/src/epub/epub_looks.dart';
import 'package:niman/src/ui/epub_theme.dart';
import 'package:niman/src/ui/reader_contents/reader_contents.dart';
import 'package:niman/src/ui/reader_contents/reader_contents_pane.dart';

/// The whole [pane] in the books' look, its row included, built again as the
/// look changes, with [contents] to show in it.
final class EpubPaneLook extends StatelessWidget {
  /// The look around [pane].
  const new({required this.contents, required this.pane, super.key});

  /// The contents of the book read.
  final ReaderContents contents;

  /// Builds the pane.
  final WidgetBuilder pane;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: EpubLooks.revision,
    builder: (context, _) => Theme(
      data: epubThemeOf(context),
      child: ReaderContentsScope(
        contents: contents,
        theme: epubPanelThemeOf(context),
        child: Builder(builder: pane),
      ),
    ),
  );
}
