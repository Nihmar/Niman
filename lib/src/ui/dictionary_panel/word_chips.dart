import 'package:flutter/material.dart';

/// The words of a scan's line as chips over the meaning (screen H): the one
/// looked up is chosen, any other is one tap away.
///
/// The words wrap, as many rows as they need up to three, then scroll: a
/// phone's sheet is not given more than that. A chip does not change its
/// size or its place when it is chosen (the check mark is left out, the
/// chosen one is told by its fill), so the row never moves under the thumb
/// that is on it. The chosen chip is brought into view when it is not.
final class LookupWordChips extends StatefulWidget {
  /// The chips of [words], [chosen] marked; [onChosen] hears the index of
  /// the one tapped. [compact] is the desktop's smaller panel.
  const new({
    required this.words,
    required this.chosen,
    required this.onChosen,
    this.padding = 20,
    this.compact = false,
    super.key,
  });

  /// The line's words.
  final List<String> words;

  /// The index of the word looked up.
  final int chosen;

  /// Hears the index of the chip tapped.
  final ValueChanged<int> onChosen;

  /// The space on each side of the row.
  final double padding;

  /// Whether this is the desktop's panel.
  final bool compact;

  @override
  State<LookupWordChips> createState() => _LookupWordChipsState();
}

final class _LookupWordChipsState extends State<LookupWordChips> {
  final GlobalKey _chosenKey = GlobalKey(debugLabel: 'chosen word');

  @override
  void initState() {
    super.initState();
    _reveal();
  }

  @override
  void didUpdateWidget(LookupWordChips oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.chosen != widget.chosen || oldWidget.words != widget.words) {
      _reveal();
    }
  }

  /// Scrolls the chosen chip into view, once it is laid out.
  void _reveal() => WidgetsBinding.instance.addPostFrameCallback((_) {
    final chip = _chosenKey.currentContext;
    if (mounted && chip != null) {
      Scrollable.ensureVisible(chip, alignment: 0.5);
    }
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    // Three rows of chips and the gaps between them.
    final chip = widget.compact ? 30.0 : 36.0;
    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: 3 * chip + 2 * 6),
      child: SingleChildScrollView(
        key: const Key('lookup-words'),
        padding: EdgeInsets.symmetric(horizontal: widget.padding),
        child: Align(
          alignment: AlignmentDirectional.centerStart,
          child: Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final (i, word) in widget.words.indexed)
                KeyedSubtree(
                  key: i == widget.chosen ? _chosenKey : ValueKey<int>(i),
                  child: ChoiceChip(
                    key: Key('lookup-word-$i'),
                    label: Text(word),
                    selected: i == widget.chosen,
                    showCheckmark: false,
                    visualDensity: widget.compact
                        ? VisualDensity.compact
                        : VisualDensity.standard,
                    materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    labelStyle: theme.textTheme.bodyMedium?.copyWith(
                      fontSize: widget.compact ? 13.5 : 15,
                    ),
                    onSelected: (_) => widget.onChosen(i),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
