import 'dart:async';

import 'package:flutter/material.dart';
import 'package:niman/src/core/logging.dart';
import 'package:niman/src/library/session.dart';
import 'package:niman/src/opds/catalog/catalog.dart';
import 'package:niman/src/opds/catalog/catalog_access.dart';
import 'package:niman/src/opds/catalog/catalog_service.dart';
import 'package:niman/src/ui/shelf/catalog_dialog.dart';
import 'package:niman/src/ui/shelf/catalog_password_dialog.dart';
import 'package:niman/src/ui/shelf/catalog_probe_fn.dart';
import 'package:niman/src/ui/shelf/shelf_catalogs.dart';
import 'package:niman/src/ui/shelf/shelf_offer.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:niman/src/ui/sync/sync_settings_dialogs.dart';

/// What the Shelf does to a library's catalogs (#1520, #1523): add one,
/// change or remove it, ask for the password this device lacks, trust the
/// certificate its server presents. Each opens the dialog it needs and
/// writes through the [ShelfCatalogs]' service.
final class CatalogActions {
  /// The actions over [catalogs], in [session]'s library.
  ///
  /// [probe] stands in for the service's when given: a test answers each
  /// result of trying an address.
  new({required this.session, required this.catalogs, this.probe});

  /// What tries an address, when it is not the service's own.
  final CatalogProbeFn? probe;

  /// The open library: where the Shelf is offered once a catalog is added.
  final LibrarySession session;

  /// The catalogs, read again after each change.
  final ShelfCatalogs catalogs;

  static const AppLogger _log = AppLogger(name: 'shelf');

  CatalogService? get _service => catalogs.service;

  /// Adds a catalog through the dialog; the one added, or null. The first
  /// one offers the Shelf in the navigation, where it starts hidden.
  Future<Catalog?> add(BuildContext context) async {
    final service = _service;
    if (service == null) return null;
    final result = await showCatalogDialog(
      context,
      service: service,
      probe: probe,
      existing: catalogs.catalogs,
    );
    final found = result?.found;
    if (result == null || found == null) return null;
    try {
      final catalog = await service.add(
        found,
        name: result.name,
        password: result.password,
      );
      await catalogs.reload();
      if (context.mounted) {
        // The seam for the first book (#1522) is the same call.
        unawaited(offerShelf(context, session));
      }
      return catalog;
    } on Object catch (error) {
      if (context.mounted) _failed(context, error);
      return null;
    }
  }

  /// Changes [catalog] through the dialog.
  Future<void> edit(BuildContext context, Catalog catalog) async {
    final service = _service;
    if (service == null) return;
    final access = await service.access(catalog);
    if (!context.mounted) return;
    final result = await showCatalogDialog(
      context,
      service: service,
      probe: probe,
      edit: catalog,
      access: access,
    );
    if (result == null) return;
    try {
      await service.update(
        catalog.id,
        name: result.name,
        url: result.address,
        user: result.user,
        password: result.password,
        trustedFingerprint: result.trustedFingerprint,
      );
      await catalogs.reload();
    } on Object catch (error) {
      if (context.mounted) _failed(context, error);
    }
  }

  /// Removes [catalog] after asking; the library loses it on every device
  /// and this one loses its secret. True when it went.
  Future<bool> remove(BuildContext context, Catalog catalog) async {
    final service = _service;
    if (service == null) return false;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        key: const Key('catalog-remove-dialog'),
        title: Text(AppStrings.catalogRemoveTitle(catalog.name)),
        content: Text(AppStrings.catalogRemoveBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(AppStrings.actionCancel),
          ),
          TextButton(
            key: const Key('catalog-remove-confirm'),
            onPressed: () => Navigator.pop(context, true),
            child: Text(AppStrings.catalogRemove),
          ),
        ],
      ),
    );
    if (confirmed != true) return false;
    try {
      await service.remove(catalog.id);
      await catalogs.reload();
      return true;
    } on Object catch (error) {
      if (context.mounted) _failed(context, error);
      return false;
    }
  }

  /// What this device opens [catalog] with; the password is asked for when
  /// the device has none. Null when it was not given.
  Future<CatalogAccess?> access(BuildContext context, Catalog catalog) async {
    final service = _service;
    if (service == null) return null;
    final access = await service.access(catalog);
    if (!access.needsPassword) return access;
    if (!context.mounted || !await askPassword(context, catalog)) return null;
    return await service.access(catalog);
  }

  /// Asks for [catalog]'s password and keeps the one it took. True when
  /// there is a new one.
  Future<bool> askPassword(BuildContext context, Catalog catalog) async {
    final service = _service;
    if (service == null) return false;
    final access = await service.access(catalog);
    if (!context.mounted) return false;
    final password = await showCatalogPasswordDialog(
      context,
      service: service,
      probe: probe,
      catalog: catalog,
      trustedFingerprint: access.trustedFingerprint,
    );
    if (password == null) return false;
    try {
      await service.update(catalog.id, password: password);
      return true;
    } on Object catch (error) {
      if (context.mounted) _failed(context, error);
      return false;
    }
  }

  /// Trusts the certificate [host] presented, by its [fingerprint], for
  /// [catalog] on this device; true when the user did.
  Future<bool> trustCertificate(
    BuildContext context,
    Catalog catalog, {
    required String host,
    required String fingerprint,
  }) async {
    final service = _service;
    if (service == null) return false;
    final trusted = await confirmSyncCertificateTrust(
      context,
      host: host,
      fingerprint: fingerprint,
    );
    if (!trusted) return false;
    try {
      await service.update(catalog.id, trustedFingerprint: fingerprint);
      return true;
    } on Object catch (error) {
      if (context.mounted) _failed(context, error);
      return false;
    }
  }

  void _failed(BuildContext context, Object error) {
    // The type only: a failure's text may carry an address.
    _log.warning('catalog change failed (${error.runtimeType})');
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(AppStrings.syncSaveFailed)));
  }
}
