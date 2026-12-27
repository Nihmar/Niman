/// A comic's row, under it in the note pane (#1420): its pages, how far it
/// has been read, how comics look and read, a link to the page being read,
/// full screen and, in a sheet, the rest.
///
/// A phone's row is one line, a thumb high, with the progress between the
/// pages and full screen. A wider pane's is a book's (`epub_bar.dart`): the
/// comic's name over the page, the track across the room left, and the
/// buttons at the end in groups. Both have the bookmark (#1574). What the row
/// has no room for is in the
/// comic sheet (`comic_more_sheet.dart`) from its "more" button.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:niman/src/core/settings/library_settings.dart' show LinkType;
import 'package:niman/src/ui/action_sheet.dart';
import 'package:niman/src/ui/attachment_bar.dart';
import 'package:niman/src/ui/bookmark_button.dart';
import 'package:niman/src/ui/comic_more_sheet.dart';
import 'package:niman/src/ui/epub_bar.dart';
import 'package:niman/src/ui/epub_progress_line.dart'
    show EpubProgressBuilder, EpubProgressShape;
import 'package:niman/src/ui/file_bookmarks.dart';
import 'package:niman/src/ui/file_tree_context.dart';
import 'package:niman/src/ui/place_link_button.dart';
import 'package:niman/src/ui/reader_contents/reader_contents.dart';
import 'package:niman/src/ui/reader_contents/reader_contents_pane.dart';
import 'package:niman/src/ui/reader_incognito.dart';
import 'package:niman/src/ui/row_group_divider.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:path/path.dart' as p;

/// The row of the comic at [path], or of a comic [name]d that is no file.
///
/// Every button keeps its place while the comic is read, and while it is
/// opened: a null callback disables it, so the row does not move under a
/// thumb.
final class ComicBar extends StatelessWidget {
  /// The row of the comic at [path], an absolute path; or, with no file, of
  /// the comic called [name]: nothing is left to hand to the system's
  /// application.
  const new({
    required this.launcher,
    required this.linkType,
    this.path,
    this.name,
    this.onEditLook,
    this.onPages,
    this.bookmarks,
    this.onBookmarks,
    this.onAnnotate,
    this.onRecognize,
    this.here,
    this.fullScreen = false,
    this.onFullScreen,
    this.progress,
    this.incognito,
    super.key,
  }) : assert(path != null || name != null, 'a comic has a path or a name');

  /// Below this width the row is a phone's: the comic's name is left to the
  /// app bar, and the progress takes the room between the buttons. From it
  /// the row names the comic over the progress, its track across the row. Its
  /// nine buttons leave the name and the track their least at this width.
  static const double inlineProgressWidth = EpubBar.inlineProgressWidth;

  /// The comic's absolute path; null for a comic that is no file.
  final String? path;

  /// What the comic is called, where it is not its file's name.
  final String? name;

  String get _heading => name ?? p.basenameWithoutExtension(path!);

  /// Whether there is a file to hand to the system's application.
  bool get _opensOutside => path != null && supportsOpenInDefaultApp;

  /// The OS seam behind the button to the system's application.
  final OsLauncher launcher;

  /// How the library writes links.
  final LinkType linkType;

  /// Opens the sheet that sets how the comics look; a pointer's menu grows
  /// from the button's place, handed over. Null leaves the button on the
  /// row, disabled.
  final ValueChanged<Rect?>? onEditLook;

  /// Shows the grid of the comic's pages, or puts it away, from the button's
  /// place; null while the comic is opened.
  final ValueChanged<Rect?>? onPages;

  /// The comic's bookmarks, for the button that puts one; null leaves it out,
  /// in a library that does not annotate.
  final FileBookmarks? bookmarks;

  /// Shows the list of the bookmarks, or puts it away; null while there is
  /// none to show.
  final VoidCallback? onBookmarks;

  /// Annotates the page being read (#1420); with a pair on screen it asks
  /// which, from a menu at the button's place, handed over. Null leaves the
  /// button on the row, disabled: a comic outside a library has no note to
  /// annotate in.
  final ValueChanged<Rect?>? onAnnotate;

