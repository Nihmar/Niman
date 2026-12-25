import 'package:flutter/material.dart';
import 'package:niman/src/core/files.dart' show pathInLibrary;
import 'package:niman/src/frontmatter/note_kind.dart';
import 'package:niman/src/markdown/read_block.dart';
import 'package:niman/src/markdown/read_parser.dart';
import 'package:niman/src/markdown/render/block_view.dart';
import 'package:niman/src/markdown/render/fence_scope.dart';
import 'package:niman/src/markdown/render/markdown_theme.dart';
import 'package:niman/src/preview/math_cache.dart';
import 'package:niman/src/templates/insertion.dart' show insertableText;
import 'package:niman/src/ui/note_fences.dart';

/// The project note's own text, whole, in the Overview's scroll (#1593).
///
/// It is a page at most: a text with a book in it belongs in the scenes.
final class OverviewText extends StatefulWidget {
  /// Draws the text of the note [host] holds, [text] with its frontmatter.
  const new({required this.text, required this.host, super.key});

  /// The full note text.
  final String text;

  /// The note's window: its links and its pictures.
  final NoteKindHost host;

  @override
  State<OverviewText> createState() => _OverviewTextState();
}

final class _OverviewTextState extends State<OverviewText> {
  final ReadParser _parser = ReadParser();
  final MathCache _math = MathCache();
  late List<ReadBlock> _blocks = _read();

  List<ReadBlock> _read() => _parser.ofText(insertableText(widget.text));

  @override
  void didUpdateWidget(OverviewText old) {
    super.didUpdateWidget(old);
    if (old.text != widget.text) _blocks = _read();
  }

  @override
  void dispose() {
    _math.dispose();
    super.dispose();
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
            ),
      child: LayoutBuilder(
        builder: (context, constraints) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final block in _blocks)
              BlockView(
                read: block,
                theme: markdownThemeOf(context),
                mathCache: _math,
                availableWidth: constraints.maxWidth,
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
        ),
      ),
    );
  }
}
