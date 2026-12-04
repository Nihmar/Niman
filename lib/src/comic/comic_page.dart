/// A page of a comic archive (#1420).
library;

import 'package:meta/meta.dart';

/// An image of a comic archive that is read as a page: where it is in the
/// archive, and what the archive declares of it.
@immutable
final class ComicPage {
  /// A page.
  const new({required this.name, required this.size, this.crc32});

  /// Its path in the archive, `/`-separated.
  final String name;

  /// Its size once unpacked, as the archive declares it.
  final int size;

  /// Its CRC-32, when the archive holds one.
  final int? crc32;

  @override
  bool operator ==(Object other) =>
      other is ComicPage &&
      other.name == name &&
      other.size == size &&
      other.crc32 == crc32;

  @override
  int get hashCode => Object.hash(name, size, crc32);
}
