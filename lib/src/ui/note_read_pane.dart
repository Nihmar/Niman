import 'dart:async';

import 'package:flutter/material.dart';
import 'package:niman/src/core/text_scale.dart';
import 'package:niman/src/links/parser.dart';
import 'package:niman/src/markdown/render/diagram_edit_scope.dart';
import 'package:niman/src/markdown/render/diagram_save_scope.dart';
import 'package:niman/src/markdown/render/fence_scope.dart';
import 'package:niman/src/markdown/render/markdown_read_view.dart';
import 'package:niman/src/ui/note_headed.dart';
import 'package:niman/src/ui/note_links.dart';
import 'package:niman/src/ui/note_live_frame.dart';
import 'package:niman/src/ui/note_view_parts.dart';

/// The read pane with the frontmatter fields panel over it (#157), or the
/// pane alone when the note has no block to show.
final class NoteReadPane extends StatelessWidget {
  /// The read pane of the note [parts] hold.
  const new({required this.parts, super.key});

  /// The note view's collaborators.
  final NoteViewParts parts;

  @override
  Widget build(BuildContext context) => NoteHeaded(
    note: parts.view.path,
    head: parts.frontmatter.head(parts.view.options.noteColumn),
    scroll: parts.previewScroll,
    builder: (context, headExtent) =>
        NoteLiveFrame(live: parts.live, child: _read(context, headExtent)),
  );

  /// The preview, at the *note* text size rather than the interface one
  /// (T-M6-12).
  ///
  /// The app root put the interface scale on every MediaQuery below it;
  /// here it is replaced, so the same note reads the same size whichever
  /// pane shows it.
  ///
  /// The unified surface's read mode: one engine, the same theme as the editor
  /// (docs/records/unified-surface.md).
  Widget _read(BuildContext context, double headExtent) => DiagramEditScope(
    onEdit: parts.diagramEdit.requestFromRead,
    child: DiagramSaveScope(
      onSave: parts.diagramSave.offered
          ? parts.diagramSave.requestFromRead
          : null,
      child: FenceScope(
        builders: parts.viewEdit.fences(read: true),
        child: MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: noteTextScalerOf(context)),
          child: ListenableBuilder(
            listenable: parts.readAloud,
            builder: (context, _) =>
                parts.readAloud.around(_view(context, headExtent)),
          ),
        ),
      ),
    ),
  );

  Widget _view(BuildContext context, double headExtent) => MarkdownReadView(
    key: parts.readViewKey,
    marks: parts.readAloud.marks,
    buffer: parts.readSnapshot.buffer,
    parser: parts.unifiedParser,
    mathCache: parts.mathCache,
    controller: parts.previewScroll,
    headExtent: headExtent,
    onTapLink: (text, href) =>
        unawaited(openHref(context, href ?? '', parts.links.targets())),
    onTapWikiLink: (inner) => unawaited(
      // The same rule the parser and the preview use, so a wikilink
      // means one thing however it is drawn. `inner` is the `[[…]]`
      // content, and `parseWikiRef` reads it (#477 needs the target it
      // names).
      openWiki(context, parseWikiRef(inner), parts.links.targets()),
    ),
    embedResolver: parts.links.resolveEmbed,
    deadLinks: parts.deadLinks,
    linkPreview: parts.preview.hooks(context),
    column: parts.view.options.noteColumn,
    knownScan: parts.editorScanOf,
    sharedScan: parts.editorScanLater,
    onToggleTask: parts.readTasks.toggle,
  );
}
