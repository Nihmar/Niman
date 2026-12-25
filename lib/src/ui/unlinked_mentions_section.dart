import 'dart:async';

import 'package:flutter/material.dart';
import 'package:niman/src/core/logging.dart';
import 'package:niman/src/library/session.dart';
import 'package:niman/src/links/unlinked_mention_reader.dart';
import 'package:niman/src/links/unlinked_mentions.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:path/path.dart' as p;

/// The notes that write a note's name without linking it (#1461), below the
/// notes that link it: a header that opens the list, and per note the line
/// it says the name on with **Link it**.
///
/// Closed until asked for: the full-text index finds the candidates, but each
/// is read to see whether the name is in running text, so the section does
/// that work when it is opened, and again after the library's index moves.
/// *Link it* turns the first mention in that note into a wikilink through the
/// library's write path (`NoteOperations.rewriteNotes`: history kept, index
/// and sync following, the open notes saved first).
final class UnlinkedMentionsSection extends StatefulWidget {
  /// The section for the note at [path], read from [source]; [ops] writes the
  /// links, [saveOpen] saves the open notes' unsaved edits first and
  /// [onRewritten] tells them the files changed; [onOpenNote] opens a note.
  const new({
    required this.source,
    required this.path,
    required this.onOpenNote,
    this.ops,
    this.saveOpen,
    this.onRewritten,
    super.key,
  });

  /// Where the mentions are looked up; null while there is no library.
  final UnlinkedMentionSource? source;

  /// The library-relative path of the note the mentions are of.
  final String path;

  /// Opens the note at a library-relative path.
  final ValueChanged<String> onOpenNote;

  /// Writes the links; null offers none (a library that is closing).
  final NoteOperations? ops;

  /// Saves the open notes' unsaved edits to disk.
  final Future<void> Function()? saveOpen;

  /// The notes were rewritten on disk.
  final VoidCallback? onRewritten;

  @override
  State<UnlinkedMentionsSection> createState() =>
      _UnlinkedMentionsSectionState();
}

final class _UnlinkedMentionsSectionState
    extends State<UnlinkedMentionsSection> {
  static const AppLogger _log = AppLogger(name: 'links.ui');

  bool _open = false;
  UnlinkedMentions? _found;

  /// The notes being linked, by path, so a row is not asked twice.
  final Set<String> _linking = <String>{};
  int _run = 0;

  @override
  void didUpdateWidget(UnlinkedMentionsSection oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.path != widget.path ||
        !identical(oldWidget.source, widget.source)) {
      _found = null;
      if (_open) unawaited(_read());
    }
  }

  Future<void> _read() async {
    final source = widget.source;
    if (source == null) return;
    final run = ++_run;
    try {
      final found = await source.unlinkedMentionsOf(widget.path);
      if (!mounted || run != _run) return;
      setState(() => _found = found);
    } on Object catch (error) {
      // An index closing under the question: the section keeps what it had.
      _log.warning('unlinked mentions of "${widget.path}": $error');
    }
  }

  void _toggle() {
    setState(() => _open = !_open);
    if (_open && _found == null) unawaited(_read());
  }

  Future<void> _link(UnlinkedMention mention) async {
    final source = widget.source;
    final ops = widget.ops;
    final found = _found;
    if (source == null || ops == null || found == null) return;
    if (_linking.contains(mention.path)) return;
    setState(() => _linking.add(mention.path));
    try {
      final target = await source.linkTargetOf(widget.path);
      if (target == null) return;
      final names = found.names;
      await ops.rewriteNotes(
        [mention.path],
        (path, text) => linkFirstMentionOffIsolate(path, text, names, target),
        flushOpen: widget.saveOpen,
      );
      widget.onRewritten?.call();
      if (!mounted) return;
      // It links the note now: it is no longer one that only says the name.
      setState(() {
        _found = UnlinkedMentions(
          names: found.names,
          items: [
            for (final item in found.items)
              if (item.path != mention.path) item,
          ],
          truncated: found.truncated,
        );
      });
    } on Object catch (error) {
      _log.warning('linking the mention in "${mention.path}": $error');
    } finally {
      if (mounted) setState(() => _linking.remove(mention.path));
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.source == null) return const SizedBox.shrink();
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final found = _found;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        InkWell(
          key: const Key('unlinked-mentions-header'),
          onTap: _toggle,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    AppStrings.unlinkedMentionsTitle,
                    style: theme.textTheme.titleSmall,
                  ),
                ),
                if (found != null && found.items.isNotEmpty)
                  Text('${found.items.length}', style: muted),
                Icon(_open ? Icons.expand_more : Icons.chevron_right, size: 20),
              ],
            ),
          ),
        ),
        if (_open && found == null)
          const LinearProgressIndicator(
            key: Key('unlinked-mentions-loading'),
            minHeight: 2,
          ),
        if (_open && found != null && found.items.isEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
            child: Text(
              AppStrings.unlinkedMentionsEmpty,
              key: const Key('unlinked-mentions-empty'),
              style: muted,
            ),
          ),
        if (_open && found != null)
          for (final mention in found.items) _row(mention, theme, muted),
      ],
    );
  }

  Widget _row(UnlinkedMention mention, ThemeData theme, TextStyle? muted) {
    final file = p.posix.basename(mention.path);
    final name = file.toLowerCase().endsWith('.md')
        ? file.substring(0, file.length - 3)
        : file;
    return InkWell(
      key: Key('unlinked-mention-${mention.path}'),
      onTap: () => widget.onOpenNote(mention.path),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 4, 4, 4),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    mention.context,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: muted,
                  ),
                ],
              ),
            ),
            if (widget.ops != null)
              TextButton(
                key: Key('unlinked-mention-link-${mention.path}'),
                onPressed: _linking.contains(mention.path)
                    ? null
                    : () => unawaited(_link(mention)),
                child: Text(AppStrings.unlinkedMentionsLink),
              ),
          ],
        ),
      ),
    );
  }
}
