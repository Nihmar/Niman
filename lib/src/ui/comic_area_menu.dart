/// The small menu of the area drawn on a comic's page (#1420): Annotate it,
/// or copy a link to it. It hangs under the area, over the page and outside
/// its zoom, so its buttons keep their size; over the area when the area
/// is low on the page.
library;

import 'package:flutter/material.dart';
import 'package:niman/src/ui/comic_areas.dart';
import 'package:niman/src/ui/strings.dart';

/// The menu of the area in [areas], once it is drawn.
final class ComicAreaMenu extends StatelessWidget {
  /// Offers [onAnnotate] and [onCopyLink] for the area in [areas].
  const new({
    required this.areas,
    required this.onAnnotate,
    required this.onCopyLink,
    this.onRecognize,
    super.key,
  });

  /// Where the area is, and what its menu hangs from.
  final ComicAreas areas;

  /// Annotates the area.
  final VoidCallback onAnnotate;

  /// Copies a link to the area.
  final VoidCallback onCopyLink;

  /// Reads the area's text (#1479); null leaves the button out.
  final VoidCallback? onRecognize;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: areas,
    builder: (context, _) {
      final area = areas.area;
      if (area == null || !areas.selected || areas.drawing) {
        return const Positioned(left: 0, top: 0, child: SizedBox.shrink());
      }
      final below = area.bottom < 0.8;
      return Positioned(
        left: 0,
        top: 0,
        child: CompositedTransformFollower(
          link: areas.link,
          showWhenUnlinked: false,
          targetAnchor: below ? Alignment.bottomCenter : Alignment.topCenter,
          followerAnchor: below ? Alignment.topCenter : Alignment.bottomCenter,
          offset: Offset(0, below ? 8 : -8),
          child: Material(
            key: const Key('comic-area-menu'),
            elevation: 6,
            borderRadius: BorderRadius.circular(8),
            color: Theme.of(context).colorScheme.surfaceContainerHigh,
            child: Padding(
              padding: const EdgeInsets.all(4),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextButton(
                    key: const Key('comic-area-annotate'),
                    onPressed: onAnnotate,
                    child: Text(AppStrings.annotateAction),
                  ),
                  if (onRecognize != null)
                    TextButton(
                      key: const Key('comic-area-recognize'),
                      onPressed: onRecognize,
                      child: Text(AppStrings.ocrRecognizeAction),
                    ),
                  TextButton(
                    key: const Key('comic-area-link'),
                    onPressed: onCopyLink,
                    child: Text(AppStrings.comicCopyAreaLink),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    },
  );
}
