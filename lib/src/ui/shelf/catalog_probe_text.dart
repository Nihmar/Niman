import 'package:flutter/material.dart';
import 'package:niman/src/opds/catalog/catalog_address.dart';
import 'package:niman/src/opds/catalog/catalog_probe_result.dart';
import 'package:niman/src/opds/opds_failure.dart';
import 'package:niman/src/ui/strings.dart';

/// What trying a catalog's address found, in words (#1520): the line the
/// dialog shows, the icon beside it, and the detail under it, if any.
typedef CatalogProbeText = ({
  IconData icon,
  bool ok,
  String message,
  String? detail,
});

/// [result] in the language in use.
CatalogProbeText catalogProbeText(CatalogProbeResult result) =>
    switch (result) {
      CatalogFound(:final title, :final credentialsNeeded) => (
        icon: Icons.check_circle_outline,
        ok: true,
        message: credentialsNeeded
            ? AppStrings.catalogFoundAccount(title)
            : AppStrings.catalogFound(title),
        detail: null,
      ),
      CatalogNeedsCredentials() => (
        icon: Icons.lock_outline,
        ok: false,
        message: AppStrings.catalogNeedsCredentials,
        detail: null,
      ),
      CatalogCredentialsRefused() => (
        icon: Icons.lock_outline,
        ok: false,
        message: AppStrings.catalogCredentialsRefused,
        detail: null,
      ),
      CatalogUntrustedCertificate() => (
        icon: Icons.gpp_maybe_outlined,
        ok: false,
        message: AppStrings.syncTestCertificate,
        detail: AppStrings.syncTestCertificateHint,
      ),
      CatalogNotOpds(:final detail) => (
        icon: Icons.error_outline,
        ok: false,
        message: AppStrings.catalogNotOpds,
        detail: detail,
      ),
      CatalogNotFound() => (
        icon: Icons.error_outline,
        ok: false,
        message: AppStrings.catalogNotFound,
        detail: null,
      ),
      CatalogUnreachable(:final detail) => (
        icon: Icons.cloud_off_outlined,
        ok: false,
        message: AppStrings.catalogUnreachable,
        detail: detail,
      ),
      CatalogInvalidAddress(:final problem) => (
        icon: Icons.error_outline,
        ok: false,
        message: switch (problem) {
          CatalogAddressProblem.empty => AppStrings.catalogAddressEmpty,
          CatalogAddressProblem.unsupportedScheme =>
            AppStrings.catalogAddressScheme,
          CatalogAddressProblem.hasCredentials =>
            AppStrings.catalogAddressCredentials,
          CatalogAddressProblem.invalid => AppStrings.catalogAddressInvalid,
        },
        detail: null,
      ),
    };

/// [failure] in plain words (#1521), in the shape the Add catalog dialog's
/// probe uses.
CatalogProbeText catalogFailureText(OpdsFailure failure) => switch (failure) {
  OpdsAuthFailure(unsupportedSignIn: true) => (
    icon: Icons.lock_outline,
    ok: false,
    message: AppStrings.catalogNotOpds,
    detail: CatalogNotOpds.unsupportedSignIn,
  ),
  OpdsAuthFailure(:final credentialsSent) => (
    icon: Icons.lock_outline,
    ok: false,
    message: credentialsSent
        ? AppStrings.catalogCredentialsRefused
        : AppStrings.catalogNeedsCredentials,
    detail: null,
  ),
  OpdsCertificateFailure() => (
    icon: Icons.gpp_maybe_outlined,
    ok: false,
    message: AppStrings.syncTestCertificate,
    detail: AppStrings.syncTestCertificateHint,
  ),
  OpdsNotFound() => (
    icon: Icons.error_outline,
    ok: false,
    message: AppStrings.catalogNotFound,
    detail: null,
  ),
  OpdsNetworkFailure() => (
    icon: Icons.cloud_off_outlined,
    ok: false,
    message: AppStrings.catalogUnreachable,
    detail: null,
  ),
  OpdsProtocolFailure() || OpdsParseFailure() => (
    icon: Icons.error_outline,
    ok: false,
    message: AppStrings.catalogNotOpds,
    detail: null,
  ),
  OpdsStorageFailure(:final diskFull) => (
    icon: Icons.sd_storage_outlined,
    ok: false,
    message: diskFull
        ? AppStrings.catalogStorageFull
        : AppStrings.catalogStorageFailed,
    detail: null,
  ),
};

/// Why a book was not downloaded, in words: [catalogFailureText]'s, but for
/// an answer that was no book.
String downloadFailureReason(OpdsFailure failure) => switch (failure) {
  OpdsProtocolFailure() ||
  OpdsParseFailure() => AppStrings.catalogDownloadNotBook,
  _ => catalogFailureText(failure).message,
};
