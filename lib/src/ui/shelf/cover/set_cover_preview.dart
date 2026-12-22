import 'package:flutter/material.dart';
import 'package:niman/src/epub/cover/epub_cover_picture.dart';
import 'package:niman/src/shelf/covers/cover_request.dart';
import 'package:niman/src/shelf/shelf_book.dart';
import 'package:niman/src/ui/shelf/book_cover.dart';
import 'package:niman/src/ui/shelf/book_cover_frame.dart';
import 'package:niman/src/ui/shelf/book_cover_tile.dart';
import 'package:niman/src/ui/strings.dart';

/// The cover a book has beside the one it would have: the same size, and the
/// new one's place there before it is.
final class SetCoverPreview extends StatelessWidget {
  /// The cover of [book], asked of [covers], and [picture]; [busy] while it
  /// is on its way.
  const new({
    required this.book,
    required this.picture,
    required this.busy,
    this.covers,
    super.key,
  });

  /// The height of each.
  static const double height = 190;

  /// The book.
  final ShelfBook book;

  /// The new cover, or null.
  final EpubCoverPicture? picture;

  /// Whether a picture is on its way.
  final bool busy;

  /// Where the book's own cover is asked for.
  final BookCoverSource? covers;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    // A window narrower than the two together draws them smaller.
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _Labelled(
            label: AppStrings.epubCoverCurrent,
            child: BookCover(book: book, height: height, source: covers),
          ),
          SizedBox(
            width: 48,
            height: height,
            child: Icon(Icons.arrow_forward, color: scheme.onSurfaceVariant),
          ),
          _Labelled(
            label: AppStrings.epubCoverNew,
            child: BookCoverFrame(
              height: height,
              child: ColoredBox(
                color: scheme.surfaceContainerHighest,
                child: busy
                    ? const Center(child: CircularProgressIndicator())
                    : _new(context, scheme),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _new(BuildContext context, ColorScheme scheme) {
    final picture = this.picture;
    if (picture == null) {
      return Icon(Icons.image_outlined, color: scheme.onSurfaceVariant);
    }
    return Image.memory(
      picture.bytes,
      key: const Key('set-cover-new'),
      // Whole: what the book gets is the picture, whatever shape a tile has.
      fit: BoxFit.contain,
      cacheHeight: (height * MediaQuery.devicePixelRatioOf(context)).round(),
      gaplessPlayback: true,
      excludeFromSemantics: true,
    );
  }
}

final class _Labelled extends StatelessWidget {
  const new({required this.label, required this.child});

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: SetCoverPreview.height * BookCoverTile.aspect,
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        child,
        const SizedBox(height: 6),
        Text(
          label,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.labelMedium,
        ),
      ],
    ),
  );
}
