import 'dart:async';

import 'package:flutter/material.dart';
import 'package:niman/src/core/files.dart' show pathInLibrary;
import 'package:niman/src/frontmatter/note_kind.dart';
import 'package:niman/src/markdown/read_block.dart';
import 'package:niman/src/markdown/read_parser.dart';
import 'package:niman/src/markdown/render/block_view.dart';
import 'package:niman/src/markdown/render/fence_scope.dart';
import 'package:niman/src/markdown/render/markdown_theme.dart';
import 'package:niman/src/preview/math_cache.dart';
import 'package:niman/src/projects/overview_panels.dart';
import 'package:niman/src/ui/note_fences.dart';
import 'package:niman/src/ui/views/editor/view_editor.dart';

/// The project note's own text, whole, in the Overview's scroll (#1593): its
/// panels, those half as wide side by side where there is room (#1600).
///
/// It is a page at most: a text with a book in it belongs in the scenes.
final class OverviewText extends StatefulWidget {
  /// Draws the text of the note [host] holds, [text] with its frontmatter; in
  /// two columns when [wide].
  const new({
    required this.text,
    required this.host,
    required this.wide,
    super.key,
  });

  /// The full note text.
  final String text;

  /// The note's window: its links and its pictures.
  final NoteKindHost host;

  /// Whether there is room for two columns.
  final bool wide;

  @override
  State<OverviewText> createState() => _OverviewTextState();
}

final class _OverviewTextState extends State<OverviewText> {
  final ReadParser _parser = ReadParser();
  final MathCache _math = MathCache();
  late OverviewPanels _panels;
  late List<ReadBlock> _blocks;

  @override
  void initState() {
    super.initState();
    _read();
  }

  void _read() {
    _panels = OverviewPanels.of(widget.text);
    _blocks = _parser.ofText(_panels.body);
  }

  @override
  void didUpdateWidget(OverviewText old) {
    super.didUpdateWidget(old);
    if (old.text != widget.text) _read();
  }

  @override
  void dispose() {
    _math.dispose();
    super.dispose();
  }

  /// Opens the view whose fence opens on [line] of the body in its editor.
  void _editView(int line) => unawaited(_edit(line));

  Future<void> _edit(int line) async {
    final host = widget.host;
    final path = pathInLibrary(host.libraryRoot, host.notePath);
    bool isIt(OverviewPanel it) =>
        it.isView && it.start + it.fence!.open == line;
    final panel = _panels.panels.where(isIt).firstOrNull;
    if (panel == null || path == null) return;
    final made = await showViewEditor(
      context,
      sheets: host.projects!,
      notePath: path,
      source: panel.fence!.body,
    );
    if (made == null || !mounted) return;
    // The note may have been changed behind the editor: the block is looked for
    // again.
    final now = OverviewPanels.of(host.text);
    if (!now.panels.any((it) => it.text == panel.text)) return;
    var done = false;
    host.applyEdit(
      now.withPanels([
        for (final it in now.panels)
          if (!done && it.text == panel.text && (done = true))
            it.withSource(made)
          else
            it,
      ]),
    );
  }

  @override
  Widget build(BuildContext context) {
    final sheets = widget.host.projects;
    return FenceScope(
      builders: sheets == null
          ? const {}
          : noteFences(
              pathInLibrary(widget.host.libraryRoot, widget.host.notePath),
              tasks: sheets.tasks?.call(),
              sheets: sheets,
              features: sheets.state.session.librarySettings.features.value,
              onEditView: _editView,
            ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth;
          final rows = widget.wide
              ? OverviewPanels.rows(_panels.panels)
              : [
                  for (final panel in _panels.panels) [panel],
                ];
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final row in rows)
                if (widget.wide && row.first.half)
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      for (final side in [0, 1]) ...[
                        if (side == 1) const SizedBox(width: 16),
                        Expanded(
                          child: _column([
                            for (final (at, panel) in row.indexed)
                              if (at.isOdd == (side == 1)) panel,
                          ], (width - 16) / 2),
                        ),
                      ],
                    ],
                  )
                else
                  _column(row, width),
            ],
          );
        },
      ),
    );
  }

  Widget _column(List<OverviewPanel> panels, double width) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (final panel in panels)
        for (final block in _blocks)
          if (block.node.line >= panel.start &&
              block.node.line < panel.start + panel.text.split('\n').length)
            BlockView(
              read: block,
              theme: markdownThemeOf(context),
              mathCache: _math,
              availableWidth: width,
              embedResolver: widget.host.resolveEmbed,
              onTapLink: (_, href) {
                if (href != null && href.trim().isNotEmpty) {
                  widget.host.openLink(context, href);
                }
              },
              onTapWikiLink: (inner) =>
                  widget.host.openWikiLink(context, inner),
            ),
    ],
  );
}
