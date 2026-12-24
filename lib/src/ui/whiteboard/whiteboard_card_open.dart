/// Opening what a whiteboard's card names (#1609): a file of the library in
/// its own page, an address outside the app.
library;

import 'package:flutter/material.dart';
import 'package:niman/src/links/link_path.dart';
import 'package:niman/src/links/parser.dart';
import 'package:niman/src/ui/link_snack.dart';
import 'package:niman/src/ui/note_links.dart';
import 'package:niman/src/ui/note_services.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_card_sources.dart';
import 'package:niman/src/whiteboard/whiteboard_document.dart';
import 'package:niman/src/whiteboard/whiteboard_outline.dart';
import 'package:path/path.dart' as p;
import 'package:url_launcher/url_launcher.dart';

/// Opens the file or the page of the card [node]; a card of another kind
/// opens nothing.
///
/// The file is the one the library has for the path written ([sources]), not
/// the path itself; one it does not have says so.
Future<void> openWhiteboardNode(
  BuildContext context,
  WhiteboardNode node, {
  required WhiteboardCardSources sources,
  required NoteServices services,
}) async {
  if (node.isLink) {
    await openWhiteboardAddress(context, node.url ?? '');
    return;
  }
  final written = node.file?.trim() ?? '';
  if (!node.isFile || written.isEmpty) return;
  final path = await sources.pathOf(written);
  if (!context.mounted) return;
  if (path == null) {
    linkSnack(
      context,
      '${whiteboardFileName(written)}: ${AppStrings.whiteboardFileMissing}',
    );
    return;
  }
  final anchor = node.subpath?.trim().replaceFirst('#', '') ?? '';
  services.onOpenNote?.call(path, anchor.isEmpty ? null : anchor);
}

/// The addresses opened without asking: the web, a mail, a call.
const Set<String> _known = {'http', 'https', 'mailto', 'tel'};

/// Opens [address] outside the app, by the system.
///
/// A whiteboard may have come with the sync, or from someone else: an address
/// of any other scheme starts whatever program answers to it, so it is shown
/// whole and opened only when the user says so.
Future<void> openWhiteboardAddress(BuildContext context, String address) async {
  final written = address.trim();
  final uri = Uri.tryParse(written);
  if (uri == null || !LinkPaths.hasScheme(written)) {
    linkSnack(context, AppStrings.openLinkFailed);
    return;
  }
  if (!_known.contains(uri.scheme.toLowerCase())) {
    final open = await showDialog<bool>(
      context: context,
      builder: (context) => _AskDialog(address: written),
    );
    if (open != true || !context.mounted) return;
  }
  var launched = false;
  try {
    launched = await launchUrl(uri);
  } on Object {
    launched = false;
  }
  if (!launched && context.mounted) {
    linkSnack(context, AppStrings.openLinkFailed);
  }
}

/// Follows the link [href] written in a text card, as a note's is followed.
Future<void> openWhiteboardHref(
  BuildContext context,
  String href, {
  required WhiteboardCardSources sources,
  required NoteServices services,
}) async {
  if (LinkPaths.hasScheme(href.trim())) {
    await openWhiteboardAddress(context, href);
    return;
  }
  await openHref(context, href, _targets(sources, services));
}

/// Follows the wikilink [inner] written in a text card.
Future<void> openWhiteboardWikiLink(
  BuildContext context,
  String inner, {
  required WhiteboardCardSources sources,
  required NoteServices services,
}) => openWiki(context, parseWikiRef(inner), _targets(sources, services));

NoteLinkTargets _targets(
  WhiteboardCardSources sources,
  NoteServices services,
) => NoteLinkTargets(
  source: services.linkSource,
  notePath: p.join(services.libraryRoot ?? '', sources.whiteboard),
  libraryRoot: services.libraryRoot,
  newItemLocation: services.newItemLocation,
  // A whiteboard has no headings to go to.
  outline: const [],
  jumpToHeading: (_) {},
  onOpenNote: services.onOpenNote,
  createMissingNote: services.createMissingNote,
);

final class _AskDialog extends StatelessWidget {
  const new({required this.address});

  final String address;

  @override
  Widget build(BuildContext context) => AlertDialog(
    key: const Key('whiteboard-open-address'),
    scrollable: true,
    title: Text(AppStrings.whiteboardOpenAddressTitle),
    content: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(AppStrings.whiteboardOpenAddressBody),
        const SizedBox(height: 12),
        SelectableText(address, textDirection: TextDirection.ltr),
      ],
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context, false),
        child: Text(AppStrings.actionCancel),
      ),
      FilledButton(
        key: const Key('whiteboard-open-address-open'),
        onPressed: () => Navigator.pop(context, true),
        child: Text(AppStrings.actionOpen),
      ),
    ],
  );
}
