import 'package:flutter/material.dart';
import 'package:niman/src/opds/opds_acquisition.dart';
import 'package:niman/src/opds/opds_entry.dart';
import 'package:niman/src/ui/shelf/catalog_format_text.dart';
import 'package:niman/src/ui/strings.dart';

/// The formats a book is offered in (#1521, mockups D3 and P2): one is
/// chosen, EPUB first; a format Niman cannot open is listed and disabled
/// and says why.
final class CatalogFormatList extends StatelessWidget {
  /// The [formats] of a book, [selected] being the index chosen.
  const new({
    required this.formats,
    required this.selected,
    required this.onSelect,
    super.key,
  });

  /// The book's acquisitions.
  final List<OpdsAcquisition> formats;

  /// The index chosen, or null when none can be.
  final int? selected;

  /// Chooses the format at an index.
  final ValueChanged<int> onSelect;

  /// The index of the format to start with: the first EPUB that opens, else
  /// the first that opens, else none.
  static int? preselected(List<OpdsAcquisition> formats) {
    int? first;
    for (var i = 0; i < formats.length; i++) {
      if (!formats[i].isOpenable) continue;
      if (catalogFormatLabel(formats[i]) == 'EPUB') return i;
      first ??= i;
    }
    return first;
  }

  /// The format [entry]'s row and its page download unless another is
  /// chosen: [preselected] of its acquisitions, or null when none opens.
  static OpdsAcquisition? preselectedOf(OpdsEntry entry) {
    final index = preselected(entry.acquisitions);
    return index == null ? null : entry.acquisitions[index];
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 4),
          child: Text(
            AppStrings.catalogFormats,
            style: theme.textTheme.labelMedium,
          ),
        ),
        for (var i = 0; i < formats.length; i++) _tile(context, i, formats[i]),
      ],
    );
  }

  Widget _tile(BuildContext context, int i, OpdsAcquisition format) {
    final openable = format.isOpenable;
    final length = format.link.length;
    return ListTile(
      key: Key('catalog-format-$i'),
      contentPadding: EdgeInsets.zero,
      enabled: openable,
      selected: selected == i,
      leading: Icon(
        selected == i
            ? Icons.radio_button_checked
            : Icons.radio_button_unchecked,
      ),
      title: Text(catalogFormatLabel(format)),
      subtitle: openable
          ? null
          : Text(
              format.isProtected
                  ? AppStrings.catalogStateDrm
                  : AppStrings.catalogFormatNoOpen,
            ),
      trailing: openable && length != null
          ? Text(catalogSizeText(length))
          : null,
      onTap: openable ? () => onSelect(i) : null,
    );
  }
}
