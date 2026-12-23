/// What the reader's panel holds, in the surface it stands on: the contents,
/// the bookmarks or the pages, whichever [ReaderContents] says shows.
library;

import 'package:flutter/material.dart';
import 'package:niman/src/ui/pointer_density.dart';
import 'package:niman/src/ui/reader_contents/reader_bookmarks_view.dart';
import 'package:niman/src/ui/reader_contents/reader_contents.dart';
import 'package:niman/src/ui/reader_contents/reader_contents_view.dart';
import 'package:niman/src/ui/reader_contents/reader_pages_view.dart';
import 'package:niman/src/ui/reader_contents/reader_panel_switch.dart';

/// The surface the panel is drawn on.
enum ReaderPanelSurface {
  /// Beside the text, in the pane: a hairline between them.
  flat,

  /// Over the text, with a shadow and its start corners rounded.
  over,

  /// An island of its own, which brings its ground and its corners.
  island,
}

/// The panel of [contents] in [look], on [surface].
final class ReaderPanelBody extends StatelessWidget {
  /// The panel.
  const new({
    required this.contents,
    required this.look,
    required this.surface,
    this.foot = 0,
    super.key,
  });

  /// The panel's state and what it holds.
  final ReaderContents contents;

  /// The panel's look.
  final ThemeData look;

  /// Where it stands.
  final ReaderPanelSurface surface;

  /// The height at its bottom something else may cover.
  final double foot;

  static const Radius _corner = Radius.circular(10);

  @override
  Widget build(BuildContext context) {
    final part = contents.showing;
    // The island is there before its contents are: its ground, and no more.
    if (part == null) {
      return surface == ReaderPanelSurface.island
          ? const SizedBox.expand()
          : const SizedBox.shrink();
    }
    final keyboard = contents.takeKeyboard() && pointerDense(look);
    final bookmarks = contents.bookmarks;
    final switcher = bookmarks == null || part == ReaderPanelPart.pages
        ? null
        : ReaderPanelSwitch(part: part, onPick: contents.swap);
    final view = switch (part) {
      ReaderPanelPart.contents => ReaderContentsView(
        entries: contents.entries,
        current: contents.current,
        edit: contents.edit,
        switcher: switcher,
        keyboard: keyboard,
        onPick: contents.pick,
        onLeave: contents.leave,
        onClose: contents.close,
        foot: foot,
      ),
      ReaderPanelPart.bookmarks => ReaderBookmarksView(
        bookmarks: bookmarks!,
        switcher: switcher!,
        keyboard: keyboard,
        onPick: contents.pickBookmark,
        onLeave: contents.leave,
        onClose: contents.close,
        foot: foot,
      ),
      ReaderPanelPart.pages => ReaderPagesView(
        pages: contents.pages!,
        current: contents.page,
        // Beside the text the reader keeps the keys; over it the panel takes
        // them, for Esc.
        keyboard: keyboard && surface == ReaderPanelSurface.over,
        onPick: contents.pickPage,
        onLeave: contents.leave,
        onClose: contents.close,
        foot: foot,
      ),
    };
    final key = Key(
      part == ReaderPanelPart.pages ? 'reader-pages' : 'reader-contents',
    );
    return Theme(
      data: look,
      // The list scrolling is not the page scrolling.
      child: NotificationListener<ScrollNotification>(
        onNotification: (_) => true,
        child: switch (surface) {
          ReaderPanelSurface.island => KeyedSubtree(key: key, child: view),
          ReaderPanelSurface.flat || ReaderPanelSurface.over => Material(
            key: key,
            color: look.colorScheme.surfaceContainer,
            elevation: surface == ReaderPanelSurface.over ? 8 : 0,
            clipBehavior: surface == ReaderPanelSurface.over
                ? Clip.antiAlias
                : Clip.none,
            shape: surface == ReaderPanelSurface.over
                ? const RoundedRectangleBorder(
                    borderRadius: BorderRadiusDirectional.horizontal(
                      start: _corner,
                    ),
                  )
                : BorderDirectional(
                    start: BorderSide(color: look.colorScheme.outlineVariant),
                  ),
            child: view,
          ),
        },
      ),
    );
  }
}
