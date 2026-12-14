import 'package:flutter/foundation.dart'
    show TargetPlatform, defaultTargetPlatform;
import 'package:flutter/services.dart' show PlatformException;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:niman/src/core/logging.dart';

/// Strings kept by key in the OS secure storage: Android Keystore, Windows
/// Credential Manager, libsecret on Linux, the Keychain on Apple. The
/// sync's WebDAV password and a catalog's account both live in one.
///
/// It knows nothing of what the strings are and never logs them: the
/// caller names the keys and says what happened in its own words.
///
/// macOS: the entry goes to the data protection keychain, which needs the
/// `keychain-access-groups` entitlement that only a signed build carries.
/// A build signed ad hoc — every local `niman.sh macos` build without an
/// Apple Developer membership (docs/records/apple-platforms.md, "Builds,
/// flavors, signing") — is answered `errSecMissingEntitlement` (-34018)
/// instead, and the entry is kept in the login keychain, which needs no
/// entitlement (#1244).
final class SecureKeyStore {
  /// A store over the given storage (the platform's default when omitted),
  /// logging what it learns about the keychain to `log`.
  ///
  /// On macOS it also holds the login keychain, to fall back to: the plugin
  /// picks its options by [defaultTargetPlatform] too, so the two agree on
  /// which Mac is which.
  new({required this._log, this._storage = const FlutterSecureStorage()})
    : _loginKeychain = defaultTargetPlatform == TargetPlatform.macOS
          ? _loginKeychainOfMac
          : null;

  /// The login keychain: the same API with the data protection keychain
  /// switched off.
  static const _loginKeychainOfMac = FlutterSecureStorage(
    mOptions: MacOsOptions(usesDataProtectionKeychain: false),
  );

  final FlutterSecureStorage _storage;
  final AppLogger _log;

  /// Where a build without the entitlement stores the entry on macOS.
  final FlutterSecureStorage? _loginKeychain;

  /// Whether this build cannot reach the data protection keychain: the
  /// first write it refused, or an entry found in the login keychain. For
  /// the rest of the process the login keychain is the one used.
  bool _onLoginKeychain = false;

  /// `errSecMissingEntitlement`: the app is not signed for the keychain it
  /// asked, so no request of this build is ever answered by it.
  static const _errSecMissingEntitlement = -34018;

  /// Whether [error] is [_errSecMissingEntitlement] as the plugin reports
  /// it: every Keychain status comes back under the one code
  /// `Unexpected security result code`, the `OSStatus` in `details` and
  /// `Code: <status>, Message: …` in the message. The code alone never
  /// names it: the first fix for #1244 (0.3.3) read it there, never
  /// matched what the plugin throws, and kept the Mac without a password.
  static bool _missingEntitlement(Object error) {
    if (error is! PlatformException) return false;
    final details = error.details;
    final status = details is num
        ? details.toInt()
        : int.tryParse('${details ?? ''}'.trim());
    return status == _errSecMissingEntitlement ||
        error.code == '$_errSecMissingEntitlement' ||
        error.code == 'errSecMissingEntitlement' ||
        (error.message ?? '').contains('Code: $_errSecMissingEntitlement,');
  }

  /// The string stored under [key], or null when there is none.
  Future<String?> read(String key) async {
    final login = _loginKeychain;
    if (login == null || _onLoginKeychain) {
      return await (login ?? _storage).read(key: key);
    }
    final String? value;
    try {
      value = await _storage.read(key: key);
    } on PlatformException catch (e) {
      if (!_missingEntitlement(e)) rethrow;
      // A read is usually answered "not found" there; one refused outright
      // says the same as a refused write: this build is not signed for it.
      _onLoginKeychain = true;
      return await login.read(key: key);
    }
    if (value != null) return value;
    // Written by a build without the entitlement, or on this Mac before
    // there was one signed for the data protection keychain: the entry
    // there is the destination's, and this build keeps using that keychain.
    final stored = await login.read(key: key);
    if (stored != null) {
      _onLoginKeychain = true;
      _log.info('secret: found in the login keychain');
    }
    return stored;
  }

  /// Stores [value] under [key], replacing any previous one.
  Future<void> write(String key, String value) async {
    final login = _loginKeychain;
    if (login == null) {
      await _storage.write(key: key, value: value);
      return;
    }
    if (!_onLoginKeychain) {
      try {
        await _storage.write(key: key, value: value);
      } on PlatformException catch (e) {
        if (!_missingEntitlement(e)) rethrow;
        _onLoginKeychain = true;
        _log.warning(
          'secret: this build is not signed for the data protection '
          'keychain (${e.code}), the login keychain takes the entry',
        );
      }
    }
    if (_onLoginKeychain) await login.write(key: key, value: value);
  }

  /// Removes what is stored under [key] (no-op when there is nothing).
  Future<void> delete(String key) async {
    final login = _loginKeychain;
    if (login == null) {
      await _storage.delete(key: key);
      return;
    }
    // Both: the entry may be in either, written by this build or by one
    // signed differently, and "forget it" means forget it everywhere.
    if (!_onLoginKeychain) {
      try {
        await _storage.delete(key: key);
      } on PlatformException catch (e) {
        if (!_missingEntitlement(e)) rethrow;
        // No request of this build reaches it: do not ask again.
        _onLoginKeychain = true;
      }
    }
    await login.delete(key: key);
  }
}
