import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:niman/src/ui/selection_bar/selection_command.dart';

/// The share sheet over a selection on iOS (`TextShareIOS.swift`).
const MethodChannel _iosShare = MethodChannel('niman/text_share');

/// What the system calls its button of [type]: Copy, Select all, Share.
String selectionButtonLabel(BuildContext context, ContextMenuButtonType type) =>
    AdaptiveTextSelectionToolbar.getButtonLabel(
      context,
      ContextMenuButtonItem(type: type, onPressed: null),
    );

/// What the device's own system does with a selection's text: sharing it, on
/// Android and iOS; looking it up and searching the web for it, on iOS, which
/// has no apps to hand it to as Android does.
///
/// Flutter offers the last two in a text field alone, and sharing nowhere on
/// iOS over a page. [text] is the text selected and [anchor] its place in the
/// window, which an iPad's share sheet hangs from; [done] lets the selection
/// go.
List<SelectionCommand> systemSelectionCommands(
  BuildContext context, {
  required Future<String> Function() text,
  required Rect? Function() anchor,
  required VoidCallback done,
}) {
  final ios = defaultTargetPlatform == TargetPlatform.iOS;
  if (!ios && defaultTargetPlatform != TargetPlatform.android) return const [];

  VoidCallback handing(Future<void> Function(String text, Rect? anchor) act) =>
      () => unawaited(() async {
        final selected = await text();
        final at = anchor();
        done();
        if (selected.trim().isNotEmpty) await act(selected, at);
      }());

  SelectionCommand command(
    SelectionCommandKind kind,
    ContextMenuButtonType type,
    Future<void> Function(String text, Rect? anchor) act,
  ) => SelectionCommand(
    kind: kind,
    label: selectionButtonLabel(context, type),
    run: handing(act),
  );

  Future<void> system(String method, String text) =>
      SystemChannels.platform.invokeMethod<void>(method, text);

  return [
    command(
      SelectionCommandKind.share,
      ContextMenuButtonType.share,
      (text, anchor) =>
          ios ? _shareOnIos(text, anchor) : system('Share.invoke', text),
    ),
    if (ios) ...[
      command(
        SelectionCommandKind.systemLookUp,
        ContextMenuButtonType.lookUp,
        (text, _) => system('LookUp.invoke', text),
      ),
      command(
        SelectionCommandKind.searchWeb,
        ContextMenuButtonType.searchWeb,
        (text, _) => system('SearchWeb.invoke', text),
      ),
    ],
  ];
}

Future<void> _shareOnIos(String text, Rect? anchor) =>
    _iosShare.invokeMethod<void>('share', {
      'text': text,
      if (anchor != null) ...{
        'x': anchor.left,
        'y': anchor.top,
        'width': anchor.width,
        'height': anchor.height,
      },
    });
