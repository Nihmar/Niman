import 'package:flutter/material.dart';
import 'package:niman/src/attachments/attachment.dart';
import 'package:niman/src/ui/action_sheet.dart';
import 'package:niman/src/ui/attachments/attachment_ink.dart';
import 'package:niman/src/ui/attachments/attachment_thumb.dart';
import 'package:niman/src/ui/attachments/attachment_words.dart';
import 'package:niman/src/ui/attachments/attachments_actions.dart';
import 'package:niman/src/ui/pointer_density.dart';
import 'package:niman/src/ui/strings.dart';

/// A file of the attachment manager as a row (#1580): its picture, its name
/// over its folder, the notes that use it, and its size. In a narrow list the
/// uses are under the name, in the folder's place.
final class AttachmentRow extends StatelessWidget {
  /// The row of [file].
  const new({
    required this.file,
    required this.actions,
    required this.wide,
    super.key,
  });

  /// The file.
  final Attachment file;

  /// What it answers to.
  final AttachmentsActions actions;

  /// Whether there is room for the uses beside the name.
  final bool wide;

  /// The height of every row, with the text at the size the system asks for.
  static double heightFor(BuildContext context) {
    final theme = Theme.of(context);
    final scaler = MediaQuery.textScalerOf(context);
    final lines =
        scaler.scale(theme.textTheme.bodyMedium?.fontSize ?? 14) * 1.5 +
        scaler.scale(theme.textTheme.bodySmall?.fontSize ?? 12) * 1.5;
    return lines + (pointerDense(theme) ? 12 : 24);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final quiet = theme.textTheme.bodySmall?.copyWith(
      color: scheme.onSurfaceVariant,
    );
    final use = attachmentUse(actions.selection.list, file);
    final under = wide ? file.folder : use;
    return AttachmentInk(
      file: file,
      label: attachmentLabel(actions.selection.list, file),
      actions: actions,
      builder: (context, {required selected}) => ColoredBox(
        color: selected ?? false
            ? scheme.primary.withValues(alpha: 0.12)
            : Colors.transparent,
        child: Padding(
          padding: const EdgeInsetsDirectional.only(start: 16, end: 4),
          child: Row(
            children: [
              SizedBox(
                width: 44,
                height: 36,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: ColoredBox(
                        color: scheme.surfaceContainerHigh,
                        child: AttachmentThumb(
                          file: file,
                          thumbnails: actions.selection.list.library.thumbnails,
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                    // Over the picture, so that a selection moves nothing.
                    if (selected != null)
                      AttachmentCheck(selected: selected, path: file.path),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                flex: 3,
                child: ExcludeSemantics(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        file.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodyMedium,
                      ),
                      if (under.isNotEmpty)
                        Text(
                          under,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: quiet,
                        ),
                    ],
                  ),
                ),
              ),
              if (wide) ...[
                const SizedBox(width: 12),
                Expanded(child: _uses(use, quiet)),
              ],
              const SizedBox(width: 12),
              ExcludeSemantics(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minWidth: 72),
                  child: Text(
                    attachmentSize(file.size),
                    textAlign: TextAlign.end,
                    style: quiet,
                  ),
                ),
              ),
              if (wide)
                Builder(
                  builder: (context) => IconButton(
                    key: Key('attachment-more-${file.path}'),
                    tooltip: AppStrings.homeTileActions,
                    icon: const Icon(Icons.more_vert),
                    iconSize: 18,
                    onPressed: () =>
                        actions.openMenu(file, anchor: menuAnchorOf(context)),
                  ),
                )
              else
                const SizedBox(width: 12),
            ],
          ),
        ),
      ),
    );
  }

  Widget _uses(String use, TextStyle? quiet) => Align(
    alignment: AlignmentDirectional.centerStart,
    child: switch (actions.selection.list.mentionOf(file.path)?.path) {
      _ when file.uses > 0 => Builder(
        builder: (context) => _link(
          Key('attachment-uses-${file.path}'),
          use,
          quiet,
          () => actions.showUses(file, anchor: menuAnchorOf(context)),
        ),
      ),
      final text? => _link(
        Key('attachment-named-${file.path}'),
        use,
        quiet,
        () => actions.openText(text),
      ),
      null => ExcludeSemantics(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: _linkInset),
          child: Text(
            use,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: quiet,
          ),
        ),
      ),
    },
  );

  /// Around the text of a link, and of what is no link, so that they line up.
  static const double _linkInset = 6;

  static Widget _link(
    Key key,
    String text,
    TextStyle? style,
    VoidCallback onPressed,
  ) => TextButton(
    key: key,
    style: TextButton.styleFrom(
      padding: const EdgeInsets.symmetric(horizontal: _linkInset),
      minimumSize: const Size(0, 28),
      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      textStyle: style,
    ),
    onPressed: onPressed,
    child: Text(text, maxLines: 1, overflow: TextOverflow.ellipsis),
  );
}

/// The box of a file while files are being selected, at the start of its
/// picture.
final class AttachmentCheck extends StatelessWidget {
  /// The box of the file at [path].
  const new({required this.selected, required this.path, super.key});

  /// Whether the file is selected.
  final bool selected;

  /// The file.
  final String path;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Align(
      alignment: AlignmentDirectional.topStart,
      child: Padding(
        padding: const EdgeInsets.all(3),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: scheme.surface.withValues(alpha: 0.92),
            borderRadius: BorderRadius.circular(4),
          ),
          child: Icon(
            selected ? Icons.check_box : Icons.check_box_outline_blank,
            key: Key('attachment-check-$path'),
            size: 20,
            color: selected ? scheme.primary : scheme.onSurfaceVariant,
          ),
        ),
      ),
    );
  }
}
