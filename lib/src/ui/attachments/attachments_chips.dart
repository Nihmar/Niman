import 'package:flutter/material.dart';
import 'package:niman/src/attachments/attachment_filter.dart';
import 'package:niman/src/ui/attachments/attachments_duplicates.dart';
import 'package:niman/src/ui/attachments/attachments_unused.dart';
import 'package:niman/src/ui/shelf/filters/shelf_chip.dart';
import 'package:niman/src/ui/strings.dart';

/// What the attachment manager lists, one chip of a row on (#1580).
final class AttachmentsChips extends StatelessWidget {
  /// The chips, that of [filter] on.
  const new({
    required this.filter,
    required this.onFilter,
    required this.unused,
    required this.duplicates,
    required this.inWindow,
    super.key,
  });

  /// The filter in force.
  final AttachmentFilter filter;

  /// Applies the filter chosen.
  final ValueChanged<AttachmentFilter> onFilter;

  /// How many files are unused, for their chip (#1581).
  final AttachmentsUnused unused;

  /// The groups of identical files, for theirs once they were looked for
  /// (#1582).
  final AttachmentsDuplicates duplicates;

  /// Whether it is a window's row, with room for all and the kinds first; a
  /// phone has them past its edge.
  final bool inWindow;

  static const List<AttachmentFilter> _kinds = [
    AttachmentFilter.images,
    AttachmentFilter.audio,
    AttachmentFilter.documents,
    AttachmentFilter.other,
  ];

  static String _label(AttachmentFilter filter) => switch (filter) {
    AttachmentFilter.all => AppStrings.shelfAll,
    AttachmentFilter.images => AppStrings.attachmentsImages,
    AttachmentFilter.audio => AppStrings.attachmentsAudio,
    AttachmentFilter.documents => AppStrings.attachmentsDocuments,
    AttachmentFilter.other => AppStrings.attachmentsOther,
    AttachmentFilter.unused => AppStrings.attachmentsUnused,
    AttachmentFilter.duplicates => AppStrings.attachmentsDuplicates,
  };

  Widget _chip(AttachmentFilter of, [int? count]) => ShelfChip(
    key: Key('attachments-filter-${of.name}'),
    label: count == null ? _label(of) : '${_label(of)} $count',
    selected: of == filter,
    onTap: () => onFilter(of),
  );

  static const EdgeInsets _around = EdgeInsets.fromLTRB(16, 4, 16, 8);

  @override
  Widget build(BuildContext context) {
    final kinds = [for (final kind in _kinds) _chip(kind)];
    final tidying = [
      if (unused.files != null)
        _chip(AttachmentFilter.unused, unused.total?.files),
      _chip(AttachmentFilter.duplicates, duplicates.report?.groups.length),
    ];
    final all = _chip(AttachmentFilter.all);
    return inWindow
        // A second line rather than a chip a mouse cannot scroll to.
        ? Padding(
            padding: _around,
            child: Wrap(
              spacing: 8,
              runSpacing: 6,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [all, ...kinds, const _Parting(), ...tidying],
            ),
          )
        : SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: _around,
            child: Row(
              spacing: 8,
              children: [all, ...tidying, const _Parting(), ...kinds],
            ),
          );
  }
}

/// The line between the kinds and what is there to tidy up.
final class _Parting extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 20,
    child: VerticalDivider(
      width: 1,
      color: Theme.of(context).colorScheme.outlineVariant,
    ),
  );
}
