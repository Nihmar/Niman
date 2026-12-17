import 'package:flutter/material.dart';
import 'package:niman/src/ui/shelf/book_cover_tile.dart';

/// The place of a cover: [height] tall and [BookCoverTile.aspect] as wide,
/// whatever it holds.
final class BookCoverFrame extends StatelessWidget {
  /// A place [height] tall holding [child].
  const new({required this.height, required this.child, super.key});

  /// The height.
  final double height;

  /// What is in it.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    const radius = BorderRadius.all(Radius.circular(3));
    return Container(
      key: const Key('book-cover'),
      width: height * BookCoverTile.aspect,
      height: height,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: [
          BoxShadow(
            color: scheme.shadow.withValues(alpha: 0.2),
            blurRadius: 3,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      foregroundDecoration: BoxDecoration(
        borderRadius: radius,
        border: Border.all(
          color: scheme.outlineVariant.withValues(alpha: 0.6),
          width: 0.5,
        ),
      ),
      child: child,
    );
  }
}
