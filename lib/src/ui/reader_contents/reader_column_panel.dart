/// A reader's panel as the island it is in the notes' right column.
library;

import 'package:flutter/material.dart';
import 'package:niman/src/ui/island.dart';
import 'package:niman/src/ui/reader_contents/reader_column.dart';
import 'package:niman/src/ui/reader_contents/reader_contents.dart';
import 'package:niman/src/ui/reader_contents/reader_panel_body.dart';

/// The panel of [claim], on an island of its own: as high as the window
/// leaves it, with the gap and the corners of the side panel it stands for.
final class ReaderColumnPanel extends StatelessWidget {
  /// The island.
  const new({required this.claim, super.key});

  /// The reader whose panel it is.
  final ReaderColumnClaim claim;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: ReaderContents.width,
    child: ListenableBuilder(
      listenable: claim.contents,
      builder: (context, _) => Theme(
        data: claim.look,
        child: Island(
          key: const Key('reader-island'),
          child: ReaderPanelBody(
            contents: claim.contents,
            look: claim.look,
            surface: ReaderPanelSurface.island,
          ),
        ),
      ),
    ),
  );
}
