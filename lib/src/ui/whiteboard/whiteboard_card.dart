/// One card of a whiteboard surface (#1609): a text, note, picture, link or
/// group drawn at its place, by how near the view is.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:niman/src/links/note_preview_text.dart';
import 'package:niman/src/markdown/render/embed_view.dart';
import 'package:niman/src/ui/file_icon.dart';
import 'package:niman/src/ui/note_services.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_card_file.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_card_header.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_card_sources.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_colors.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_file_body.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_group_view.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_markdown.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_missing_card.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_open.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_picture.dart';
import 'package:niman/src/whiteboard/whiteboard_document.dart';
import 'package:niman/src/whiteboard/whiteboard_note_content.dart';
import 'package:niman/src/whiteboard/whiteboard_outline.dart';

/// How much of a card the zoom shows.
enum WhiteboardCardDetail {
  /// The whole content: text, a note's first lines, a picture.
  full,

  /// Its title alone, while the view is far or text is still to be laid out.
  title,

  /// A patch of colour only, when the surface is far away.
  patch,
}

/// A card of the surface, laid out at its own size and scaled by the surface.
final class WhiteboardCardView extends StatelessWidget {
  /// The card of [node], shown at [detail].
  const new({
    required this.node,
    required this.detail,
    required this.onOpen,
    this.root,
    this.services = const NoteServices(),
    this.preview,
    this.selected = false,
    this.onLookFor,
    this.sources,
    this.zoom = 1,
    super.key,
  });

  /// The node this card draws.
  final WhiteboardNode node;

  /// How much of it to draw.
  final WhiteboardCardDetail detail;

  /// Tapped: opens a note's card, or selects a card.
  final VoidCallback onOpen;

  /// The library's absolute root.
  final String? root;

  /// What the library lends: links, previews, opening a note.
  final NoteServices services;

  /// The note's first lines, where the card has no [sources] to ask.
  final Future<NotePreviewText?>? preview;

  /// Whether the card is selected: the links of its text are then followed,
  /// where a tap on a card that is not selects it.
  final bool selected;

  /// Asked to look for the card's file, which the library does not have.
  final VoidCallback? onLookFor;

  /// Where the cards of the surface find their files; without, a file is
  /// taken to be where it is written, and no picture is drawn.
  final WhiteboardCardSources? sources;

  /// How much the surface scales the card: a picture is decoded for it.
  final double zoom;

  @override
  Widget build(BuildContext context) {
    if (node.isGroup) {
      return WhiteboardGroupView(
        node: node,
        showsName: detail != WhiteboardCardDetail.patch,
        selected: selected,
        onTap: onOpen,
        sources: sources,
        zoom: zoom,
      );
    }
    if (!node.isFile || detail == WhiteboardCardDetail.patch) {
      return _card(context, null);
    }
    final files = sources;
    if (files != null) {
      return ValueListenableBuilder<WhiteboardCardFile>(
        valueListenable: files.fileOf(
          node.file ?? '',
          subpath: node.subpath,
          content: detail == WhiteboardCardDetail.full,
        ),
        builder: (context, file, _) => _card(context, file),
      );
    }
    return FutureBuilder<NotePreviewText?>(
      future: preview,
      builder: (context, read) => _card(
        context,
        WhiteboardCardFile.found(
          node.file ?? '',
          note: switch (read.data) {
            final text? => WhiteboardNoteContent.of(
              text.text,
              path: node.file ?? '',
            ),
            null => null,
          },
        ),
      ),
    );
  }

