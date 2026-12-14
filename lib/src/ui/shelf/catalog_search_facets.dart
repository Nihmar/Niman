import 'package:flutter/material.dart';
import 'package:niman/src/opds/opds_facet.dart';
import 'package:niman/src/opds/opds_facet_group.dart';
import 'package:niman/src/ui/strings.dart';

/// The catalog's search and the facets of the feed on screen (#1521): the
/// field is there on every feed and disabled where the catalog cannot be
/// searched, and the chips are the entries and filters the server offers,
/// nothing the app makes up.
final class CatalogSearchFacets extends StatefulWidget {
  /// The search over a catalog that can be searched or not, and the
  /// [facets] of the feed.
  const new({
    required this.canSearch,
    required this.onSearch,
    required this.facets,
    required this.onFacet,
    super.key,
  });

  /// Whether a feed here can be searched.
  final bool canSearch;

  /// Searches the terms typed.
  final ValueChanged<String> onSearch;

  /// The facets, in their groups.
  final List<OpdsFacetGroup> facets;

  /// Chooses a facet.
  final ValueChanged<OpdsFacet> onFacet;

  @override
  State<CatalogSearchFacets> createState() => _CatalogSearchFacetsState();
}

final class _CatalogSearchFacetsState extends State<CatalogSearchFacets> {
  final TextEditingController _terms = TextEditingController();

  @override
  void dispose() {
    _terms.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
          child: TextField(
            key: const Key('catalog-search'),
            controller: _terms,
            enabled: widget.canSearch,
            textInputAction: TextInputAction.search,
            onSubmitted: widget.onSearch,
            decoration: InputDecoration(
              isDense: true,
              prefixIcon: const Icon(Icons.search),
              hintText: AppStrings.catalogSearchHint,
              border: const OutlineInputBorder(),
            ),
          ),
        ),
        for (var g = 0; g < widget.facets.length; g++)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: Wrap(
              spacing: 8,
              runSpacing: 4,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(widget.facets[g].name, style: theme.textTheme.labelMedium),
                for (var i = 0; i < widget.facets[g].facets.length; i++)
                  ChoiceChip(
                    key: Key('catalog-facet-$g-$i'),
                    label: Text(widget.facets[g].facets[i].title),
                    selected: widget.facets[g].facets[i].isActive,
                    onSelected: (_) =>
                        widget.onFacet(widget.facets[g].facets[i]),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}
