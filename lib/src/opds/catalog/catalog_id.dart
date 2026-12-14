import 'dart:math';

/// The identity of a new catalog: 16 hexadecimal digits (64 random bits),
/// drawn once when the catalog is added.
///
/// Random rather than counted, so two devices that add a catalog while
/// offline never mint the same one; and nothing about the catalog, so
/// renaming it or moving it to another address keeps its secret.
String newCatalogId([Random? random]) {
  final source = random ?? Random.secure();
  final digits = StringBuffer();
  for (var i = 0; i < 8; i++) {
    digits.write(source.nextInt(256).toRadixString(16).padLeft(2, '0'));
  }
  return digits.toString();
}
