/// The dialogs of the sync server: a link to hand over, the recovery code,
/// a role to choose, a change to confirm.
library;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:niman/src/sync/server/server_certificates.dart';
import 'package:niman/src/sync/server/server_link.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:niman/src/ui/sync/server/server_words.dart';
import 'package:qr/qr.dart';

/// Shows [link] to copy or to frame with a phone; [body] says for whom it is
/// and how long it is good.
Future<void> showServerLink(
  BuildContext context,
  ServerLink link, {
  required String title,
  required String body,
}) => showDialog<void>(
  context: context,
  builder: (context) => AlertDialog(
    key: const Key('server-link-dialog'),
    title: Text(title),
    scrollable: true,
    content: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(body),
        const SizedBox(height: 16),
        Center(
          child: ColoredBox(
            // A camera wants dark on light whatever the theme.
            color: Colors.white,
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: SizedBox.square(
                dimension: 200,
                child: CustomPaint(
                  painter: _QrPainter('$link'),
                  child: Semantics(label: AppStrings.srvLinkQr),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),
        SelectableText(
          '$link',
          key: const Key('server-link'),
          style: const TextStyle(fontFamily: 'monospace', fontSize: 12),
        ),
      ],
    ),
    actions: [
      TextButton.icon(
        key: const Key('server-link-copy'),
        onPressed: () => _copy(context, '$link'),
        icon: const Icon(Icons.copy_outlined),
        label: Text(AppStrings.highlightCopy),
      ),
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: Text(AppStrings.tourDone),
      ),
    ],
  ),
);

Future<void> _copy(BuildContext context, String text) async {
  await Clipboard.setData(ClipboardData(text: text));
  if (!context.mounted) return;
  ScaffoldMessenger.maybeOf(context)
    ?..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(AppStrings.cheatsheetCopied)));
}

final class _QrPainter extends CustomPainter {
  new(String text)
    : _image = QrImage(QrCode(payload: QrPayload.fromString(text)));

  final QrImage _image;

  @override
  void paint(Canvas canvas, Size size) {
    final count = _image.moduleCount;
    final side = size.width / count;
    final paint = Paint()..color = Colors.black;
    for (var row = 0; row < count; row++) {
      for (var column = 0; column < count; column++) {
        if (!_image.isDark(row, column)) continue;
        canvas.drawRect(
          // A hair over the edge: no light line between two dark squares.
          Rect.fromLTWH(column * side, row * side, side + 0.3, side + 0.3),
          paint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(_QrPainter oldDelegate) => false;
}

/// Shows the recovery code of [seed]. True once the person says it is put
/// away.
Future<bool> showRecoveryCode(BuildContext context, Uint8List seed) async {
  final groups = recoveryCode(seed).split('-');
  final code = [
    for (var at = 0; at < groups.length; at += 4)
      groups.skip(at).take(4).join('-'),
  ].join('\n');
  final kept = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      key: const Key('server-recovery-dialog'),
      title: Text(AppStrings.srvRecoveryTitle),
      scrollable: true,
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(AppStrings.srvRecoveryBody),
          const SizedBox(height: 16),
          SelectableText(
            code,
            key: const Key('server-recovery-code'),
            style: const TextStyle(
              fontFamily: 'monospace',
              fontSize: 17,
              height: 1.5,
            ),
          ),
        ],
      ),
      actions: [
        TextButton.icon(
          onPressed: () => _copy(context, code),
          icon: const Icon(Icons.copy_outlined),
          label: Text(AppStrings.highlightCopy),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: Text(AppStrings.updateLater),
        ),
        FilledButton(
          key: const Key('server-recovery-kept'),
          onPressed: () => Navigator.pop(context, true),
          child: Text(AppStrings.srvRecoveryKept),
        ),
      ],
    ),
  );
  return kept ?? false;
}

/// Asks what someone may do; [current] is what they may now.
Future<ServerRole?> chooseServerRole(
  BuildContext context, {
  required String title,
  ServerRole? current,
  bool owner = true,
}) => showDialog<ServerRole>(
  context: context,
  builder: (context) => SimpleDialog(
    key: const Key('server-role-dialog'),
    title: Text(title),
    children: [
      for (final (role, about) in [
        (ServerRole.reader, AppStrings.srvRoleReaderAbout),
        (ServerRole.editor, AppStrings.srvRoleEditorAbout),
        if (owner) (ServerRole.owner, AppStrings.srvRoleOwnerAbout),
      ])
        ListTile(
          key: Key('server-role-${role.name}'),
          leading: Icon(
            role == current
                ? Icons.radio_button_checked
                : Icons.radio_button_unchecked,
          ),
          title: Text(serverRoleLabel(role)),
          subtitle: Text(about),
          onTap: () => Navigator.pop(context, role),
        ),
    ],
  ),
);

/// Asks before a change that cannot simply be undone.
Future<bool> confirmServerChange(
  BuildContext context, {
  required String title,
  required String body,
  required String action,
}) async {
  final yes = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      key: const Key('server-confirm-dialog'),
      title: Text(title),
      content: Text(body),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: Text(AppStrings.actionCancel),
        ),
        TextButton(
          key: const Key('server-confirm'),
          onPressed: () => Navigator.pop(context, true),
          child: Text(action),
        ),
      ],
    ),
  );
  return yes ?? false;
}

/// Asks what to do with [files], which the notes of a folder to be shared show
/// and which are not in it: true to move them into it, where [canMove]; false
/// to share without them; null not to share.
Future<bool?> askOutsideFiles(
  BuildContext context, {
  required String title,
  required List<String> files,
  required bool canMove,
}) {
  final names = [
    for (final file in files.take(5)) file.split('/').last,
    if (files.length > 5) '…',
  ].join(', ');
  return showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      key: const Key('server-outside-dialog'),
      title: Text(title),
      scrollable: true,
      content: Text(
        '${AppStrings.srvShareFolderBody}\n\n'
        '${AppStrings.srvOutside(names)}',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(AppStrings.actionCancel),
        ),
        TextButton(
          key: const Key('server-outside-without'),
          onPressed: () => Navigator.pop(context, false),
          child: Text(AppStrings.srvShareWithout),
        ),
        if (canMove)
          TextButton(
            key: const Key('server-outside-bring'),
            onPressed: () => Navigator.pop(context, true),
            child: Text(AppStrings.srvBringIn),
          ),
      ],
    ),
  );
}
