import 'package:flutter/material.dart';
import 'package:niman/src/attachments/attachment_filter.dart';
import 'package:niman/src/ui/shelf/filters/shelf_chip.dart';
import 'package:niman/src/ui/strings.dart';

/// What the attachment manager lists, one chip of a row on (#1580).
final class AttachmentsChips extends StatelessWidget {
  /// The chips, that of [filter] on.
  const new({required this.filter, required this.onFilter, super.key});

  /// The filter in force.
  final AttachmentFilter filter;

  /// Applies the filter chosen.
  final ValueChanged<AttachmentFilter> onFilter;

  static const List<AttachmentFilter> _kinds = [
    AttachmentFilter.all,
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

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
    child: Row(
      spacing: 8,
      children: [
        for (final kind in _kinds)
          ShelfChip(
            key: Key('attachments-filter-${kind.name}'),
            label: _label(kind),
            selected: kind == filter,
            onTap: () => onFilter(kind),
          ),
      ],
    ),
  );
}
