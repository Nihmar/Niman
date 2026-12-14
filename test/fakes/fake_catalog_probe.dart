import 'package:niman/src/opds/catalog/catalog_address.dart';
import 'package:niman/src/opds/catalog/catalog_probe_result.dart';

/// A probe a test answers (#1520): the result it gives for an address, and
/// what it was asked.
final class FakeCatalogProbe {
  /// What [call] answers with, by what it is asked: the user typed and the
  /// certificate trusted.
  CatalogProbeResult Function(
    CatalogAddress address,
    String user,
    String? password,
    String? trusted,
  )
  answer = _found;

  /// Every try: address as typed, user, password, trusted certificate.
  final List<({String typed, String user, String? password, String? trusted})>
  tries = [];

  /// Tries [typed], as `CatalogService.probe` does.
  Future<CatalogProbeResult> call(
    String typed, {
    String user = '',
    String? password,
    String? trustedFingerprint,
  }) async {
    tries.add((
      typed: typed,
      user: user,
      password: password,
      trusted: trustedFingerprint,
    ));
    final CatalogAddress address;
    try {
      address = CatalogAddress.parse(typed);
    } on CatalogAddressException catch (e) {
      return CatalogInvalidAddress(e.problem);
    }
    return answer(address, user, password, trustedFingerprint);
  }

  static CatalogProbeResult _found(
    CatalogAddress address,
    String user,
    String? password,
    String? trusted,
  ) => CatalogFound(
    address: address,
    title: 'calibre-web',
    credentialsNeeded: user.isNotEmpty,
    searchable: true,
    user: user,
    trustedFingerprint: trusted,
  );
}
