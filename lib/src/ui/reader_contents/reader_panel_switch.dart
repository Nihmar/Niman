/// The switch between a file's contents and its bookmarks, in the place of the
/// panel's title (#1573).
library;

import 'package:flutter/material.dart';
import 'package:niman/src/ui/reader_contents/reader_contents.dart';
import 'package:niman/src/ui/strings.dart';

/// Shows which of the two is listed, [part], and changes it. A name too long
/// for its half is set smaller, rather than cut.
final class ReaderPanelSwitch extends StatelessWidget {
  /// The switch at [part].
  const new({required this.part, required this.onPick, super.key});

  /// What is listed.
  final ReaderPanelPart part;

  /// Lists the other.
  final ValueChanged<ReaderPanelPart> onPick;

  @override
  Widget build(BuildContext context) => SegmentedButton<ReaderPanelPart>(
    key: const Key('reader-panel-switch'),
    showSelectedIcon: false,
    expandedInsets: EdgeInsets.zero,
    style: SegmentedButton.styleFrom(
      visualDensity: VisualDensity.compact,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      textStyle: Theme.of(context).textTheme.labelMedium,
    ),
    segments: [
      _segment(ReaderPanelPart.contents, AppStrings.outlineTooltip),
      _segment(ReaderPanelPart.bookmarks, AppStrings.bookmarks),
    ],
    selected: {part},
    onSelectionChanged: (picked) => onPick(picked.single),
  );

  static ButtonSegment<ReaderPanelPart> _segment(
    ReaderPanelPart part,
    String name,
  ) => ButtonSegment(
    value: part,
    label: FittedBox(
      key: Key('reader-panel-${part.name}'),
      fit: BoxFit.scaleDown,
      child: Text(name, maxLines: 1, softWrap: false),
    ),
  );
}
