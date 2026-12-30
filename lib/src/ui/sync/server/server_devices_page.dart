import 'package:flutter/material.dart';
import 'package:niman/src/sync/server/server_client.dart';
import 'package:niman/src/sync/server/server_sync.dart';
import 'package:niman/src/ui/history/history_labels.dart';
import 'package:niman/src/ui/settings_rows.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:niman/src/ui/sync/server/server_dialogs.dart';
import 'package:niman/src/ui/sync/server/server_page.dart';

/// The person's devices on the server: one more is let in from here, and one
/// lost is taken off.
final class ServerDevicesPage extends StatelessWidget {
  /// The devices of whoever uses [server].
  const new({required this.server, super.key});

  /// The library's server.
  final ServerSync server;

  Future<void> _remove(
    BuildContext context,
    ServerAct act,
    ServerDevice device,
  ) async {
    final yes = await confirmServerChange(
      context,
      title: AppStrings.srvRemoveDeviceTitle(_name(device)),
      body: AppStrings.srvRemoveDeviceBody,
      action: AppStrings.srvRemoveDevice,
    );
    if (!yes) return;
    await act(() async {
      await server.use((client) => client.removeDevice(device.id));
      final account = await server.account;
      if (account == null || !context.mounted) return;
      // The lost device knew the old one.
      if (await showRecoveryCode(context, account.seeds.last)) {
        await server.recoveryShown();
      }
    });
  }

  static String _name(ServerDevice device) =>
      device.label.isEmpty ? AppStrings.srvUnnamedDevice : device.label;

  @override
  Widget build(BuildContext context) => ServerPage<ServerMe>(
    title: AppStrings.srvDevices,
    load: () => server.use((client) => client.me()),
    builder: (context, me, act, {required busy}) => [
      for (final device in me.devices)
        ListTile(
          key: Key('server-device-${device.id}'),
          leading: const Icon(Icons.devices_outlined),
          title: Text(_name(device)),
          subtitle: Text(
            device.current
                ? AppStrings.srvThisDevice
                : AppStrings.srvSeen(historyWhen(device.seen, DateTime.now())),
          ),
          trailing: device.current
              ? null
              : IconButton(
                  key: Key('server-device-remove-${device.id}'),
                  tooltip: AppStrings.srvRemoveDevice,
                  icon: const Icon(Icons.phonelink_erase_outlined),
                  onPressed: busy ? null : () => _remove(context, act, device),
                ),
        ),
      SettingsActionRow(
        key: const Key('server-add-device'),
        title: AppStrings.srvAddDevice,
        description: AppStrings.srvAddDeviceAbout,
        waiting: busy,
        onTap: () => act(() async {
          final link = await server.use((client) => client.deviceLink());
          if (!context.mounted) return;
          await showServerLink(
            context,
            link,
            title: AppStrings.srvAddDevice,
            body: AppStrings.srvAddDeviceBody,
          );
        }),
      ),
    ],
  );
}