  Widget _card(BuildContext context, WhiteboardCardFile? file) {
    final scheme = Theme.of(context).colorScheme;
    final tint = whiteboardColor(node.color);
    final border = selected
        ? scheme.primary
        : tint?.withValues(alpha: 0.75) ?? scheme.outlineVariant;
    final missing = file?.missing ?? false;
    final picture = file == null ? null : _picture(file);
    return Material(
      key: Key('whiteboard-card-${node.id}'),
      color: tint == null
          ? scheme.surfaceContainerHighest
          : Color.alphaBlend(tint.withValues(alpha: 0.22), scheme.surface),
      elevation: missing
          ? 0
          : selected
          ? 3
          : 1,
      surfaceTintColor: Colors.transparent,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: missing
            ? BorderSide.none
            : BorderSide(color: border, width: selected ? 2 : 1),
      ),
      child: InkWell(
        onTap: onOpen,
        child: missing
            ? WhiteboardMissingCard(
                id: node.id,
                written: node.file ?? '',
                border: selected ? scheme.primary : scheme.error,
                full: detail == WhiteboardCardDetail.full,
                onLookFor: onLookFor,
              )
            : picture ??
                  Padding(
                    padding: const EdgeInsets.all(10),
                    child: switch (detail) {
                      WhiteboardCardDetail.patch => const SizedBox.expand(),
                      WhiteboardCardDetail.title => _title(file, tint),
                      WhiteboardCardDetail.full => _full(context, file, tint),
                    },
                  ),
      ),
    );
  }

  /// The card of a picture is the picture, near or far.
  Widget? _picture(WhiteboardCardFile file) {
    final path = file.path;
    if (path == null || !EmbedView.imageExtensions.hasMatch(path)) return null;
    final absolute = sources?.absolute(path);
    if (absolute == null) return null;
    return WhiteboardPicture(
      path: absolute,
      zoom: zoom,
      label: whiteboardFileName(path),
      placeholder: Padding(
        padding: const EdgeInsets.all(10),
        child: WhiteboardFileBody(written: path, file: file),
      ),
    );
  }

  Widget _title(WhiteboardCardFile? file, Color? tint) {
    final title = switch (file?.note?.title) {
      final title? => title,
      null when node.isLink => _pageTitle,
      null => whiteboardNodeName(node),
    };
    if (title.isEmpty) return const SizedBox.expand();
    return Align(
      alignment: AlignmentDirectional.topStart,
      child: node.isText
          ? _TextTitle(title)
          : WhiteboardCardHeader(
              icon: node.isLink
                  ? Icons.public_outlined
                  : fileIconFor(file?.path ?? node.file ?? ''),
              iconColor: tint,
              title: title,
              maxLines: 2,
            ),
    );
  }

  Widget _full(BuildContext context, WhiteboardCardFile? file, Color? tint) {
    if (node.isText) return _text(context);
    if (node.isLink) return _page(context, tint);
    if (file == null) return const SizedBox.expand();
    return WhiteboardFileBody(
      written: node.file ?? '',
      file: file,
      sources: sources,
      tint: tint,
    );
  }

  Widget _text(BuildContext context) {
    final files = sources;
    final follows = selected && files != null;
    return WhiteboardMarkdown(
      text: node.text ?? '',
      mathCache: files?.mathCache,
      embedResolver: files?.embedOf,
      onLink: follows
          ? (href) => unawaited(
              openWhiteboardHref(
                context,
                href,
                sources: files,
                services: services,
              ),
            )
          : null,
      onWikiLink: follows
          ? (inner) => unawaited(
              openWhiteboardWikiLink(
                context,
                inner,
                sources: files,
                services: services,
              ),
            )
          : null,
    );
  }

  /// What a page is called: the title the file has for it, else its host.
  /// Nothing is downloaded to find one.
  String get _pageTitle => switch (node.extra['title']) {
    final String title when title.trim().isNotEmpty => title.trim(),
    _ => whiteboardHostOf(node.url ?? ''),
  };

  Widget _page(BuildContext context, Color? tint) {
    final theme = Theme.of(context);
    return SingleChildScrollView(
      // Cut at the end of the card, however small, rather than scrolled.
      physics: const NeverScrollableScrollPhysics(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          WhiteboardCardHeader(
            icon: Icons.public_outlined,
            iconColor: tint,
            title: _pageTitle,
          ),
          const SizedBox(height: 6),
          Text(
            node.url ?? '',
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            textDirection: TextDirection.ltr,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

final class _TextTitle extends StatelessWidget {
  const new(this.title);

  final String title;

  @override
  Widget build(BuildContext context) => Text(
    title,
    maxLines: 2,
    overflow: TextOverflow.ellipsis,
    style: Theme.of(context).textTheme.titleSmall
        ?.copyWith(fontWeight: FontWeight.w600),
  );
}
