/// Reading the dates a feed writes.
library;

/// The date [text] writes, or null: RFC 3339, or a bare date. A time with no
/// zone (Kavita and .NET servers write them) is taken as UTC, so the same
/// feed reads the same on every device.
DateTime? parseOpdsDate(String? text) {
  final value = text?.trim() ?? '';
  if (value.isEmpty) return null;
  final zoned = RegExp(r'(Z|[+-]\d{2}:?\d{2})$', caseSensitive: false);
  final bare = RegExp(r'^\d{4}-\d{2}-\d{2}$');
  final withZone = bare.hasMatch(value) || zoned.hasMatch(value)
      ? value
      : '${value}Z';
  return DateTime.tryParse(
    bare.hasMatch(value) ? '${value}T00:00:00Z' : withZone,
  );
}
