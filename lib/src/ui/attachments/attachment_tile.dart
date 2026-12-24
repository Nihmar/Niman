import 'package:flutter/material.dart';
import 'package:niman/src/attachments/attachment.dart';
import 'package:niman/src/ui/attachments/attachment_ink.dart';
import 'package:niman/src/ui/attachments/attachment_row.dart';
import 'package:niman/src/ui/attachments/attachment_thumb.dart';
import 'package:niman/src/ui/attachments/attachment_words.dart';
import 'package:niman/src/ui/attachments/attachments_actions.dart';

/// A file of the attachment manager as a tile (#1580): the picture itself, or
/// the icon of what has none, over its name, its size and its uses.
final class AttachmentTile extends StatelessWidget {
  /// The tile of [file].
  const new({required this.file, required this.actions, super.key});

  /// The file.
  final Attachment file;

  /// What it answers to.
  final AttachmentsActions actions;

  static const double _gap = 6;
  static const double _aspect = 4 / 3;
  static const double _lineHeight = 1.4;

  static double _line(BuildContext context, TextStyle? style, double size) =>
      (MediaQuery.textScalerOf(context).scale(style?.fontSize ?? size) *
              _lineHeight)
          .ceilToDouble();

  /// The height of a tile [width] wide.
  static double heightFor(BuildContext context, double width) {
    final text = Theme.of(context).textTheme;
    return width / _aspect +
        _gap * 2 +
        _line(context, text.bodyMedium, 14) +
        _line(context, text.bodySmall, 12);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final corners = BorderRadius.circular(8);
    final quiet = theme.textTheme.bodySmall?.copyWith(
      color: scheme.onSurfaceVariant,
      height: _lineHeight,
    );
    return AttachmentInk(
      file: file,
      label: attachmentLabel(actions.selection.list, file),
      actions: actions,
      borderRadius: corners,
      builder: (context, {required selected}) => ExcludeSemantics(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: DecoratedBox(
                position: DecorationPosition.foreground,
                decoration: BoxDecoration(
                  borderRadius: corners,
                  border: selected ?? false
                      ? Border.all(color: scheme.primary, width: 2)
                      : Border.all(color: scheme.outlineVariant),
                ),
                child: ClipRRect(
                  borderRadius: corners,
                  child: ColoredBox(
                    color: scheme.surfaceContainerHigh,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        AttachmentThumb(
                          file: file,
                          thumbnails: actions.selection.list.library.thumbnails,
                          fit: BoxFit.cover,
                        ),
                        if (selected != null)
                          Padding(
                            padding: const EdgeInsets.all(4),
                            child: AttachmentCheck(
                              selected: selected,
                              path: file.path,
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: _gap),
            Text(
              file.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodyMedium?.copyWith(height: _lineHeight),
            ),
            // The size first, in large text alone: the uses take what is left.
            LayoutBuilder(
              builder: (context, box) => Row(
                children: [
                  ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: box.maxWidth - _gap),
                    child: Text(
                      attachmentSize(file.size),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: quiet,
                    ),
                  ),
                  const SizedBox(width: _gap),
                  Expanded(
                    child: Text(
                      attachmentUse(actions.selection.list, file, short: true),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.end,
                      style: quiet,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: _gap),
          ],
        ),
      ),
    );
  }
}
