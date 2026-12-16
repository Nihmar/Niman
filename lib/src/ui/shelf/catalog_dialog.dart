import 'dart:async';

import 'package:flutter/material.dart';
import 'package:niman/src/opds/catalog/catalog.dart';
import 'package:niman/src/opds/catalog/catalog_access.dart';
import 'package:niman/src/opds/catalog/catalog_address.dart';
import 'package:niman/src/opds/catalog/catalog_probe_result.dart';
import 'package:niman/src/opds/catalog/catalog_service.dart';
import 'package:niman/src/opds/catalog/public_catalog.dart';
import 'package:niman/src/ui/shelf/catalog_dialog_result.dart';
import 'package:niman/src/ui/shelf/catalog_probe_fn.dart';
import 'package:niman/src/ui/shelf/catalog_probe_view.dart';
import 'package:niman/src/ui/shelf/catalog_public_list.dart';
import 'package:niman/src/ui/shelf/public_catalogs.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:niman/src/ui/sync/sync_settings_dialogs.dart';

/// Asks for a catalog (#1520, mockup D4): its address, name, user and
/// password. **Try** reads the root feed and says what it found, and **Add**
/// keeps the catalog once it is found. With [edit] it changes that catalog
/// instead, and a password left empty is the one the device keeps.
///
/// [access] is what the device holds for [edit], so that trying an address
/// that has not changed does not ask for the password again.
///
/// A new catalog is also offered the public catalogs, each added with one
/// tap (#1527); [existing] are the library's own, which say they are there.
Future<CatalogDialogResult?> showCatalogDialog(
  BuildContext context, {
  required CatalogService service,
  CatalogProbeFn? probe,
  Catalog? edit,
  CatalogAccess? access,
  List<Catalog> existing = const [],
}) => showDialog<CatalogDialogResult>(
  context: context,
  builder: (context) => CatalogDialog(
    probe: probe ?? service.probe,
    edit: edit,
    access: access,
    existing: existing,
  ),
);

/// The Add catalog dialog.
final class CatalogDialog extends StatefulWidget {
  /// A dialog that tries addresses through [probe].
  const new({
    required this.probe,
    this.edit,
    this.access,
    this.existing = const [],
    this.offered,
    super.key,
  });

  /// What tries an address.
  final CatalogProbeFn probe;

  /// The catalogs the library has, which the public ones say they are among.
  final List<Catalog> existing;

  /// The public catalogs offered, [publicCatalogs] when null.
  final List<PublicCatalog>? offered;

  /// The catalog being changed, or null for a new one.
  final Catalog? edit;

  /// What the device holds for [edit].
  final CatalogAccess? access;

  @override
  State<CatalogDialog> createState() => _CatalogDialogState();
}

typedef _Tried = ({
  String address,
  String user,
  String password,
  String? trusted,
});

final class _CatalogDialogState extends State<CatalogDialog> {
  late final TextEditingController _address = TextEditingController(
    text: widget.edit?.url ?? '',
  );
  late final TextEditingController _name = TextEditingController(
    text: widget.edit?.name ?? '',
  );
  late final TextEditingController _user = TextEditingController(
    text: widget.edit?.user ?? '',
  );
  final TextEditingController _password = TextEditingController();
  bool _hidden = true;
  bool _trying = false;
  CatalogProbeResult? _result;
  _Tried? _tried;
  String _autoName = '';
  String? _trusted;
  bool _trustedHere = false;
  String? _publicTrying;
  CatalogProbeResult? _publicFailure;

  @override
  void initState() {
    super.initState();
    for (final box in [_address, _name, _user, _password]) {
      box.addListener(_changed);
    }
  }

  @override
  void dispose() {
    for (final box in [_address, _name, _user, _password]) {
      box
        ..removeListener(_changed)
        ..dispose();
    }
    super.dispose();
  }

  void _changed() => setState(() {});

  bool get _editing => widget.edit != null;

  /// Whether [address] is the origin the catalog being edited was at: what
  /// the device holds for it is good there and nowhere else.
  bool _sameOrigin(String address) {
    final edit = widget.edit;
    if (edit == null) return false;
    try {
      return Catalog.originOf(CatalogAddress.parse(address).uri) == edit.origin;
    } on CatalogAddressException {
      return false;
    }
  }

  String? _trustedFor(String address) => _trustedHere
      ? _trusted
      : _sameOrigin(address)
      ? widget.access?.trustedFingerprint
      : null;

  _Tried get _now {
    final address = _address.text.trim();
    return (
      address: address,
      user: _user.text.trim(),
      password: _password.text,
      trusted: _trustedFor(address),
    );
  }

  bool get _plain {
    try {
      return CatalogAddress.parse(_address.text).isPlain;
    } on CatalogAddressException {
      return false;
    }
  }

  /// The password the user means: the one typed; else an empty one when a
  /// user is given and it is not the one the catalog being edited has (the
  /// device's password is that user's, not another's); else null, which for
  /// an edit is the device's.
  String? _meant(_Tried now) {
    if (now.password.isNotEmpty) return now.password;
    if (now.user.isEmpty) return null;
    return widget.edit?.user == now.user ? null : '';
  }

  Future<CatalogProbeResult> _try() async {
    final now = _now;
    setState(() => _trying = true);
    final stored = widget.access?.credentials;
    final password =
        _meant(now) ??
        (_sameOrigin(now.address) && stored?.username == now.user
            ? stored?.password
            : null);
    final result = await widget.probe(
      now.address,
      user: now.user,
      password: password,
      trustedFingerprint: now.trusted,
    );
    if (!mounted) return result;
    setState(() {
      _trying = false;
      _result = result;
      _tried = now;
      final title = switch (result) {
        CatalogFound(:final title) => title.trim(),
        CatalogNeedsCredentials(:final title) => title?.trim(),
        _ => null,
      };
      if (title != null &&
          title.isNotEmpty &&
          (_name.text.trim().isEmpty || _name.text == _autoName)) {
        _autoName = title;
        _name.text = _autoName;
      }
    });
    return result;
  }

