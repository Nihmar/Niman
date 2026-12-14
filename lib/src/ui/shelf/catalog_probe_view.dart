import 'package:flutter/material.dart';
import 'package:niman/src/opds/catalog/catalog_probe_result.dart';
import 'package:niman/src/ui/shelf/catalog_probe_text.dart';
import 'package:niman/src/ui/strings.dart';

/// What trying a catalog's address found, as the Add catalog dialog shows
/// it (#1520): a line, and for a certificate the device cannot verify its
/// fingerprint and the sync's **Trust this certificate**.
final class CatalogProbeView extends StatelessWidget {
  /// The answer [result]; [onTrust] trusts the certificate it reports.
  const new({required this.result, required this.onTrust, super.key});

  /// What the address turned out to be.
  final CatalogProbeResult result;

  /// Trusts the certificate [result] reports; null while something else
  /// runs.
  final VoidCallback? onTrust;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final text = catalogProbeText(result);
    final colour = text.ok ? scheme.primary : scheme.error;
    final fingerprint = switch (result) {
      CatalogUntrustedCertificate(:final fingerprint) => fingerprint,
      _ => null,
    };
    return Card.filled(
      key: const Key('catalog-probe-result'),
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(text.icon, color: colour),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(text.message, style: theme.textTheme.titleSmall),
                  if (text.detail case final detail?)
                    Text(
                      detail,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  if (fingerprint != null) ...[
                    const SizedBox(height: 6),
                    SelectableText(
                      fingerprint,
                      key: const Key('catalog-fingerprint'),
                      style: theme.textTheme.bodySmall?.copyWith(
                        fontFamily: 'monospace',
                      ),
                    ),
                    const SizedBox(height: 6),
                    FilledButton.icon(
                      key: const Key('catalog-trust-certificate'),
                      onPressed: onTrust,
                      icon: const Icon(Icons.verified_user_outlined),
                      label: Text(AppStrings.syncCertTrustAction),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
