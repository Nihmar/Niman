import 'package:niman/src/opds/catalog/catalog_probe_result.dart';

/// What tries a catalog's address (#1520): `CatalogService.probe`. The
/// dialogs take it as a function so that a test answers each result.
typedef CatalogProbeFn = Future<CatalogProbeResult> Function(
  String typed, {
  String user,
  String? password,
  String? trustedFingerprint,
});
