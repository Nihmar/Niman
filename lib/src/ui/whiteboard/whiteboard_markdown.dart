/// Markdown on a whiteboard's card (#1609): a text card's, or the first lines
/// of a note.
library;

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:niman/src/markdown/read_block.dart';
import 'package:niman/src/markdown/read_parser.dart';
import 'package:niman/src/markdown/render/block_view.dart';
import 'package:niman/src/markdown/render/markdown_theme.dart';
import 'package:niman/src/preview/math_cache.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_held.dart';

/// [text] drawn as the read view draws it, cut to the box it is given.
///
/// Only as much of it is read as the box can show, so a card with a whole
/// chapter in it costs what a short one does.
final class WhiteboardMarkdown extends StatefulWidget {
  /// Draws the Markdown [text].
  const new({
    required this.text,
    this.mathCache,
    this.embedResolver,
    this.held,
    this.onLink,
    this.onWikiLink,
    super.key,
  });

  /// The Markdown.
  final String text;

  /// The formulas typeset so far, shared by the cards of a surface; null
  /// keeps them for this card alone.
  final MathCache? mathCache;

  /// Finds the picture an embed names.
  final Future<String?> Function(String target)? embedResolver;

  /// The pictures already decoded, for a drawing of one frame: it has no
  /// buttons either.
  final WhiteboardHeld? held;

  /// Follows a link; null leaves every tap to the card, whose links are then
  /// only drawn as such.
  final void Function(String href)? onLink;

  /// Follows a wikilink.
  final void Function(String inner)? onWikiLink;

  @override
  State<WhiteboardMarkdown> createState() => _WhiteboardMarkdownState();
}

final class _WhiteboardMarkdownState extends State<WhiteboardMarkdown> {
  static final ReadParser _parser = ReadParser();

  MathCache? _own;
  String? _head;
  List<ReadBlock> _blocks = const [];

  MathCache get _math => widget.mathCache ?? (_own ??= MathCache());

  @override
  void dispose() {
    _own?.dispose();
    super.dispose();
  }

  List<ReadBlock> _read(Size box) {
    final head = whiteboardMarkdownHead(widget.text, box);
    if (head != _head) {
      _head = head;
      _blocks = _parser.ofText(head);
    }
    return _blocks;
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final box = constraints.biggest;
      final theme = markdownThemeOf(context);
      // Narrower than a list's marks and a word, a card is cut at its side
      // too: there is no laying a list out in less.
      final width = math.max(
        box.width,
        MediaQuery.textScalerOf(context).scale(48),
      );
      final blocks = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final block in _read(box))
            BlockView(
              read: block,
              theme: theme,
              mathCache: _math,
              availableWidth: width,
              embedResolver: widget.embedResolver,
              embedImages: widget.held?.embeds,
              printed: widget.held != null,
              onTapLink: (_, href) {
                if (href != null && href.trim().isNotEmpty) {
                  widget.onLink?.call(href);
                }
              },
              onTapWikiLink: (inner) => widget.onWikiLink?.call(inner),
            ),
        ],
      );
      return ClipRect(
        child: OverflowBox(
          alignment: AlignmentDirectional.topStart,
          minWidth: width,
          maxWidth: width,
          minHeight: 0,
          maxHeight: double.infinity,
          // A link takes the tap it is given: with nowhere to take it, the
          // whole text is the card's.
          child: IgnorePointer(ignoring: widget.onLink == null, child: blocks),
        ),
      );
    },
  );
}

/// The beginning of [text] a card of [box] can show, and some more: cut at
/// the end of a line where there is one.
///
/// The bound moves in steps, so a card being resized is not read again at
/// each pixel.
String whiteboardMarkdownHead(String text, Size box) {
  if (!box.isFinite) return text;
  // No letter is narrower than 4 px on average, no line lower than 12.
  final lines = ((box.height / 12).ceil() ~/ 16 + 1) * 16;
  final wide = ((box.width / 4).ceil() ~/ 64 + 1) * 64;
  final most = lines * wide;
  var end = 0;
  for (var line = 0; line < lines && end < text.length; line++) {
    final next = text.indexOf('\n', end);
    if (next < 0 || next > most) {
      end = text.length;
      break;
    }
    end = next + 1;
  }
  if (end > most) {
    end = most;
    if (text.codeUnitAt(end - 1) & 0xFC00 == 0xD800) end--;
  }
  return end >= text.length ? text : text.substring(0, end);
}