  /// Tries the public catalog [entry] and, found, adds it: the dialog closes
  /// with it as it does for an address typed. A failure is said under the
  /// list, as Try's is under the address.
  Future<void> _addPublic(PublicCatalog entry) async {
    setState(() {
      _trying = true;
      _publicTrying = entry.id;
      _publicFailure = null;
    });
    final result = await widget.probe(entry.address);
    if (!mounted) return;
    if (result is CatalogFound) {
      // The list says where the catalog is: the probe may have followed it to
      // its OPDS 2.0 address, and the catalog is kept at the vouched one, so
      // that it is still this one in the library.
      Navigator.pop(
        context,
        CatalogDialogResult(
          address: entry.address,
          name: entry.name,
          user: '',
          found: result.at(CatalogAddress.parse(entry.address)),
        ),
      );
      return;
    }
    setState(() {
      _trying = false;
      _publicTrying = null;
      _publicFailure = result;
    });
  }

  Future<void> _trust(CatalogUntrustedCertificate certificate) async {
    final fingerprint = certificate.fingerprint;
    if (fingerprint == null) return;
    final trusted = await confirmSyncCertificateTrust(
      context,
      host: certificate.host,
      fingerprint: fingerprint,
    );
    if (!trusted || !mounted) return;
    setState(() {
      _trusted = fingerprint;
      _trustedHere = true;
    });
    await _try();
  }

  Future<void> _submit() async {
    final now = _now;
    CatalogFound? found;
    if (_editing) {
      try {
        CatalogAddress.parse(now.address);
      } on CatalogAddressException catch (e) {
        setState(() => _result = CatalogInvalidAddress(e.problem));
        return;
      }
    } else {
      final fresh = _tried == now ? _result : null;
      final result = fresh ?? await _try();
      if (result is! CatalogFound || !mounted) return;
      found = result;
    }
    if (!mounted) return;
    Navigator.pop(
      context,
      CatalogDialogResult(
        address: now.address,
        name: _name.text.trim(),
        user: now.user,
        password: _meant(now),
        trustedFingerprint: _trustedHere ? _trusted : null,
        found: found,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final result = _result;
    final offered = widget.offered ?? publicCatalogs;
    return AlertDialog(
      key: const Key('catalog-dialog'),
      title: Text(
        _editing ? AppStrings.catalogEditTitle : AppStrings.shelfAddCatalog,
      ),
      scrollable: true,
      content: SizedBox(
        width: 440,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              key: const Key('catalog-address'),
              controller: _address,
              autofocus: !_editing,
              keyboardType: TextInputType.url,
              autocorrect: false,
              decoration: InputDecoration(
                labelText: AppStrings.catalogAddressLabel,
                hintText: 'https://books.example.org/opds',
              ),
            ),
            if (_plain) ...[
              const SizedBox(height: 8),
              Row(
                key: const Key('catalog-plain-warning'),
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.warning_amber_outlined,
                    size: 18,
                    color: theme.colorScheme.error,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      AppStrings.catalogPlainWarning,
                      style: theme.textTheme.bodySmall,
                    ),
                  ),
                ],
              ),
            ],
            if (result != null) ...[
              const SizedBox(height: 12),
              CatalogProbeView(
                result: result,
                onTrust: _trying || result is! CatalogUntrustedCertificate
                    ? null
                    : () => unawaited(_trust(result)),
              ),
            ],
            const SizedBox(height: 12),
            TextField(
              key: const Key('catalog-name'),
              controller: _name,
              decoration: InputDecoration(labelText: AppStrings.catalogName),
            ),
            const SizedBox(height: 12),
            TextField(
              key: const Key('catalog-user'),
              controller: _user,
              autocorrect: false,
              decoration: InputDecoration(labelText: AppStrings.syncUserLabel),
            ),
            const SizedBox(height: 12),
            TextField(
              key: const Key('catalog-password'),
              controller: _password,
              obscureText: _hidden,
              autocorrect: false,
              enableSuggestions: false,
              decoration: InputDecoration(
                labelText: AppStrings.syncPasswordLabel,
                helperText: _editing ? AppStrings.syncPasswordKeepHint : null,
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
            const SizedBox(height: 8),
            Text(
              AppStrings.catalogPasswordNote,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            if (!_editing && offered.isNotEmpty) ...[
              const SizedBox(height: 16),
              const Divider(height: 1),
              const SizedBox(height: 12),
              CatalogPublicList(
                catalogs: offered,
                existing: widget.existing,
                adding: _publicTrying,
                onAdd: (entry) => unawaited(_addPublic(entry)),
              ),
              if (_publicFailure case final failure?) ...[
                const SizedBox(height: 8),
                CatalogProbeView(result: failure, onTrust: null),
              ],
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          key: const Key('catalog-cancel'),
          onPressed: () => Navigator.pop(context),
          child: Text(AppStrings.actionCancel),
        ),
        TextButton(
          key: const Key('catalog-try'),
          onPressed: _trying ? null : () => unawaited(_try()),
          child: _trying
              ? const SizedBox.square(
                  dimension: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : Text(AppStrings.catalogTry),
        ),
        FilledButton(
          key: const Key('catalog-submit'),
          onPressed: _trying ? null : () => unawaited(_submit()),
          child: Text(_editing ? AppStrings.actionSave : AppStrings.catalogAdd),
        ),
      ],
    );
  }
}
