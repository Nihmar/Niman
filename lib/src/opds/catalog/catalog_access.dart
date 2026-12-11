import 'package:meta/meta.dart';
import 'package:niman/src/opds/opds_credentials.dart';

/// What this device can open a catalog with (#1520): the account and the
/// certificate it trusts, as `OpdsClient` takes them.
@immutable
final class CatalogAccess {
  /// Access with [credentials] and [trustedFingerprint], either of which
  /// may be missing; [needsPassword] when the catalog has a user and this
  /// device has no password for it.
  const new({
    this.credentials,
    this.trustedFingerprint,
    this.needsPassword = false,
  });

  /// The account to answer the catalog's challenge with; null for an open
  /// catalog, and while [needsPassword].
  final OpdsCredentials? credentials;

  /// The one certificate (SHA-256) the user trusted on this device, or null.
  final String? trustedFingerprint;

  /// Whether the catalog names a user and the device has no password for
  /// it: the catalog came with the sync, or its address moved to another
  /// server. The first time it is opened it asks for one.
  final bool needsPassword;
}
