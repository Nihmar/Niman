/// How the builder shows and reads the value of a pie slice (#1415).
library;

/// [value] as a person writes it: no `.0` on a whole number.
String formatSliceValue(double value) {
  if (value.isFinite && value == value.roundToDouble() && value.abs() < 1e15) {
    return value.toInt().toString();
  }
  return value.toString();
}

/// What [text] says as a number, a comma counting as a point, or null when
/// it is not one.
double? parseSliceValue(String text) {
  final value = double.tryParse(text.trim().replaceAll(',', '.'));
  return value != null && value.isFinite ? value : null;
}

/// The sum of the [values] that count (above zero), as it is shown.
String formatSliceTotal(Iterable<double> values) {
  var sum = 0.0;
  for (final value in values) {
    if (value.isFinite && value > 0) sum += value;
  }
  // Binary sums of decimals drift; the digits shown are the ones typed.
  return formatSliceValue(double.parse(sum.toStringAsFixed(6)));
}
