import 'package:flutter/material.dart';
import 'package:niman/src/markdown/read_parser.dart';
import 'package:niman/src/markdown/render/block_view.dart';
import 'package:niman/src/markdown/render/markdown_theme.dart';
import 'package:niman/src/preview/math_cache.dart';
import 'package:niman/src/projects/overview_panels.dart';
import 'package:niman/src/ui/projects/project_sheets.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:niman/src/ui/todo_block_view.dart';
import 'package:niman/src/ui/views/editor/view_words.dart';
import 'package:niman/src/ui/views/view_block_view.dart';

/// What [panel] is called where it is changed.
String overviewPanelName(OverviewPanel panel) => panel.title.isNotEmpty
    ? panel.title
    : switch (panel.view) {
        final view? => viewShowName(view.show),
        null =>
          panel.isTasks
              ? AppStrings.todoBlockTitle
              : AppStrings.whiteboardKindText,
      };

/// A panel of an Overview while it is changed (#1600): what it shows, to be
/// looked at, under what can be done to it.
final class OverviewPanelCard extends StatelessWidget {
  /// The card of [panel], the [index]th, with what its buttons do; one without
  /// is off.
  const new({
    required this.panel,
    required this.index,
    required this.sheets,
    required this.notePath,
    required this.wide,
    required this.onUp,
    required this.onDown,
    required this.onSize,
    required this.onRename,
    required this.onEdit,
    required this.onRemove,
    super.key,
  });

  /// The panel.
  final OverviewPanel panel;

  /// Its place.
  final int index;

  /// The library.
  final ProjectSheets sheets;

  /// The project note it is shown for; null for none, which shows its name
  /// alone.
  final String? notePath;

  /// Whether there are two columns, and a width to choose.
  final bool wide;

  /// Moves it before the one over it.
  final VoidCallback? onUp;

  /// Moves it after the one under it.
  final VoidCallback? onDown;

  /// Makes it half as wide, or whole again.
  final VoidCallback? onSize;

  /// Changes its title.
  final VoidCallback? onRename;

  /// Changes what it shows.
  final VoidCallback onEdit;

  /// Takes it off.
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    IconButton button(
      String id,
      IconData icon,
      String says,
      VoidCallback? does,
    ) => IconButton(
      key: Key('panel-$id-$index'),
      icon: Icon(icon, size: 20),
      tooltip: says,
      visualDensity: VisualDensity.compact,
      onPressed: does,
    );
    final name = Text(
      overviewPanelName(panel),
      style: theme.textTheme.titleSmall,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    );
    final buttons = [
      button('up', Icons.arrow_upward, AppStrings.homeMoveUp, onUp),
      button('down', Icons.arrow_downward, AppStrings.homeMoveDown, onDown),
      if (wide)
        button(
          'size',
          panel.half ? Icons.width_full_outlined : Icons.width_normal_outlined,
          panel.half ? AppStrings.overviewFull : AppStrings.overviewHalf,
          onSize,
        ),
      button('edit', Icons.edit_outlined, AppStrings.catalogEdit, onEdit),
      button('remove', Icons.close, AppStrings.catalogRemove, onRemove),
    ];
    return Card.outlined(
      margin: const EdgeInsets.symmetric(vertical: 6),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 4, 4, 0),
            // The buttons go under the name where they do not fit beside it.
            child: OverflowBar(
              alignment: MainAxisAlignment.spaceBetween,
              overflowAlignment: OverflowBarAlignment.end,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    ReorderableDragStartListener(
                      index: index,
                      child: const Padding(
                        padding: EdgeInsets.all(6),
                        child: Icon(Icons.drag_indicator),
                      ),
                    ),
                    Flexible(
                      child: onRename == null
                          ? name
                          : Tooltip(
                              message: AppStrings.shelfSortTitle,
                              child: InkWell(
                                key: Key('panel-name-$index'),
                                onTap: onRename,
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 8,
                                  ),
                                  child: name,
                                ),
                              ),
                            ),
                    ),
                  ],
                ),
                Row(mainAxisSize: MainAxisSize.min, children: buttons),
              ],
            ),
          ),
          if (notePath case final path?)
            // Its first lines are enough to know it by.
            ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 260),
              child: SingleChildScrollView(
                physics: const NeverScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                child: IgnorePointer(child: _shown(context, path)),
              ),
            )
          else if (panel.view case final view?)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
              child: Text(viewShowHint(view.show)),
            )
          else
            const SizedBox(height: 8),
        ],
      ),
    );
  }

  Widget _shown(BuildContext context, String path) {
    if (panel.isView) {
      return ViewBlockView(
        sheets: sheets,
        notePath: path,
        source: panel.fence!.body,
      );
    }
    if (panel.isTasks) {
      final tasks = sheets.tasks?.call();
      return tasks == null
          ? const SizedBox.shrink()
          : TodoBlockView(
              host: tasks,
              notePath: path,
              source: panel.fence!.body,
            );
    }
    return _PanelText(panel.text);
  }
}

/// The words of a panel of text, as the note has them.
final class _PanelText extends StatefulWidget {
  const new(this.text);

  final String text;

  @override
  State<_PanelText> createState() => _PanelTextState();
}

final class _PanelTextState extends State<_PanelText> {
  final MathCache _math = MathCache();

  @override
  void dispose() {
    _math.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final block in ReadParser().ofText(widget.text))
          BlockView(
            read: block,
            theme: markdownThemeOf(context),
            mathCache: _math,
            availableWidth: constraints.maxWidth,
          ),
      ],
    ),
  );
}
