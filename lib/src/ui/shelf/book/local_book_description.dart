import 'package:flutter/material.dart';
import 'package:niman/src/ui/strings.dart';

/// What a library book says it is about, on its page: the file's own words,
/// under a heading of theirs and not in a field, as the reader's review is.
///
/// A long one is folded to its first lines, with a button that unfolds it; one
/// that fits has none.
final class LocalBookDescription extends StatefulWidget {
  /// The section that says [text].
  const new({required this.text, super.key});

  /// How many lines a folded one shows.
  static const int foldedLines = 4;

  /// The words of the book.
  final String text;

  @override
  State<LocalBookDescription> createState() => _LocalBookDescriptionState();
}

final class _LocalBookDescriptionState extends State<LocalBookDescription> {
  bool _unfolded = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final style = theme.textTheme.bodyMedium;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          AppStrings.todoDescriptionHint,
          style: theme.textTheme.labelLarge?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 4),
        LayoutBuilder(
          builder: (context, box) {
            final folds = _overflows(context, style, box.maxWidth);
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SelectionArea(
                  child: Text(
                    widget.text,
                    key: const Key('local-book-description'),
                    style: style,
                    maxLines: _unfolded
                        ? null
                        : LocalBookDescription.foldedLines,
                    overflow: _unfolded ? null : TextOverflow.ellipsis,
                  ),
                ),
                if (folds)
                  TextButton(
                    key: const Key('local-book-description-fold'),
                    onPressed: () => setState(() => _unfolded = !_unfolded),
                    child: Text(
                      _unfolded
                          ? AppStrings.shelfDescriptionLess
                          : AppStrings.shelfDescriptionMore,
                    ),
                  ),
              ],
            );
          },
        ),
      ],
    );
  }

  /// Whether the text needs more lines than a folded one shows in [width].
  bool _overflows(BuildContext context, TextStyle? style, double width) {
    final painter = TextPainter(
      text: TextSpan(
        text: widget.text,
        style: DefaultTextStyle.of(context).style.merge(style),
      ),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
      locale: Localizations.maybeLocaleOf(context),
      maxLines: LocalBookDescription.foldedLines,
    )..layout(maxWidth: width);
    final over = painter.didExceedMaxLines;
    painter.dispose();
    return over;
  }
}
