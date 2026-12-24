import 'package:flutter/material.dart';
import 'package:niman/src/ui/file_family.dart';
import 'package:niman/src/ui/file_icon.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_card_file.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_card_sources.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_colors.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_picture.dart';
import 'package:niman/src/whiteboard/whiteboard_document.dart';

/// A group of a whiteboard: its tint or its picture, and its name.
final class WhiteboardGroupView extends StatelessWidget {
  /// The group [node].
  const new({
    required this.node,
    required this.showsName,
    required this.selected,
    required this.onTap,
    this.sources,
    this.zoom = 1,
    super.key,
  });

  /// The group.
  final WhiteboardNode node;

  /// Whether it is near enough for its name to be read.
  final bool showsName;

  /// Whether it is selected.
  final bool selected;

  /// Tapped.
  final VoidCallback onTap;

  /// Where its picture is found.
  final WhiteboardCardSources? sources;

  /// How much the surface scales it.
  final double zoom;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final tint = whiteboardColor(node.color);
    final background = node.background?.trim() ?? '';
    final files = sources;
    const radius = BorderRadius.all(Radius.circular(12));
    final outline = BoxDecoration(
      borderRadius: radius,
      border: Border.all(
        color: selected
            ? scheme.primary
            : tint?.withValues(alpha: 0.65) ?? scheme.outlineVariant,
        width: selected ? 2 : 1.2,
      ),
    );
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: DecoratedBox(
        key: Key('whiteboard-group-${node.id}'),
        decoration: BoxDecoration(
          color: tint == null
              ? scheme.surfaceContainerLow.withValues(alpha: 0.55)
              : tint.withValues(alpha: 0.16),
          borderRadius: radius,
        ),
        child: background.isEmpty || files == null
            ? Container(
                decoration: outline,
                padding: const EdgeInsets.all(10),
                alignment: AlignmentDirectional.topStart,
                child: _name(context, onPicture: false),
              )
            : ValueListenableBuilder<WhiteboardCardFile>(
                valueListenable: files.fileOf(background),
                builder: (context, file, _) {
                  final picture = _picture(files, file);
                  return Container(
                    foregroundDecoration: outline,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        if (picture != null)
                          ClipRRect(borderRadius: radius, child: picture),
                        Padding(
                          padding: const EdgeInsets.all(10),
                          child: Align(
                            alignment: AlignmentDirectional.topStart,
                            child: _name(context, onPicture: picture != null),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
      ),
    );
  }

  Widget? _picture(WhiteboardCardSources files, WhiteboardCardFile file) {
    final path = switch (file.path) {
      final path? when fileFamilyOf(path) == FileFamily.image => files.absolute(
        path,
      ),
      _ => null,
    };
    if (path == null) return null;
    return WhiteboardPicture(
      key: Key('whiteboard-group-picture-${node.id}'),
      path: path,
      fit: WhiteboardPictureFit.of(node.backgroundStyle),
      zoom: zoom,
      held: files.held,
      // A group whose picture cannot be drawn is the group it is without.
      placeholder: const SizedBox.shrink(),
    );
  }

  Widget? _name(BuildContext context, {required bool onPicture}) {
    final label = node.label?.trim() ?? '';
    if (!showsName || label.isEmpty) return null;
    final theme = Theme.of(context);
    final name = Text(
      label,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: theme.textTheme.titleSmall?.copyWith(
        fontWeight: FontWeight.w600,
        color: onPicture
            ? theme.colorScheme.onSurface
            : theme.colorScheme.onSurfaceVariant,
      ),
    );
    if (!onPicture) return name;
    // On a picture of any colour the name is read on a ground of its own.
    return DecoratedBox(
      decoration: BoxDecoration(
        color: theme.colorScheme.surface.withValues(alpha: 0.88),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
        child: name,
      ),
    );
  }
}
