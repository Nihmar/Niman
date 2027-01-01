import 'dart:async';

import 'package:flutter/material.dart';
import 'package:niman/src/sync/server/server_account.dart';
import 'package:niman/src/sync/server/server_certificates.dart';
import 'package:niman/src/sync/server/server_client.dart';
import 'package:niman/src/sync/server/server_entry.dart';
import 'package:niman/src/sync/server/server_failure.dart';
import 'package:niman/src/sync/server/server_link.dart';
import 'package:niman/src/sync/server/server_sync.dart';
import 'package:niman/src/sync/server/server_url.dart';
import 'package:niman/src/ui/settings_rows.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:niman/src/ui/sync/server/server_dialogs.dart';
import 'package:niman/src/ui/sync/server/server_words.dart';
import 'package:niman/src/ui/sync/sync_settings_dialogs.dart';

/// Which question the form is at.
enum _Step {
  /// Where the server is, or a link.
  address,

  /// Its setup code: the server is new.
  setup,

  /// The recovery code: the server knows people, and not this device.
  recover,

  /// Whether to take an invitation.
  invited,

  /// Which library.
  choose,
}

/// Gets this device, and the library, on a sync server: one question at a
/// time, each asked only when the answer is not known.
final class ServerConnectForm extends StatefulWidget {
  /// The form for the library called [libraryName]; [onConnected] hears when
  /// it is on the server.
  const new({
    required this.server,
    required this.libraryName,
    required this.onConnected,
    super.key,
  });

  /// The library's server, with none yet.
  final ServerSync server;

  /// What a new library on the server is called.
  final String libraryName;

  /// Hears that the library is connected.
  final VoidCallback onConnected;

  @override
  State<ServerConnectForm> createState() => _ServerConnectFormState();
}

final class _ServerConnectFormState extends State<ServerConnectForm> {
  final _address = TextEditingController();
  final _code = TextEditingController();
  final _name = TextEditingController();

  _Step _step = _Step.address;
  bool _busy = false;
  String? _error;

  /// The address typed, once it is known to be one.
  Uri _url = Uri();
  String? _fingerprint;

  /// What the link was for; read once one was opened.
  late ServerWelcome _welcome;
  ServerAccount? _account;
  List<ServerSpaceSummary> _spaces = const [];
  bool _creates = false;

  /// The library chosen, or null for a new one.
  String? _space;

  ServerSync get _server => widget.server;

  @override
  void dispose() {
    _address.dispose();
    _code.dispose();
    _name.dispose();
    super.dispose();
  }

