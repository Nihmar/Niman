import 'package:flutter/material.dart';

/// The authors of a library book (#1524). Each name is a link when [onAuthor]
/// is given: it shows the library's books by that author.
final class LocalBookAuthors extends StatelessWidget {
  /// The [authors], the names linking to [onAuthor] when it is set.
  const new({required this.authors, this.onAuthor, super.key});

  /// The names, in the book's order.
  final List<String> authors;

  /// Shows the books of an author.
  final ValueChanged<String>? onAuthor;

  @override
  Widget build(BuildContext context) {
    if (authors.isEmpty) return const SizedBox.shrink();
    final theme = Theme.of(context);
    final style = theme.textTheme.titleMedium;
    final onTap = onAuthor;
    if (onTap == null) {
      return Text(
        authors.join(', '),
        key: const Key('local-book-authors'),
        style: style,
      );
    }
    return Wrap(
      key: const Key('local-book-authors'),
      spacing: 12,
      children: [
        for (final author in authors)
          TextButton(
            style: TextButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 4),
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              alignment: AlignmentDirectional.centerStart,
              textStyle: style?.copyWith(decoration: TextDecoration.underline),
            ),
            onPressed: () => onTap(author),
            child: Text(author),
          ),
      ],
    );
  }
}
