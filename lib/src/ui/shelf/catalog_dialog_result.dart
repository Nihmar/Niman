import 'package:meta/meta.dart';
import 'package:niman/src/opds/catalog/catalog_probe_result.dart';

/// What the Add catalog dialog hands back (#1520): a catalog tried and
/// found to add, or the changes to one that exists.
@immutable
final class CatalogDialogResult {
  /// The dialog's answer; [found] is the probe that made a new catalog
  /// worth adding, and null when an existing one is saved.
  const new({
    required this.address,
    required this.name,
    required this.user,
    this.password,
    this.trustedFingerprint,
    this.found,
  });

  /// The address as it was typed.
  final String address;

  /// The name, empty for the feed's own title.
  final String name;

  /// The user name, empty for none.
  final String user;

  /// The password to keep: the one typed; empty when a user is given and the
  /// box was left empty, which is an account with an empty password (for an
  /// edit, only when the user changed: the old user's password is not the
  /// new one's); null for none, and for an edit that keeps the device's.
  final String? password;

  /// The certificate trusted in the dialog, or null.
  final String? trustedFingerprint;

  /// The catalog found, for an addition.
  final CatalogFound? found;
}
