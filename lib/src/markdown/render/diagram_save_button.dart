import 'package:flutter/material.dart';
import 'package:niman/src/diagrams/diagram_drawing.dart';
import 'package:niman/src/diagrams/diagram_image.dart';
import 'package:niman/src/diagrams/diagram_style.dart';
import 'package:niman/src/markdown/render/diagram_save_scope.dart';
import 'package:niman/src/ui/strings.dart' show AppStrings;

/// A diagram's Save as image button: a menu of the formats, and the pick
/// handed to [onSave] with the drawing as it is shown.
final class DiagramSaveButton extends StatelessWidget {
  /// The button saving [drawing], drawn with [style] from the fence whose
  /// content is [source] and which opens on [fenceLine].
  const new({
    required this.drawing,
    required this.style,
    required this.source,
    required this.fenceLine,
    required this.onSave,
    super.key,
  });

  /// The diagram drawn.
  final DiagramDrawing drawing;

  /// How it is drawn.
  final DiagramStyle style;

  /// The fence's content.
  final String source;

  /// The 0-based line of the note the fence opens on, when known.
  final int? fenceLine;

  /// Saves the diagram in the format picked.
  final void Function(DiagramSaveRequest request) onSave;

  @override
  Widget build(BuildContext context) {
    return MenuAnchor(
      menuChildren: [
        for (final format in DiagramImageFormat.values)
          MenuItemButton(
            key: Key('diagram-save-${format.name}'),
            onPressed: () => onSave((
              drawing: drawing,
              style: style,
              // The surface the palette is chosen for, as the full screen
              // view draws it on: the file is the diagram as it is seen.
              background: Theme.of(context).colorScheme.surface,
              format: format,
              source: source,
              fenceLine: fenceLine,
            )),
            child: Text(format.label),
          ),
      ],
      builder: (context, menu, _) => IconButton(
        key: const Key('diagram-save'),
        tooltip: AppStrings.diagramSaveImage,
        iconSize: 20,
        visualDensity: VisualDensity.compact,
        icon: const Icon(Icons.file_download_outlined),
        onPressed: () => menu.isOpen ? menu.close() : menu.open(),
      ),
    );
  }
}
