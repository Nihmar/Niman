/// A book's row, under it in the note pane (#280): how far it has been read
/// (#1275), its contents, how the books look, reading it aloud on Android
/// (#1276), annotating it (#284), a link to the place being read (#282),
/// full screen (#621) and, in a sheet, the rest.
///
/// The actions run in the order they are used while reading. A phone's row
/// is one line, a thumb high, with the progress between the contents and
/// full screen; a wider pane's names the book and carries more buttons.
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
import 'package:niman/src/ui/epub_progress_line.dart';
import 'package:niman/src/ui/file_tree_context.dart';
import 'package:niman/src/ui/place_link_button.dart';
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
    this.onEditLook,
    this.onContents,
    this.onConvert,
    this.here,
    this.onAnnotate,
    this.fullScreen = false,
    this.onFullScreen,
    this.progress,
    this.readsAloud = false,
    this.onReadAloud,
    super.key,
  });

  /// Below this width the row is a phone's: the book's name is left to the
  /// app bar, and the progress takes the room between the buttons. From it
  /// the row names the book and the progress sits beside the name.
  static const double inlineProgressWidth = 600;

  /// The book's absolute path.
  final String path;

  /// The OS seam behind the button to the system's application.
  final OsLauncher launcher;

  /// How the library writes links.
  final LinkType linkType;

  /// Opens the sheet that sets how the books look; a pointer's menu
  /// grows from the button's place, handed over.
  final ValueChanged<Rect?>? onEditLook;

  /// Opens the book's contents, from the button's place, as
  /// [onEditLook].
  final ValueChanged<Rect?>? onContents;

  /// Converts the book into notes (#1138); null while it is read, or
  /// where there is no library to convert it into.
  final VoidCallback? onConvert;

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
  final Widget Function({required EpubProgressShape shape})? progress;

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

  /// The phone's row: the contents, the progress, full screen, more.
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
            _fullScreen(),
            _more(narrow: true),
          ],
        ),
      ),
    ),
  );

  /// The wider pane's row: the name, the progress, then the actions by how
  /// often they are used.
  Widget _wide(BuildContext context) {
    final theme = Theme.of(context);
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        child: Row(
          children: [
            Expanded(
              child: Text(
                p.basename(path),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
            if (progress?.call(shape: EpubProgressShape.inline)
                case final progress?)
              // Before the name in its claim on the room, and shrunk to it
              // rather than pushing the actions off the row.
              Flexible(flex: 2, child: progress),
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
            IconButton(
              key: const Key('annotate-button'),
              tooltip: AppStrings.annotateAction,
              icon: const Icon(Icons.edit_note),
              visualDensity: VisualDensity.compact,
              onPressed: onAnnotate,
            ),
            PlaceLinkButton(here: here, linkType: linkType),
            _fullScreen(density: VisualDensity.compact),
            _more(narrow: false, density: VisualDensity.compact),
          ],
        ),
      ),
    );
  }

  Widget _contents({VisualDensity? density}) => Builder(
    builder: (context) => IconButton(
      key: const Key('epub-contents-button'),
      tooltip: AppStrings.outlineTooltip,
      icon: const Icon(Icons.toc),
      visualDensity: density,
      onPressed: switch (onContents) {
        final open? => () => open(menuAnchorOf(context)),
        null => null,
      },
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
          if (readsAloud) EpubBookAction.readAloud,
          EpubBookAction.annotate,
          EpubBookAction.look,
          EpubBookAction.copyLink,
        ],
        EpubBookAction.convert,
        if (supportsOpenInDefaultApp) EpubBookAction.openOutside,
      },
      enabled: {
        if (onReadAloud != null) EpubBookAction.readAloud,
        if (onAnnotate != null) EpubBookAction.annotate,
        if (onEditLook != null) EpubBookAction.look,
        if (here != null) EpubBookAction.copyLink,
        if (onConvert != null) EpubBookAction.convert,
        EpubBookAction.openOutside,
      },
      anchor: anchor,
    );
    if (action == null || !context.mounted) return;
    switch (action) {
      case EpubBookAction.readAloud:
        onReadAloud?.call();
      case EpubBookAction.annotate:
        onAnnotate?.call();
      case EpubBookAction.look:
        onEditLook?.call(anchor);
      case EpubBookAction.copyLink:
        final at = here?.call();
        if (at != null) unawaited(copyPlaceLink(context, at, linkType));
      case EpubBookAction.convert:
        onConvert?.call();
      case EpubBookAction.openOutside:
        unawaited(openOutside(context, path: path, launcher: launcher));
    }
  }
}
