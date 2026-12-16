/// The paragraphs of a draft that a changed book had no place for (#1535),
/// kept and shown: each can be copied, and dismissed once the writer has put
/// it where it belongs.
library;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:niman/src/epub/editing/epub_edit_session.dart';
import 'package:niman/src/ui/strings.dart';

/// Shows the unplaced paragraphs of the chapter [file] of [session].
Future<void> showEpubUnplaced(
  BuildContext context,
  EpubEditSession session,
  String file,
) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  showDragHandle: true,
  builder: (context) => ListenableBuilder(
    listenable: session,
    builder: (context, _) {
      final texts = session.chapter(file)?.unplaced ?? const <String>[];
      if (texts.isEmpty) {
        // The last one was dismissed: the sheet has nothing left to say.
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (context.mounted) Navigator.of(context).maybePop();
        });
      }
      final theme = Theme.of(context);
      return SafeArea(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(context).height * 0.7,
          ),
          child: ListView(
            key: const Key('epub-unplaced-sheet'),
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            shrinkWrap: true,
            children: [
              Text(
                AppStrings.epubEditUnplacedTitle,
                style: theme.textTheme.titleMedium,
              ),
              const SizedBox(height: 4),
              Text(
                AppStrings.epubEditUnplacedBody,
                style: theme.textTheme.bodySmall,
              ),
              for (final (index, text) in texts.indexed) ...[
                const Divider(height: 24),
                SelectableText(text, style: theme.textTheme.bodyMedium),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      key: Key('epub-unplaced-copy-$index'),
                      onPressed: () =>
                          Clipboard.setData(ClipboardData(text: text)),
                      child: Text(AppStrings.epubEditCopy),
                    ),
                    TextButton(
                      key: Key('epub-unplaced-dismiss-$index'),
                      onPressed: () => session.dismissUnplaced(file, index),
                      child: Text(AppStrings.epubEditDismiss),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      );
    },
  ),
);
