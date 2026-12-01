/// Go to heading (#1395): the palette on the headings of the note on
/// screen, indented by level and filtered as the writer types.
library;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:niman/src/editor/outline.dart';
import 'package:niman/src/ui/keyboard_presence.dart';
import 'package:niman/src/ui/palette/palette_match.dart';
import 'package:niman/src/ui/palette/palette_panel.dart';
import 'package:niman/src/ui/palette/palette_reveal.dart';
import 'package:niman/src/ui/palette/palette_row.dart';
import 'package:niman/src/ui/strings.dart';

/// Asks for one of [headings], starting on the one the caret's line is
/// under; the line of the one picked, or null when given up.
Future<int?> showHeadingPalette(
  BuildContext context, {
  required List<OutlineEntry> headings,
  required int caretLine,
}) => showGeneralDialog<int>(
  context: context,
  barrierDismissible: true,
  barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
  barrierColor: Colors.black26,
  transitionDuration: const Duration(milliseconds: 120),
  pageBuilder: (context, _, _) =>
      HeadingPalette(headings: headings, caretLine: caretLine),
);

/// The headings that answer [query], best first and in the note's order
/// among equals; all of them, in the note's order, with nothing typed.
List<OutlineEntry> headingsMatching(List<OutlineEntry> headings, String query) {
  if (query.trim().isEmpty) return headings;
  final scored = <(OutlineEntry, int)>[];
  for (final heading in headings) {
    final score = paletteScore(heading.text, query);
    if (score != null) scored.add((heading, score));
  }
  scored.sort((a, b) {
    final byScore = b.$2.compareTo(a.$2);
    return byScore != 0 ? byScore : a.$1.line.compareTo(b.$1.line);
  });
  return [for (final (heading, _) in scored) heading];
}

/// The index of the heading the caret's [line] is under: the last one at or
/// above it, or the first when the caret is above them all.
int sectionIndexOf(List<OutlineEntry> headings, int line) {
  var at = 0;
  for (var i = 0; i < headings.length; i++) {
    if (headings[i].line > line) break;
    at = i;
  }
  return at;
}

/// The palette's Go to heading panel.
final class HeadingPalette extends StatefulWidget {
  /// A panel over [headings], with the caret on [caretLine].
  const new({required this.headings, required this.caretLine, super.key});

  /// The note's headings, in line order.
  final List<OutlineEntry> headings;

  /// The caret's line: its section's heading starts selected.
  final int caretLine;

  @override
  State<HeadingPalette> createState() => _HeadingPaletteState();
}

final class _HeadingPaletteState extends State<HeadingPalette> {
  final TextEditingController _query = TextEditingController();
  final ScrollController _scroll = ScrollController();

  /// The selected row's, to bring it into view when the arrows move it.
  final GlobalKey _selectedRow = GlobalKey();
  late List<OutlineEntry> _shown = widget.headings;
  late int _selected = sectionIndexOf(widget.headings, widget.caretLine);

  /// Set once something was picked: Enter arrives as a key and as the
  /// field's submit.
  bool _chosen = false;

  @override
  void initState() {
    super.initState();
    // The caret's section is in view when the panel opens, as the arrows
    // would bring it.
    if (_selected > 0) {
      revealPaletteRow(
        _scroll,
        _selectedRow,
        last: _selected == _shown.length - 1,
      );
    }
  }

  @override
  void dispose() {
    _query.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _filter(String query) {
    setState(() {
      _shown = headingsMatching(widget.headings, query);
      _selected = query.trim().isEmpty
          ? sectionIndexOf(_shown, widget.caretLine)
          : 0;
    });
    if (_scroll.hasClients && _selected == 0) {
      _scroll.jumpTo(_scroll.position.minScrollExtent);
    }
  }

  void _choose([int? at]) {
    final index = at ?? _selected;
    if (_chosen || index < 0 || index >= _shown.length) return;
    _chosen = true;
    Navigator.of(context).pop(_shown[index].line);
  }

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (event is KeyUpEvent || _shown.isEmpty) return KeyEventResult.ignored;
    final key = event.logicalKey;
    if (key == LogicalKeyboardKey.arrowDown) {
      setState(() => _selected = (_selected + 1) % _shown.length);
    } else if (key == LogicalKeyboardKey.arrowUp) {
      setState(
        () => _selected = (_selected - 1 + _shown.length) % _shown.length,
      );
    } else {
      return KeyEventResult.ignored;
    }
    revealPaletteRow(
      _scroll,
      _selectedRow,
      first: _selected == 0,
      last: _selected == _shown.length - 1,
    );
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final muted = theme.textTheme.bodySmall?.copyWith(
      color: scheme.onSurfaceVariant,
    );
    return ListenableBuilder(
      listenable: KeyboardPresence.shared,
      builder: (context, _) => PalettePanel(
        field: Focus(
          onKeyEvent: _onKey,
          child: TextField(
            key: const Key('heading-palette-field'),
            controller: _query,
            autofocus: true,
            onChanged: _filter,
            onSubmitted: (_) => _choose(),
            decoration: InputDecoration(
              hintText: AppStrings.commandGoToHeading,
              prefixIcon: const Icon(Icons.search),
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(vertical: 16),
            ),
          ),
        ),
        body: _shown.isEmpty
            ? Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  widget.headings.isEmpty
                      ? AppStrings.outlineNoHeadings
                      : AppStrings.paletteNoResults,
                  style: muted,
                ),
              )
            : ListView.builder(
                controller: _scroll,
                shrinkWrap: true,
                padding: const EdgeInsets.symmetric(vertical: 6),
                itemCount: _shown.length,
                itemBuilder: (context, at) => PaletteRow(
                  key: Key('heading-palette-$at'),
                  selected: at == _selected,
                  anchor: at == _selected ? _selectedRow : null,
                  onHover: () {
                    if (at != _selected) setState(() => _selected = at);
                  },
                  onTap: () => _choose(at),
                  child: _HeadingLine(
                    heading: _shown[at],
                    indented: _query.text.trim().isEmpty,
                  ),
                ),
              ),
        footer: KeyboardPresence.shared.attached
            ? Text(AppStrings.paletteFooter, style: muted)
            : null,
      ),
    );
  }
}

/// One heading in the palette: its text, indented by level while the list is
/// the note's own order, and its line number.
final class _HeadingLine extends StatelessWidget {
  const new({required this.heading, required this.indented});

  final OutlineEntry heading;
  final bool indented;

  /// How far each level steps in.
  static const double _step = 14;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        SizedBox(width: indented ? (heading.level - 1) * _step : 0),
        Flexible(
          child: Text(
            heading.text.isEmpty ? AppStrings.outlineNoTitle : heading.text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.bodyMedium,
          ),
        ),
        const SizedBox(width: 10),
        Text(
          '${heading.line + 1}',
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
