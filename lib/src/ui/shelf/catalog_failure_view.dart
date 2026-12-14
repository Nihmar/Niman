import 'package:flutter/material.dart';
import 'package:niman/src/opds/opds_failure.dart';
import 'package:niman/src/ui/shelf/catalog_probe_text.dart';
import 'package:niman/src/ui/strings.dart';

/// A feed that could not be read (#1521): what went wrong, and what to do
/// about it — enter the password again, trust the certificate, retry.
final class CatalogFailureView extends StatelessWidget {
  /// The view of [failure]; [onRetry] reads the feed again. [onAuth], with
  /// [authLabel], answers a refused or missing account.
  const new({
    required this.failure,
    required this.onRetry,
    this.onAuth,
    this.authLabel,
    this.onTrust,
    super.key,
  });

  /// What went wrong.
  final OpdsFailure failure;

  /// Reads the feed again.
  final VoidCallback onRetry;

  /// What to do about an account that is missing or refused.
  final VoidCallback? onAuth;

  /// The label of [onAuth].
  final String? authLabel;

  /// Trusts the certificate [failure] reports.
  final VoidCallback? onTrust;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final text = catalogFailureText(failure);
    final fingerprint = switch (failure) {
      OpdsCertificateFailure(:final fingerprint) => fingerprint,
      _ => null,
    };
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          key: const Key('catalog-failure'),
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(text.icon, size: 36, color: theme.colorScheme.error),
            const SizedBox(height: 12),
            Text(
              text.message,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleSmall,
            ),
            if (text.detail case final detail?)
              Text(
                detail,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodySmall,
              ),
            if (fingerprint != null) ...[
              const SizedBox(height: 8),
              SelectableText(
                fingerprint,
                style: theme.textTheme.bodySmall?.copyWith(
                  fontFamily: 'monospace',
                ),
              ),
            ],
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              alignment: WrapAlignment.center,
              children: [
                if (onAuth != null && authLabel != null)
                  FilledButton(
                    key: const Key('catalog-failure-auth'),
                    onPressed: onAuth,
                    child: Text(authLabel!),
                  ),
                if (onTrust != null && fingerprint != null)
                  FilledButton.icon(
                    key: const Key('catalog-failure-trust'),
                    onPressed: onTrust,
                    icon: const Icon(Icons.verified_user_outlined),
                    label: Text(AppStrings.syncCertTrustAction),
                  ),
                OutlinedButton(
                  key: const Key('catalog-failure-retry'),
                  onPressed: onRetry,
                  child: Text(AppStrings.actionRetry),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
