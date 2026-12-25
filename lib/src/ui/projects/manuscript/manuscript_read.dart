import 'dart:async';

import 'package:flutter/material.dart';
import 'package:niman/src/core/files.dart' show pathInLibrary;
import 'package:niman/src/core/text_scale.dart';
import 'package:niman/src/frontmatter/note_kind.dart';
import 'package:niman/src/markdown/read_parser.dart';
import 'package:niman/src/markdown/render/markdown_read_view.dart';
import 'package:niman/src/markdown/source_buffer.dart';
import 'package:niman/src/preview/math_cache.dart';
import 'package:niman/src/projects/project_book.dart';

/// The book of a Manuscript, to read (#1594): its scenes one after the other,
/// in the text a conversion writes.
///
/// The text is made off the UI isolate; the reader lays out what is on screen,
/// as it does with any long note.
final class ManuscriptRead extends StatefulWidget {
  /// The book of the manuscript [text], the note [host] holds.
  const new({required this.text, required this.host, super.key});

  /// The Manuscript's full text.
  final String text;

  /// The note's window.
  final NoteKindHost host;

  @override
  State<ManuscriptRead> createState() => _ManuscriptReadState();
}

final class _ManuscriptReadState extends State<ManuscriptRead> {
  final ReadParser _parser = ReadParser();
  final MathCache _math = MathCache();
  SourceBuffer? _buffer;
  String? _shown;
  int _asked = 0;

  @override
  void initState() {
    super.initState();
    widget.host.projects?.state.addListener(_follow);
    _follow();
  }

  @override
  void didUpdateWidget(ManuscriptRead old) {
    super.didUpdateWidget(old);
    if (old.text != widget.text) _follow();
  }

  @override
  void dispose() {
    widget.host.projects?.state.removeListener(_follow);
    _math.dispose();
    super.dispose();
  }

  void _follow() => unawaited(_read());

  Future<void> _read() async {
    final state = widget.host.projects?.state;
    final path = pathInLibrary(widget.host.libraryRoot, widget.host.notePath);
    if (state == null || path == null) return;
    final asked = ++_asked;
    final book = await projectBookOf(state, path, text: widget.text);
    final text = await book?.text(at: path) ?? '';
    if (!mounted || asked != _asked || text == _shown) return;
    setState(() {
      _shown = text;
      _buffer = SourceBuffer.fromText(text);
    });
  }

  @override
  Widget build(BuildContext context) {
    final buffer = _buffer;
    if (buffer == null) return const Center(child: CircularProgressIndicator());
    return MediaQuery(
      data: MediaQuery.of(context)
          .copyWith(textScaler: noteTextScalerOf(context)),
      child: MarkdownReadView(
        key: const Key('manuscript-read'),
        buffer: buffer,
        parser: _parser,
        mathCache: _math,
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 48),
        embedResolver: widget.host.resolveEmbed,
        onTapLink: (_, href) {
          if (href != null && href.trim().isNotEmpty) {
            widget.host.openLink(context, href);
          }
        },
        onTapWikiLink: (inner) => widget.host.openWikiLink(context, inner),
      ),
    );
  }
}
