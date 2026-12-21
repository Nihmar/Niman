/// Where a book came from, as the Shelf filters by it (#1523).
library;

import 'package:meta/meta.dart';

/// One catalog, or no catalog at all.
@immutable
final class ShelfOrigin {
  /// The books downloaded from the catalog [catalogId] (`Catalog.id`).
  const new catalog(String this.catalogId);

  /// The books that came from no catalog: only in the folder.
  const new byHand() : catalogId = null;

  /// The catalog; null for the books added by hand.
  final String? catalogId;

  @override
  bool operator ==(Object other) =>
      other is ShelfOrigin && other.catalogId == catalogId;

  @override
  int get hashCode => catalogId.hashCode;
}
