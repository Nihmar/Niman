import 'dart:async';

import 'package:flutter/material.dart';
import 'package:niman/src/opds/catalog/catalog.dart';
import 'package:niman/src/opds/catalog/catalog_probe_result.dart';
import 'package:niman/src/opds/catalog/catalog_service.dart';
import 'package:niman/src/ui/shelf/catalog_probe_fn.dart';
import 'package:niman/src/ui/shelf/catalog_probe_text.dart';
import 'package:niman/src/ui/strings.dart';

/// Asks for the password of [catalog] (#1520): the library carries the
/// catalog to another device, and the password stayed on the first. The
/// password is tried before it is kept: it resolves to one the catalog took
/// (an empty one is a password), or to null when the dialog is cancelled.
Future<String?> showCatalogPasswordDialog(
  BuildContext context, {
  required CatalogService service,
  required Catalog catalog,
  CatalogProbeFn? probe,
  String? trustedFingerprint,
}) => showDialog<String>(
  context: context,
  builder: (context) => CatalogPasswordDialog(
    probe: probe ?? service.probe,
    catalog: catalog,
    trustedFingerprint: trustedFingerprint,
  ),
);

/// The dialog asking for [catalog]'s password, trying it through [probe].
final class CatalogPasswordDialog extends StatefulWidget {
  /// Asks for the password of [catalog]; [trustedFingerprint] is the
  /// certificate this device trusts for it.
  const new({
    required this.probe,
    required this.catalog,
    this.trustedFingerprint,
    super.key,
  });

  /// What tries the password.
  final CatalogProbeFn probe;

  /// The catalog.
  final Catalog catalog;

  /// The certificate trusted for it, if any.
  final String? trustedFingerprint;

  @override
  State<CatalogPasswordDialog> createState() => _CatalogPasswordDialogState();
}

final class _CatalogPasswordDialogState extends State<CatalogPasswordDialog> {
  final TextEditingController _password = TextEditingController();
  bool _hidden = true;
  bool _trying = false;
  String? _problem;

  @override
  void dispose() {
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    // A catalog may ask for the account with the password left blank.
    final password = _password.text;
    setState(() {
      _trying = true;
      _problem = null;
    });
    final catalog = widget.catalog;
    final result = await widget.probe(
      catalog.url,
      user: catalog.user,
      password: password,
      trustedFingerprint: widget.trustedFingerprint,
    );
    if (!mounted) return;
    if (result is CatalogFound) {
      Navigator.pop(context, password);
      return;
    }
    setState(() {
      _trying = false;
      _problem = catalogProbeText(result).message;
    });
  }

  @override
  Widget build(BuildContext context) {
    final catalog = widget.catalog;
    return AlertDialog(
      key: const Key('catalog-password-dialog'),
      title: Text(AppStrings.catalogPasswordTitle(catalog.name)),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(AppStrings.catalogPasswordPrompt(catalog.user)),
          const SizedBox(height: 12),
          TextField(
            key: const Key('catalog-password-field'),
            controller: _password,
            autofocus: true,
            obscureText: _hidden,
            autocorrect: false,
            enableSuggestions: false,
            onSubmitted: (_) => unawaited(_submit()),
            decoration: InputDecoration(
              labelText: AppStrings.syncPasswordLabel,
              errorText: _problem,
              suffixIcon: IconButton(
                tooltip: _hidden
                    ? AppStrings.syncShowPassword
                    : AppStrings.syncHidePassword,
                icon: Icon(
                  _hidden
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                ),
                onPressed: () => setState(() => _hidden = !_hidden),
              ),
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          key: const Key('catalog-password-cancel'),
          onPressed: () => Navigator.pop(context),
          child: Text(AppStrings.actionCancel),
        ),
        FilledButton(
          key: const Key('catalog-password-ok'),
          onPressed: _trying ? null : () => unawaited(_submit()),
          child: Text(AppStrings.actionOk),
        ),
      ],
    );
  }
}
