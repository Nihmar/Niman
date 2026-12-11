import 'package:niman/src/opds/opds_acquisition.dart';
import 'package:niman/src/opds/opds_acquisition_kind.dart';
import 'package:niman/src/opds/opds_entry.dart';
import 'package:niman/src/opds/opds_entry_kind.dart';
import 'package:niman/src/opds/opds_format.dart';
import 'package:niman/src/opds/opds_link.dart';

/// An acquisition of [format] at [url].
OpdsAcquisition sampleAcquisition(
  Uri url, {
  OpdsFormat format = OpdsFormat.epub,
  String? type,
  List<String> indirectTypes = const [],
}) => OpdsAcquisition(
  link: OpdsLink(
    href: url.toString(),
    url: url,
    rel: OpdsAcquisitionKind.prefix,
    type: type ?? 'application/epub+zip',
  ),
  kind: OpdsAcquisitionKind.generic,
  format: format,
  indirectTypes: indirectTypes,
);

/// A publication entry by [authors] offering [acquisitions].
OpdsEntry sampleEntry({
  String id = 'urn:book:1',
  String title = 'Senilità',
  List<String> authors = const ['Italo Svevo'],
  List<OpdsAcquisition> acquisitions = const [],
}) => OpdsEntry(
  id: id,
  title: title,
  kind: OpdsEntryKind.acquisition,
  authors: authors,
  acquisitions: acquisitions,
);
