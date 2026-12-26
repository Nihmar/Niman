/// A book's row, under it in the note pane (#280): how far it has been read
/// (#1275), finding words in it (#1498), its contents, how the books look,
/// reading it aloud on Android (#1276), a bookmark (#1573), annotating it
/// (#284), a link to the place being read (#282), full screen (#621) and, in a
/// sheet, the rest.
///
/// The actions run in the order they are used while reading. A phone's row
/// is one line, a thumb high, with the progress between the contents and
/// the bookmark. A wider pane's is three zones: the book's title over how far
/// it has been read, the progress track across the room left, and the
/// buttons at the end, in three groups — reading, marking, the screen.
/// What the row has no room for is in the book sheet (`epub_book_sheet.dart`)
/// from its "more" button: converting the book into notes (#1138), and on
/// the platforms that have one, the system's application.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:niman/src/core/settings/library_settings.dart' show LinkType;
import 'package:niman/src/ui/action_sheet.dart';
import 'package:niman/src/ui/attachment_bar.dart';
import 'package:niman/src/ui/epub_book_sheet.dart';
import 'package:niman/src/ui/epub_bookmark_button.dart';
import 'package:niman/src/ui/epub_bookmarks.dart';
import 'package:niman/src/ui/epub_edit/epub_edit_host.dart';
import 'package:niman/src/ui/epub_progress_line.dart';
import 'package:niman/src/ui/file_tree_context.dart';
import 'package:niman/src/ui/place_link_button.dart';
import 'package:niman/src/ui/reader_contents/reader_contents_pane.dart';
import 'package:niman/src/ui/reader_incognito.dart';
import 'package:niman/src/ui/row_group_divider.dart';
import 'package:niman/src/ui/shelf/rewrite/open_book_rewrite.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:path/path.dart' as p;

/// The row of the book at [path].
///
/// Every button keeps its place while the book is read, and when it has
/// no contents: a null callback disables it, so the row does not move
/// under a thumb.
final class EpubBar extends StatelessWidget {
  /// The row of the book at [path], an absolute path.
  const new({
    required this.path,
    required this.launcher,
    required this.linkType,
    this.title,
    this.onEditLook,
    this.onFind,
    this.onContents,
    this.onConvert,
    this.edit,
    this.rewrite,
    this.onGather,
    this.bookmarks,
    this.here,
    this.onAnnotate,
    this.fullScreen = false,
    this.onFullScreen,
    this.progress,
    this.incognito,
    this.readsAloud = false,
    this.onReadAloud,
    super.key,
  });

  /// Below this width the row is a phone's: the book's name is left to the
  /// app bar, and the progress takes the room between the buttons. From it
  /// the row names the book over the progress, its track across the row.
  /// Its nine buttons leave the name and the track their least at this width.
  static const double inlineProgressWidth = 640;

  /// The height of a wider pane's row: the name over the label.
  static const double wideHeight = 56;

  /// What the row covers at [context] while it floats over the book: its
  /// height, over the room the system keeps at the bottom.
  static double footOf(BuildContext context) =>
      wideHeight + MediaQuery.paddingOf(context).bottom;

  /// The room between the progress and the buttons on a wider pane.
  static const double wideGap = 24;

  /// The book's absolute path.
  final String path;

  /// The book's title, as it gives it; null names it by its file.
  final String? title;

  /// The OS seam behind the button to the system's application.
  final OsLauncher launcher;

  /// How the library writes links.
  final LinkType linkType;

  /// Opens the sheet that sets how the books look; a pointer's menu
  /// grows from the button's place, handed over.
  final ValueChanged<Rect?>? onEditLook;

  /// Opens the find bar over the book (#1498); null while it is read.
  final VoidCallback? onFind;

  /// Shows the book's contents, or puts them away; null while it has none.
  final VoidCallback? onContents;

  /// Converts the book into notes (#1138); null while it is read, or
  /// where there is no library to convert it into.
  final VoidCallback? onConvert;

  /// Edits the book's text (#1535): what it does, or why it cannot — it is
  /// listed greyed with the reason; null leaves it out.
  final EpubEditCommand? edit;

  /// Edits the book's details or sets its cover (#1538): what it does, or why
  /// it cannot, as [edit]; null leaves both out.
  final BookRewriteCommand? rewrite;

