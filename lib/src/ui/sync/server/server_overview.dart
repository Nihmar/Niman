import 'dart:async';

import 'package:flutter/material.dart';
import 'package:niman/src/sync/server/server_account.dart';
import 'package:niman/src/sync/server/server_certificates.dart';
import 'package:niman/src/sync/server/server_client.dart';
import 'package:niman/src/sync/server/server_sync.dart';
import 'package:niman/src/ui/settings_rows.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:niman/src/ui/sync/server/server_connect_form.dart';
import 'package:niman/src/ui/sync/server/server_devices_page.dart';
import 'package:niman/src/ui/sync/server/server_dialogs.dart';
import 'package:niman/src/ui/sync/server/server_page.dart';
import 'package:niman/src/ui/sync/server/server_people_page.dart';
import 'package:niman/src/ui/sync/server/server_versions_page.dart';
import 'package:url_launcher/url_launcher.dart';

/// What a library on a sync server has in the sync settings, in place of a
/// WebDAV server's address and test: its people, what is shared out of it,
/// the person's devices and the recovery code.
final class ServerOverview extends StatefulWidget {
  /// The rows for [server].
  const new({required this.server, required this.onLeft, super.key});

  /// The library's server.
  final ServerSync server;

  /// Hears that the person left the library.
  final VoidCallback onLeft;

  @override
  State<ServerOverview> createState() => _ServerOverviewState();
}

typedef _Found = ({
  ServerMe me,
  ServerSpaceInfo info,
  List<({String space, String path, bool note})> mounts,
});

final class _ServerOverviewState extends State<ServerOverview> {
  _Found? _found;
  ServerAccount? _account;
  bool _busy = false;

  ServerSync get _server => widget.server;

  @override
  void initState() {
    super.initState();
    _server.addListener(_onServer);
    unawaited(_load());
  }

  @override
  void dispose() {
    _server.removeListener(_onServer);
    super.dispose();
  }

  void _onServer() {
    if (!mounted) return;
    setState(() {});
    if (_found == null) unawaited(_load());
  }

  bool _loading = false;

  /// Asks the server; without an answer the rows that need one stay grey.
  Future<void> _load() async {
    final place = _server.place;
    if (_loading || place == null) return;
    _loading = true;
    try {
      _account = await _server.account;
      _found = await _server.use(
        (client) async => (
          me: await client.me(),
          info: await client.info(place.space),
          mounts: await _server.connection?.mounts() ?? const [],
        ),
      );
    } on Object {
      // The card above says that there is no connection.
    }
    _loading = false;
    if (mounted) setState(() {});
  }

  Future<void> _open(Widget page) async {
    final left = await openServerPage<bool>(context, page);
    if (left ?? false) return widget.onLeft();
    await _load();
  }

  Future<void> _do(Future<void> Function() work) async {
    setState(() => _busy = true);
    try {
      await work();
    } on Object catch (e) {
      if (mounted) showServerError(context, e);
    }
    if (mounted) setState(() => _busy = false);
    await _load();
  }

  /// Asks first, both ways: one lets the server read the library, the other
  /// deletes a folder there.
  Future<void> _setPlain(String space, {required bool on}) async {
    if (_busy) return;
    final yes = await confirmServerChange(
      context,
      title: AppStrings.srvPlainTitle,
      body: on ? AppStrings.srvPlainAbout : AppStrings.srvPlainOff,
      action: AppStrings.srvContinue,
    );
    if (!yes) return;
    final title = _found!.info.title;
    await _do(
      () => _server.use((client) => client.setPlain(space, on ? title : null)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final place = _server.place;
    if (place == null) return const SizedBox.shrink();
    final found = _found;
    final waiting = found == null || _busy;
    final role = found?.info.role;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const ServerPreviewNotice(),
        SettingsRowFrame(
          title: place.server.host,
          description: [
            if (_server.connected)
              AppStrings.srvConnected
            else
              AppStrings.srvNotConnected,
            if (role == ServerRole.reader) AppStrings.srvRoleReaderAbout,
          ].join(' · '),
        ),
        SettingsActionRow(
          key: const Key('server-people'),
          title: AppStrings.srvPeople,
          description: found?.info.people.map((p) => p.name).join(', '),
          waiting: waiting,
          onTap: () => _open(
            ServerPeoplePage(
              server: _server,
              space: place.space,
              title: found!.info.title,
            ),
          ),
        ),
        for (final mount
            in found?.mounts ??
                const <({String space, String path, bool note})>[])
          SettingsActionRow(
            key: Key('server-shared-${mount.space}'),
            title: mount.path,
            description: mount.note
                ? AppStrings.srvSharedNote
                : AppStrings.srvSharedFolder,
            waiting: waiting,
            onTap: () => _open(
              ServerPeoplePage(
                server: _server,
                space: mount.space,
                title: mount.path.split('/').last,
                shared: true,
              ),
            ),
          ),
        SettingsSwitchRow(
          key: const Key('server-live'),
          title: AppStrings.srvLiveTitle,
          description: AppStrings.srvLiveAbout,
          value: _server.liveOn,
          onChanged: (on) => unawaited(_server.setLive(on: on)),
        ),
        if (role != ServerRole.reader)
          SettingsActionRow(
            key: const Key('server-deleted'),
            title: AppStrings.srvDeleted,
            description: AppStrings.srvDeletedAbout,
            waiting: waiting,
            onTap: () => _open(ServerDeletedPage(server: _server)),
          ),
        if (role == ServerRole.owner)
          SettingsSwitchRow(
            key: const Key('server-plain'),
            title: AppStrings.srvPlainTitle,
            description: AppStrings.srvPlainAbout,
            value: found!.info.plainFolder != null,
            onChanged: (on) => _setPlain(place.space, on: on),
          ),
        SettingsActionRow(
          key: const Key('server-devices'),
          title: AppStrings.srvDevices,
          description: AppStrings.srvDevicesAbout,
          waiting: waiting,
          onTap: () => _open(ServerDevicesPage(server: _server)),
        ),
        SettingsActionRow(
          key: const Key('server-recovery'),
          title: AppStrings.srvRecoveryTitle,
          description: _account?.recoveryShown ?? true
              ? AppStrings.srvRecoveryAbout
              : AppStrings.srvRecoveryMissing,
          waiting: _account == null,
          onTap: () => _do(() async {
            if (await showRecoveryCode(context, _account!.seeds.last)) {
              await _server.recoveryShown();
            }
          }),
        ),
        if (found?.me.admin ?? false)
          SettingsActionRow(
            key: const Key('server-admin'),
            title: AppStrings.srvPage,
            description: AppStrings.srvPageAbout,
            waiting: waiting,
            onTap: () => _do(() async {
              final code = await _server.use((client) => client.pageCode());
              // After the `#`: a browser does not send it.
              await launchUrl(
                place.server.replace(path: '/', fragment: code),
                mode: LaunchMode.externalApplication,
              );
            }),
          ),
      ],
    );
  }
}
