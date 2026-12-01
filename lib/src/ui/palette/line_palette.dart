/// Go to line (#1395): the palette's field for a `line` or a `line:column`,
/// counted from 1, with the place it will land on said under it.
library;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:niman/src/editor/outline_steps.dart';
import 'package:niman/src/ui/palette/palette_panel.dart';
import 'package:niman/src/ui/palette/palette_row.dart';
import 'package:niman/src/ui/strings.dart';

/// Asks for a place in a note of [lines] lines, the caret on [line]; what
/// was typed, or null when given up. [clamp] says where a typed place lands,
/// for the row under the field.
Future<LineTarget?> showLinePalette(
  BuildContext context, {
  required int line,
  required int lines,
  required LineTarget Function(LineTarget target) clamp,
}) => showGeneralDialog<LineTarget>(
  context: context,
  barrierDismissible: true,
  barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
  barrierColor: Colors.black26,
  transitionDuration: const Duration(milliseconds: 120),
  pageBuilder: (context, _, _) =>
      LinePalette(line: line, lines: lines, clamp: clamp),
);

/// The palette's Go to line panel.
final class LinePalette extends StatefulWidget {
  /// A panel for a note of [lines] lines, the caret on [line].
  const new({
    required this.line,
    required this.lines,
    required this.clamp,
    super.key,
  });

  /// The caret's line, counted from 1.
  final int line;

  /// How many lines the note has.
  final int lines;

  /// Where a typed place lands.
  final LineTarget Function(LineTarget target) clamp;

  @override
  State<LinePalette> createState() => _LinePaletteState();
}

final class _LinePaletteState extends State<LinePalette> {
  final TextEditingController _query = TextEditingController();
  LineTarget? _target;

  /// Set once something was picked: Enter arrives as a key and as the
  /// field's submit.
  bool _chosen = false;

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  void _typed(String text) {
    final target = parseLineTarget(text);
    setState(() => _target = target == null ? null : widget.clamp(target));
  }

  void _choose() {
    final target = parseLineTarget(_query.text);
    if (_chosen || target == null) return;
    _chosen = true;
    Navigator.of(context).pop(target);
  }

  /// The row's words: `Line 12`, or `Line 12 · Column 5`.
  static String _title(LineTarget target) {
    final line = AppStrings.diffLineSingle(target.line);
    final column = target.column;
    return column == null ? line : '$line · ${AppStrings.tableColumn} $column';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final target = _target;
    return PalettePanel(
      field: TextField(
        key: const Key('line-palette-field'),
        controller: _query,
        autofocus: true,
        keyboardType: TextInputType.number,
        inputFormatters: [FilteringTextInputFormatter.allow(RegExp('[0-9: ]'))],
        onChanged: _typed,
        onSubmitted: (_) => _choose(),
        decoration: InputDecoration(
          hintText: AppStrings.commandGoToLine,
          prefixIcon: const Icon(Icons.search),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(vertical: 16),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: target == null
            ? Padding(
                padding: const EdgeInsets.all(10),
                child: Text(
                  AppStrings.goToLineHint(widget.line, widget.lines),
                  style: muted,
                ),
              )
            : PaletteRow(
                key: const Key('line-palette-target'),
                selected: true,
                onHover: () {},
                onTap: _choose,
                child: Text(_title(target), style: theme.textTheme.bodyMedium),
              ),
      ),
    );
  }
}