  /// Reads the text of the page being read (#1479), asking which of a pair
  /// from a menu at the button's place, handed over. Null where text
  /// recognition is not offered, and the button is left out.
  final ValueChanged<Rect?>? onRecognize;

  /// The place being read, for the link to it.
  final PlaceToLink? Function()? here;

  /// Whether the comic is read in full screen.
  final bool fullScreen;

  /// Enters full screen, or leaves it.
  final VoidCallback? onFullScreen;

  /// The comic's progress line in the shape the row has room for; null while
  /// the comic is opened.
  final EpubProgressBuilder? progress;

  /// The comic's incognito, for its sheet to turn on and off; null leaves it
  /// out.
  final ReaderIncognito? incognito;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) =>
        box.maxWidth < inlineProgressWidth ? _narrow(context) : _wide(context),
  );

  /// The phone's row: the pages, the progress, full screen, more.
  Widget _narrow(BuildContext context) => SafeArea(
    top: false,
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: SizedBox(
        height: kMinInteractiveDimension,
        child: Row(
          children: [
            _pages(),
            Expanded(
              child:
                  progress?.call(shape: EpubProgressShape.compact) ??
                  const SizedBox.shrink(),
            ),
            if (bookmarks case final bookmarks?)
              BookmarkButton(bookmarks: bookmarks),
            _fullScreen(),
            _more(narrow: true),
          ],
        ),
      ),
    ),
  );

  /// The wider pane's row: the name over the progress, its track across the
  /// room left, then the actions by how often they are used, in groups.
  Widget _wide(BuildContext context) {
    final name = _heading;
    final theme = Theme.of(context);
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: SizedBox(
          height: EpubBar.wideHeight,
          child: Row(
            children: [
              Expanded(
                child:
                    progress?.call(
                      shape: EpubProgressShape.inline,
                      heading: name,
                    ) ??
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      child: Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: Text(
                          name,
                          key: const Key('comic-bar-heading'),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.labelLarge?.copyWith(
                            color: theme.colorScheme.onSurface,
                          ),
                        ),
                      ),
                    ),
              ),
              const SizedBox(width: EpubBar.wideGap),
              _pages(density: VisualDensity.compact),
              if (bookmarks != null) _bookmarksList(),
              Builder(
                builder: (context) => IconButton(
                  key: const Key('comic-look-button'),
                  tooltip: AppStrings.comicLookTitle,
                  icon: const Icon(Icons.tune),
                  visualDensity: VisualDensity.compact,
                  onPressed: switch (onEditLook) {
                    final edit? => () => edit(menuAnchorOf(context)),
                    null => null,
                  },
                ),
              ),
              const RowGroupDivider(),
              if (bookmarks case final bookmarks?)
                BookmarkButton(
                  bookmarks: bookmarks,
                  density: VisualDensity.compact,
                ),
              Builder(
                builder: (context) => IconButton(
                  key: const Key('comic-annotate-button'),
                  tooltip: AppStrings.annotateAction,
                  icon: const Icon(Icons.edit_note),
                  visualDensity: VisualDensity.compact,
                  onPressed: switch (onAnnotate) {
                    final annotate? => () => annotate(menuAnchorOf(context)),
                    null => null,
                  },
                ),
              ),
              if (onRecognize != null)
                _recognize(density: VisualDensity.compact),
              PlaceLinkButton(here: here, linkType: linkType),
              const RowGroupDivider(),
              _fullScreen(density: VisualDensity.compact),
              if (_opensOutside || incognito != null)
                _more(narrow: false, density: VisualDensity.compact),
            ],
          ),
        ),
      ),
    );
  }

  Widget _recognize({VisualDensity? density}) => Builder(
    builder: (context) => IconButton(
      key: const Key('comic-recognize-button'),
      tooltip: AppStrings.ocrRecognizeAction,
      icon: const Icon(Icons.document_scanner_outlined),
      visualDensity: density,
      onPressed: () => onRecognize?.call(menuAnchorOf(context)),
    ),
  );

  Widget _pages({VisualDensity? density}) => Builder(
    builder: (context) => IconButton(
      key: const Key('comic-pages-button'),
      tooltip: AppStrings.ocrPagesTitle,
      icon: const Icon(Icons.grid_view_outlined),
      selectedIcon: const Icon(Icons.grid_view),
      isSelected: ReaderContentsScope.partOf(context) == ReaderPanelPart.pages,
      visualDensity: density,
      onPressed: switch (onPages) {
        final open? => () => open(menuAnchorOf(context)),
        null => null,
      },
    ),
  );

  /// A comic has no contents, so its bookmarks have a button of their own.
  Widget _bookmarksList() => Builder(
    builder: (context) => IconButton(
      key: const Key('comic-bookmarks-button'),
      tooltip: AppStrings.bookmarks,
      icon: const Icon(Icons.bookmarks_outlined),
      selectedIcon: const Icon(Icons.bookmarks),
      isSelected:
          ReaderContentsScope.partOf(context) == ReaderPanelPart.bookmarks,
      visualDensity: VisualDensity.compact,
      onPressed: onBookmarks,
    ),
  );

  Widget _fullScreen({VisualDensity? density}) => IconButton(
    key: const Key('comic-full-screen-button'),
    tooltip: AppStrings.fullScreen,
    isSelected: fullScreen,
    icon: const Icon(Icons.fullscreen),
    selectedIcon: const Icon(Icons.fullscreen_exit),
    visualDensity: density,
    onPressed: onFullScreen,
  );

  /// The button to the comic sheet: everything the row does not carry.
  Widget _more({required bool narrow, VisualDensity? density}) => Builder(
    builder: (context) => IconButton(
      key: const Key('comic-more-button'),
      tooltip: AppStrings.comicMoreTooltip,
      icon: const Icon(Icons.more_horiz),
      visualDensity: density,
      onPressed: () => unawaited(_openSheet(context, narrow: narrow)),
    ),
  );

  Future<void> _openSheet(BuildContext context, {required bool narrow}) async {
    final anchor = menuAnchorOf(context);
    final action = await showComicSheet(
      context,
      name: name ?? p.basename(path!),
      listed: {
        if (narrow) ...[
          if (bookmarks != null) ComicAction.bookmarks,
          ComicAction.annotate,
          if (onRecognize != null) ComicAction.recognize,
          ComicAction.look,
          ComicAction.copyLink,
        ],
        if (incognito case final mode?)
          if (mode.on) ComicAction.incognitoOff else ComicAction.incognito,
        if (_opensOutside) ComicAction.openOutside,
      },
      enabled: {
        if (onBookmarks != null) ComicAction.bookmarks,
        if (onAnnotate != null) ComicAction.annotate,
        if (onRecognize != null) ComicAction.recognize,
        if (onEditLook != null) ComicAction.look,
        if (here != null) ComicAction.copyLink,
        if (incognito?.offered ?? false) ...[
          ComicAction.incognito,
          ComicAction.incognitoOff,
        ],
        ComicAction.openOutside,
      },
      anchor: anchor,
    );
    if (action == null || !context.mounted) return;
    switch (action) {
      case ComicAction.bookmarks:
        onBookmarks?.call();
      case ComicAction.annotate:
        onAnnotate?.call(anchor);
      case ComicAction.recognize:
        onRecognize?.call(anchor);
      case ComicAction.look:
        onEditLook?.call(anchor);
      case ComicAction.copyLink:
        final at = here?.call();
        if (at != null) unawaited(copyPlaceLink(context, at, linkType));
      case ComicAction.incognito || ComicAction.incognitoOff:
        unawaited(incognito?.toggle(context));
      case ComicAction.openOutside:
        final file = path;
        if (file != null) {
          unawaited(openOutside(context, path: file, launcher: launcher));
        }
    }
  }
}
