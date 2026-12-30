import 'package:flutter/material.dart';
import 'package:niman/src/sync/server/server_certificates.dart';
import 'package:niman/src/sync/server/server_client.dart';
import 'package:niman/src/sync/server/server_sync.dart';
import 'package:niman/src/ui/settings_rows.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:niman/src/ui/sync/server/server_dialogs.dart';
import 'package:niman/src/ui/sync/server/server_page.dart';
import 'package:niman/src/ui/sync/server/server_words.dart';

/// Who is in a library, or in a folder or note shared out of it, and what
/// each may do; an owner lets people in and out here.
final class ServerPeoplePage extends StatelessWidget {
  /// The people of [space], called [title], on [server]'s server. [shared]
  /// says it is a part of the library, and can be taken back.
  const new({
    required this.server,
    required this.space,
    required this.title,
    this.shared = false,
    super.key,
  });

  /// The library's server.
  final ServerSync server;

  /// The space.
  final String space;

  /// Its name.
  final String title;

  /// Whether it is a folder or a note of the library.
  final bool shared;

  Future<void> _invite(BuildContext context, ServerAct act) async {
    final role = await chooseServerRole(
      context,
      title: AppStrings.srvInviteRole,
    );
    if (role == null) return;
    await act(() async {
      final link = await server.use((client) => client.invite(space, role));
      if (!context.mounted) return;
      await showServerLink(
        context,
        link,
        title: AppStrings.srvInviteTitle(title),
        body: AppStrings.srvInviteBody,
      );
    });
  }

  Future<void> _person(
    BuildContext context,
    ServerAct act,
    ServerPerson person,
  ) async {
    final choice = await showModalBottomSheet<String>(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              key: const Key('server-person-role'),
              leading: const Icon(Icons.edit_outlined),
              title: Text(AppStrings.srvChangeRole),
              onTap: () => Navigator.pop(context, 'role'),
            ),
            ListTile(
              key: const Key('server-person-remove'),
              leading: const Icon(Icons.person_remove_outlined),
              iconColor: Theme.of(context).colorScheme.error,
              textColor: Theme.of(context).colorScheme.error,
              title: Text(AppStrings.srvRemovePerson),
              onTap: () => Navigator.pop(context, 'remove'),
            ),
          ],
        ),
      ),
    );
    if (!context.mounted) return;
    if (choice == 'role') {
      final role = await chooseServerRole(
        context,
        title: person.name,
        current: person.role,
      );
      if (role == null || role == person.role) return;
      await act(
        () => server.use((client) => client.setRole(space, person.user, role)),
      );
    } else if (choice == 'remove') {
      final yes = await confirmServerChange(
        context,
        title: AppStrings.srvRemovePersonTitle(person.name),
        body: AppStrings.srvRemovePersonBody,
        action: AppStrings.srvRemovePerson,
      );
      if (!yes) return;
      await act(
        () => server.use((client) => client.removePerson(space, person.user)),
      );
    }
  }

  @override
  Widget build(BuildContext context) => ServerPage<ServerSpaceInfo>(
    title: title,
    load: () => server.use((client) => client.info(space)),
    builder: (context, info, act, {required busy}) {
      final owner = info.role == ServerRole.owner;
      final owners = info.people.where((p) => p.role == ServerRole.owner);
      return [
        SettingsSection(AppStrings.srvPeople),
        for (final person in info.people)
          ListTile(
            key: Key('server-person-${person.user}'),
            leading: const Icon(Icons.person_outline),
            title: Text(
              person.me ? AppStrings.srvYou(person.name) : person.name,
            ),
            subtitle: Text(
              person.automatic
                  ? '${serverRoleLabel(person.role)} · '
                        '${AppStrings.srvThroughLibrary}'
                  : serverRoleLabel(person.role),
            ),
            trailing: owner && !person.me ? const Icon(Icons.more_vert) : null,
            onTap: owner && !person.me && !busy
                ? () => _person(context, act, person)
                : null,
          ),
        if (owner)
          SettingsActionRow(
            key: const Key('server-invite'),
            title: AppStrings.srvInvite,
            description: AppStrings.srvInviteAbout,
            waiting: busy,
            onTap: () => _invite(context, act),
          ),
        const Divider(height: 24),
        if (shared && owner)
          SettingsActionRow(
            key: const Key('server-unshare'),
            title: AppStrings.srvUnshare,
            description: AppStrings.srvUnshareAbout,
            destructive: true,
            waiting: busy,
            onTap: () async {
              final yes = await confirmServerChange(
                context,
                title: AppStrings.srvUnshare,
                body: AppStrings.srvUnshareAbout,
                action: AppStrings.srvUnshare,
              );
              if (!yes) return;
              await act(() async {
                await server.unshare(space);
                if (context.mounted) Navigator.pop(context);
              });
            },
          )
        else if (!shared && (!owner || owners.length > 1))
          SettingsActionRow(
            key: const Key('server-leave'),
            title: AppStrings.srvLeave,
            description: AppStrings.srvLeaveAbout,
            destructive: true,
            waiting: busy,
            onTap: () async {
              final yes = await confirmServerChange(
                context,
                title: AppStrings.srvLeave,
                body: AppStrings.srvLeaveAbout,
                action: AppStrings.srvLeave,
              );
              if (!yes) return;
              await act(() async {
                await server.use((client) => client.leave(space));
                if (context.mounted) Navigator.pop(context, true);
              });
            },
          ),
      ];
    },
  );
}