  /// Gathers the book's highlights and annotations (#1474); null while it is
  /// read, or outside a library.
  final VoidCallback? onGather;

  /// The book's bookmarks, for the button that puts one; null leaves it out,
  /// in a library that does not annotate.
  final EpubBookmarks? bookmarks;

  /// The place being read, for the link to it.
  final PlaceToLink? Function()? here;

  /// Annotates the paragraph being read.
  final VoidCallback? onAnnotate;

  /// Whether the book is read in full screen.
  final bool fullScreen;

  /// Enters full screen, or leaves it.
  final VoidCallback? onFullScreen;

  /// The book's progress line in the shape the row has room for; null
  /// while the book is read, or when it has no text.
  final EpubProgressBuilder? progress;

  /// The book's incognito, for its sheet to turn on and off; null leaves it
  /// out.
  final ReaderIncognito? incognito;

  /// Whether the platform reads books aloud (#1276): Android, for now; the
  /// verb is not offered elsewhere.
  final bool readsAloud;

  /// Reads the book aloud from the paragraph at the top of the view; null
  /// while it is read.
  final VoidCallback? onReadAloud;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) =>
        box.maxWidth < inlineProgressWidth ? _narrow(context) : _wide(context),
  );

  /// The phone's row: the contents, the progress, the bookmark, full screen,
  /// more.
  Widget _narrow(BuildContext context) => SafeArea(
    top: false,
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: SizedBox(
        height: kMinInteractiveDimension,
        child: Row(
          children: [
            _contents(),
            Expanded(
              child:
                  progress?.call(shape: EpubProgressShape.compact) ??
                  const SizedBox.shrink(),
            ),
            if (bookmarks case final bookmarks?)
              EpubBookmarkButton(bookmarks: bookmarks),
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
    final name = title ?? p.basenameWithoutExtension(path);
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: SizedBox(
          height: wideHeight,
          child: Row(
            children: [
              Expanded(
                child:
                    progress?.call(
                      shape: EpubProgressShape.inline,
                      heading: name,
                    ) ??
                    _heading(context, name),
              ),
              const SizedBox(width: wideGap),
              _find(density: VisualDensity.compact),
              _contents(density: VisualDensity.compact),
              Builder(
                builder: (context) => IconButton(
                  key: const Key('epub-look-button'),
                  tooltip: AppStrings.epubLookTitle,
                  icon: const Icon(Icons.format_size),
                  visualDensity: VisualDensity.compact,
                  onPressed: switch (onEditLook) {
                    final edit? => () => edit(menuAnchorOf(context)),
                    null => null,
                  },
                ),
              ),
              if (readsAloud)
                IconButton(
                  key: const Key('read-aloud-button'),
                  tooltip: AppStrings.readAloud,
                  icon: const Icon(Icons.record_voice_over_outlined),
                  visualDensity: VisualDensity.compact,
                  onPressed: onReadAloud,
                ),
              const RowGroupDivider(),
              if (bookmarks case final bookmarks?)
                EpubBookmarkButton(
                  bookmarks: bookmarks,
                  density: VisualDensity.compact,
                ),
              IconButton(
                key: const Key('annotate-button'),
                tooltip: AppStrings.annotateAction,
                icon: const Icon(Icons.edit_note),
                visualDensity: VisualDensity.compact,
                onPressed: onAnnotate,
              ),
              PlaceLinkButton(here: here, linkType: linkType),
              const RowGroupDivider(),
              _fullScreen(density: VisualDensity.compact),
              _more(narrow: false, density: VisualDensity.compact),
            ],
          ),
        ),
      ),
    );
  }

  /// The book's name alone, where the progress line would carry it: while
  /// the book is read, or when it has no text.
  Widget _heading(BuildContext context, String name) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Align(
        alignment: AlignmentDirectional.centerStart,
        child: Text(
          name,
          key: const Key('epub-bar-heading'),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.labelLarge?.copyWith(
            color: theme.colorScheme.onSurface,
          ),
        ),
      ),
    );
  }

  Widget _find({VisualDensity? density}) => IconButton(
    key: const Key('epub-find-button'),
    tooltip: AppStrings.editorFindHint,
    icon: const Icon(Icons.search),
    visualDensity: density,
    onPressed: onFind,
  );

  Widget _contents({VisualDensity? density}) => Builder(
    builder: (context) => IconButton(
      key: const Key('epub-contents-button'),
      tooltip: AppStrings.outlineTooltip,
      isSelected: ReaderContentsScope.shownOf(context),
      icon: const Icon(Icons.toc),
      visualDensity: density,
      onPressed: onContents,
    ),
  );

  Widget _fullScreen({VisualDensity? density}) => IconButton(
    key: const Key('epub-full-screen-button'),
    tooltip: AppStrings.fullScreen,
    isSelected: fullScreen,
    icon: const Icon(Icons.fullscreen),
    selectedIcon: const Icon(Icons.fullscreen_exit),
    visualDensity: density,
    onPressed: onFullScreen,
  );

  /// The button to the book sheet: everything the row does not carry.
  Widget _more({required bool narrow, VisualDensity? density}) => Builder(
    builder: (context) => IconButton(
      key: const Key('epub-more-button'),
      tooltip: AppStrings.epubMoreTooltip,
      icon: const Icon(Icons.more_horiz),
      visualDensity: density,
      onPressed: () => unawaited(_openSheet(context, narrow: narrow)),
    ),
  );

  Future<void> _openSheet(BuildContext context, {required bool narrow}) async {
    final anchor = menuAnchorOf(context);
    final action = await showEpubBookSheet(
      context,
      path: path,
      listed: {
        if (narrow) ...[
          EpubBookAction.find,
          if (readsAloud) EpubBookAction.readAloud,
          EpubBookAction.annotate,
          EpubBookAction.look,
          EpubBookAction.copyLink,
        ],
        if (incognito case final mode?)
          if (mode.on)
            EpubBookAction.incognitoOff
          else
            EpubBookAction.incognito,
        EpubBookAction.gather,
        EpubBookAction.convert,
        if (edit != null) EpubBookAction.edit,
        if (rewrite != null) ...[EpubBookAction.details, EpubBookAction.cover],
        if (supportsOpenInDefaultApp) EpubBookAction.openOutside,
      },
      enabled: {
        if (onFind != null) EpubBookAction.find,
        if (onReadAloud != null) EpubBookAction.readAloud,
        if (onAnnotate != null) EpubBookAction.annotate,
        if (onEditLook != null) EpubBookAction.look,
        if (here != null) EpubBookAction.copyLink,
        if (incognito?.offered ?? false) ...[
          EpubBookAction.incognito,
          EpubBookAction.incognitoOff,
        ],
        if (onGather != null) EpubBookAction.gather,
        if (onConvert != null) EpubBookAction.convert,
        if (edit?.run != null) EpubBookAction.edit,
        if (rewrite?.run != null) ...[
          EpubBookAction.details,
          EpubBookAction.cover,
        ],
        EpubBookAction.openOutside,
      },
      reasons: {
        EpubBookAction.edit: ?edit?.reason,
        EpubBookAction.details: ?rewrite?.reason,
        EpubBookAction.cover: ?rewrite?.reason,
      },
      anchor: anchor,
    );
    if (action == null || !context.mounted) return;
    switch (action) {
      case EpubBookAction.find:
        onFind?.call();
      case EpubBookAction.readAloud:
        onReadAloud?.call();
      case EpubBookAction.annotate:
        onAnnotate?.call();
      case EpubBookAction.look:
        onEditLook?.call(anchor);
      case EpubBookAction.copyLink:
        final at = here?.call();
        if (at != null) unawaited(copyPlaceLink(context, at, linkType));
      case EpubBookAction.incognito || EpubBookAction.incognitoOff:
        unawaited(incognito?.toggle(context));
      case EpubBookAction.gather:
        onGather?.call();
      case EpubBookAction.convert:
        onConvert?.call();
      case EpubBookAction.edit:
        edit?.run?.call();
      case EpubBookAction.details:
        rewrite?.run?.call(BookRewrite.details);
      case EpubBookAction.cover:
        rewrite?.run?.call(BookRewrite.cover);
      case EpubBookAction.openOutside:
        unawaited(openOutside(context, path: path, launcher: launcher));
    }
  }
}
