import 'dart:async';

import 'package:flutter/material.dart';
import 'package:niman/src/links/mentions.dart';
import 'package:niman/src/ui/links_to_note_controller.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:path/path.dart' as p;

/// The notes that link to a note (#842), one row each: the note's name, the
/// folder it is in dimmed, and the line it says the link on.
///
/// The rows come from [controller] (one indexed lookup); the line of each is
/// read as the row is drawn, off the UI isolate and once for each revision of
/// the note that holds it, so a list that is scrolled through reads the notes
/// it shows and no others. A row is keyed by its referrer's revision, so a
/// reload that brings a changed referrer reads its line again. A tap opens
/// the note that holds the link; past the last page, "Show more" reads on.
final class LinksToNoteList extends StatelessWidget {
  /// The rows of [controller]; [onOpenNote] opens the note at a path.
  const new({
    required this.controller,
    required this.onOpenNote,
    this.onOpenAt,
    this.footer,
    super.key,
  });

  /// Who links to the note.
  final LinksToNoteController controller;

  /// Opens the note at a library-relative path.
  final ValueChanged<String> onOpenNote;

  /// Opens the referrer at a card of a whiteboard, when it is one (#1612).
  final void Function(String path, String anchor)? onOpenAt;

  /// What follows the rows, in the same scroll: the unlinked mentions
  /// (#1461).
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final theme = Theme.of(context);
        // No library, or a note outside one: nothing links to it.
        if (controller.source == null || controller.path == null) {
          return const SizedBox.shrink();
        }
        final referrers = controller.referrers;
        if (referrers == null) {
          return const LinearProgressIndicator(minHeight: 2);
        }
        if (referrers.items.isEmpty) {
          return ListView(
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  AppStrings.linksToNoteEmpty,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
              ?footer,
            ],
          );
        }
        final path = controller.path!;
        final source = controller.source!;
        return ListView.builder(
          key: const Key('links-to-note'),
          padding: const EdgeInsets.symmetric(vertical: 4),
          itemCount:
              referrers.items.length +
              (referrers.truncated ? 1 : 0) +
              (footer == null ? 0 : 1),
          itemBuilder: (context, index) {
            final rows = referrers.items.length;
            if (index == rows + (referrers.truncated ? 1 : 0)) {
              return footer;
            }
            if (index == rows) {
              return Align(
                alignment: AlignmentDirectional.centerStart,
                child: TextButton(
                  key: const Key('links-to-note-more'),
                  onPressed: controller.loadMore,
                  child: Text(AppStrings.searchLoadMore),
                ),
              );
            }
            final referrer = referrers.items[index];
            return _ReferrerRow(
              // A row is a referrer at one revision: it asks again for a
              // changed one, and keeps its answer while scrolled.
              key: ValueKey('$path|${referrer.revision}'),
              referrer: referrer,
              read: () => source.mentionIn(referrer.path, path),
              onTap: (anchor) {
                final at = onOpenAt;
                if (anchor != null && at != null) {
                  at(referrer.path, anchor);
                } else {
                  onOpenNote(referrer.path);
                }
              },
            );
          },
        );
      },
    );
  }
}

/// One referrer: its name, its folder, and — once read — the line it links
/// on.
final class _ReferrerRow extends StatefulWidget {
  const new({
    required this.referrer,
    required this.read,
    required this.onTap,
    super.key,
  });

  final Referrer referrer;

  /// Reads what the referrer says: called once, when the row is built.
  final Future<Mention> Function() read;
  final void Function(String? anchor) onTap;

  @override
  State<_ReferrerRow> createState() => _ReferrerRowState();
}

final class _ReferrerRowState extends State<_ReferrerRow> {
  Mention? _mention;

  @override
  void initState() {
    super.initState();
    unawaited(_read());
  }

  Future<void> _read() async {
    final mention = await widget.read();
    if (!mounted) return;
    setState(() => _mention = mention);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final path = widget.referrer.path;
    final file = p.posix.basename(path);
    final name = file.toLowerCase().endsWith('.md')
        ? file.substring(0, file.length - 3)
        : file;
    final folder = p.posix.dirname(path);
    final mention = _mention;
    return InkWell(
      key: Key('links-to-note-row-$path'),
      onTap: () => widget.onTap(_mention?.anchor),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Flexible(
                  child: Text(
                    name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                if (mention != null && mention.embed)
                  Padding(
                    padding: const EdgeInsets.only(left: 8),
                    child: Container(
                      key: Key('links-to-note-embed-$path'),
                      padding: const EdgeInsets.symmetric(horizontal: 6),
                      decoration: BoxDecoration(
                        border: Border.all(color: theme.colorScheme.outline),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        AppStrings.linksToNoteEmbed,
                        style: muted?.copyWith(fontSize: 10),
                      ),
                    ),
                  ),
                const Spacer(),
                if (folder != '.')
                  Flexible(
                    child: Padding(
                      padding: const EdgeInsets.only(left: 8),
                      child: Text(
                        folder,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: muted,
                      ),
                    ),
                  ),
              ],
            ),
            if (mention != null && mention.further)
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Text(
                  AppStrings.linksToNoteFurther,
                  key: Key('links-to-note-further-$path'),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: muted?.copyWith(fontStyle: FontStyle.italic),
                ),
              ),
            if (mention != null && mention.context.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Text(
                  mention.context,
                  key: Key('links-to-note-context-$path'),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: muted,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