  /// Runs [work], and shows what stopped it. A certificate nobody vouches for
  /// is asked about, and the work done again.
  Future<void> _do(Future<void> Function() work) async {
    if (_busy) return;
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await work();
    } on ServerFailure catch (e) {
      final fingerprint = e.body['fingerprint'];
      if (e.isCertificate && fingerprint is String && mounted) {
        final trusted = await confirmSyncCertificateTrust(
          context,
          host: '${e.body['host']}',
          fingerprint: fingerprint,
        );
        if (trusted && mounted) {
          setState(() => _busy = false);
          _fingerprint = fingerprint;
          return await _do(work);
        }
      }
      if (mounted) setState(() => _error = serverErrorText(e));
    } on Object catch (e) {
      if (mounted) setState(() => _error = serverErrorText(e));
    }
    if (mounted) setState(() => _busy = false);
  }

  Future<void> _continue() => _do(() async {
    final link = ServerLink.parse(_address.text);
    if (link != null) {
      final welcome = await _server.entry.open(
        ServerLink(
          link.server,
          link.secret,
          fingerprint: link.fingerprint ?? _fingerprint,
        ),
      );
      _account = await _server.accountOn(link.server);
      _welcome = welcome;
      if (!welcome.forDevice) return _go(_Step.invited);
      return await _enter(
        _account ?? await _server.entry.join(welcome, name: ''),
      );
    }
    final url = parseServerAddress(_address.text);
    if (url == null) {
      setState(() => _error = AppStrings.syncUrlRequired);
      return;
    }
    _url = url;
    final info = await ServerEntry.info(url, fingerprint: _fingerprint);
    final known = await _server.accountOn(url);
    if (known != null) return await _enter(known);
    _go(info.needsSetup ? _Step.setup : _Step.recover);
  });

  void _go(_Step step) {
    if (mounted) setState(() => _step = step);
  }

  /// Keeps [account], and asks which library.
  Future<void> _enter(ServerAccount account) async {
    _account = account;
    await _server.keep(account);
    await _server.use((client) async {
      final me = await client.me();
      _creates = me.creates;
      _spaces = [
        for (final space in await client.spaces())
          if (space.kind == 'library') space,
      ];
    }, on: account);
    // With the keys another device drew, if it did.
    _account = await _server.accountOn(account.url) ?? account;
    _space = _creates && _spaces.isEmpty ? null : _spaces.firstOrNull?.id;
    _go(_Step.choose);
  }

  Future<void> _setUp() => _do(
    () async => await _enter(
      await _server.entry.setup(
        _url,
        code: _code.text.trim(),
        name: _name.text.trim(),
        fingerprint: _fingerprint,
      ),
    ),
  );

  Future<void> _recover() => _do(() async {
    final seed = readRecoveryCode(_code.text);
    if (seed == null) {
      setState(() => _error = AppStrings.srvErrorWrongRecovery);
      return;
    }
    await _enter(
      await _server.entry.recover(
        _url,
        seed,
        name: _name.text.trim(),
        fingerprint: _fingerprint,
      ),
    );
  });

  Future<void> _accept() => _do(() async {
    final welcome = _welcome;
    final account = await _server.entry.join(
      welcome,
      name: _account?.name ?? _name.text.trim(),
      known: _account,
    );
    // The link is spent: should the rest fail, the address alone gets in.
    await _server.keep(account);
    _account = account;
    await _connect(account, welcome.space);
  });

  Future<void> _choose() => _do(() async {
    final account = _account!;
    final space =
        _space ??
        await _server.use<String>(
          (client) => client.createSpace(widget.libraryName),
          on: account,
        );
    await _connect(account, space);
  });

  Future<void> _connect(ServerAccount account, String space) async {
    var known = account;
    // Before the library is connected: from then on the settings show it, and
    // this form is gone.
    if (!known.recoveryShown &&
        await showRecoveryCode(context, known.seeds.last)) {
      known = known.copyWith(recoveryShown: true);
    }
    if (!mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    final connected = widget.onConnected;
    final copy = await _server.connect(known, space);
    if (copy != null) {
      messenger.showSnackBar(
        SnackBar(content: Text(AppStrings.srvCopiedLibrary(copy))),
      );
    }
    connected();
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      const ServerPreviewNotice(),
      ..._questions(),
      if (_error case final error?)
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
          child: Text(
            error,
            key: const Key('server-error'),
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
        ),
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 20, 16, 0),
        child: Row(
          children: [
            Expanded(
              child: OutlinedButton(
                key: const Key('server-back'),
                onPressed: _busy || _step == _Step.address
                    ? null
                    : () => setState(() {
                        _error = null;
                        _code.clear();
                        _step = _Step.address;
                      }),
                child: Text(AppStrings.welcomeBack),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: FilledButton(
                key: const Key('server-continue'),
                onPressed: _busy || !_answered ? null : _next,
                child: _busy
                    ? const SizedBox.square(
                        dimension: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text(AppStrings.srvContinue),
              ),
            ),
          ],
        ),
      ),
    ],
  );

  /// Whether the question asked has an answer to go on with.
  bool get _answered => switch (_step) {
    _Step.address => _address.text.trim().isNotEmpty,
    _Step.setup || _Step.recover =>
      _code.text.trim().isNotEmpty && _name.text.trim().isNotEmpty,
    _Step.invited => _account != null || _name.text.trim().isNotEmpty,
    _Step.choose => _space != null || _creates,
  };

  VoidCallback get _next => switch (_step) {
    _Step.address => _continue,
    _Step.setup => _setUp,
    _Step.recover => _recover,
    _Step.invited => _accept,
    _Step.choose => _choose,
  };

  List<Widget> _questions() => switch (_step) {
    _Step.address => [
      _field(
        _address,
        'server-address',
        AppStrings.srvAddress,
        hint: 'https://notes.example.org',
        fixed: true,
      ),
      _about(AppStrings.srvAddressAbout),
      if (_address.text.trim().toLowerCase().startsWith('http://'))
        _about(AppStrings.syncHttpWarning),
    ],
    _Step.setup => [
      _about(AppStrings.srvSetupAbout),
      _field(_code, 'server-code', AppStrings.srvSetupCode, fixed: true),
      _nameField(),
    ],
    _Step.recover => [
      _about(AppStrings.srvRecoverAbout),
      _field(_code, 'server-code', AppStrings.srvRecoveryTitle, fixed: true),
      _nameField(),
    ],
    _Step.invited => [
      SettingsSection(AppStrings.srvInvited(_welcome.from, _welcome.title)),
      _about(
        _welcome.role == ServerRole.reader
            ? AppStrings.srvRoleReaderAbout
            : AppStrings.srvRoleEditorAbout,
      ),
      _about(AppStrings.srvJoinMerges),
      if (_account == null) _nameField(),
    ],
    _Step.choose => [
      SettingsSection(AppStrings.srvChooseLibrary),
      for (final space in _spaces)
        _option(space.id, space.title, serverRoleLabel(space.role)),
      if (_creates) _option(null, widget.libraryName, AppStrings.srvNewLibrary),
      if (!_creates && _spaces.isEmpty) _about(AppStrings.srvErrorCreating),
      if (_space != null) _about(AppStrings.srvJoinMerges),
    ],
  };

  Widget _option(String? space, String title, String about) => ListTile(
    key: Key('server-library-${space ?? 'new'}'),
    leading: Icon(
      space == _space
          ? Icons.radio_button_checked
          : Icons.radio_button_unchecked,
    ),
    title: Text(title),
    subtitle: Text(about),
    onTap: _busy ? null : () => setState(() => _space = space),
  );

  Widget _nameField() => Padding(
    padding: const EdgeInsets.only(top: 16),
    child: _field(_name, 'server-name', AppStrings.srvYourName),
  );

  Widget _about(String text) => SettingsIntro(text);

  Widget _field(
    TextEditingController controller,
    String key,
    String label, {
    String? hint,
    bool fixed = false,
  }) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
    child: TextField(
      key: Key(key),
      controller: controller,
      enabled: !_busy,
      autocorrect: !fixed,
      enableSuggestions: !fixed,
      onChanged: (_) => setState(() => _error = null),
      onSubmitted: (_) {
        if (_answered && !_busy) _next();
      },
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        border: const OutlineInputBorder(),
      ),
      style: fixed
          ? const TextStyle(fontFamily: 'monospace', fontSize: 14)
          : null,
    ),
  );
}

/// Says that the sync server is new, and what that means for the notes.
final class ServerPreviewNotice extends StatelessWidget {
  /// The notice.
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      key: const Key('server-preview'),
      margin: const EdgeInsets.fromLTRB(16, 4, 16, 4),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: colors.tertiaryContainer,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.science_outlined, color: colors.onTertiaryContainer),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              AppStrings.srvPreview,
              style: TextStyle(color: colors.onTertiaryContainer),
            ),
          ),
        ],
      ),
    );
  }
}
