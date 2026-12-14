import 'package:niman/src/opds/opds_acquisition.dart';
import 'package:niman/src/opds/opds_format.dart';
import 'package:niman/src/ui/strings.dart';

/// [acquisition]'s format as a short label (#1521): `EPUB`, `PDF`, `CBZ`;
/// a format the app has no name for says its media type.
String catalogFormatLabel(OpdsAcquisition acquisition) {
  if (acquisition.format != OpdsFormat.other) {
    return acquisition.format.name.toUpperCase();
  }
  final type = acquisition.link.type ?? '';
  final slash = type.indexOf('/');
  return (slash < 0 ? type : type.substring(slash + 1)).toUpperCase();
}

/// [bytes] as a size: `412 KB`, `1.8 MB`.
String catalogSizeText(int bytes) {
  if (bytes < 1000) return '$bytes B';
  if (bytes < 1000 * 1000) return '${(bytes / 1000).round()} KB';
  final mb = (bytes / (1000 * 1000)).toStringAsFixed(1);
  return '${AppStrings.decimal(mb)} MB';
}
