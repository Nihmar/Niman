/// A reader's contents in a sheet, for a thumb with no room for the panel, and
/// its bookmarks with them.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:niman/src/ui/overlay_messenger.dart';
import 'package:niman/src/ui/panel_sheet.dart';
import 'package:niman/src/ui/reader_contents/reader_bookmarks.dart';
import 'package:niman/src/ui/reader_contents/reader_bookmarks_view.dart';
import 'package:niman/src/ui/reader_contents/reader_contents.dart';
import 'package:niman/src/ui/reader_contents/reader_contents_view.dart';
import 'package:niman/src/ui/reader_contents/reader_panel_switch.dart';

/// What was picked in the sheet: a row, by its index, of the part listed.
typedef ReaderContentsPicked = ({ReaderPanelPart part, int index});

/// Shows [entries], opened at the one being read, [current], or, with
/// [part], the [bookmarks]; resolves to the one picked, or null when the sheet
/// was dismissed. The entries' editing, [edit], takes the sheet's place.
/// [onPart] is told of the part the reader changes to; without [switches] there
/// is one part only.
Future<ReaderContentsPicked?> showReaderContentsSheet(
  BuildContext context,
  List<ReaderContentsEntry> entries,
  ValueListenable<int> current, {
  ReaderContentsEdit? edit,
  ReaderBookmarks? bookmarks,
  bool switches = true,
  ReaderPanelPart part = ReaderPanelPart.contents,
  ValueChanged<ReaderPanelPart>? onPart,
}) => showPanelSheet<ReaderContentsPicked>(
  context,
  sheetKey: 'reader-contents-sheet',
  panel: _ContentsSheet(
    entries: entries,
    current: current,
    edit: edit,
    bookmarks: bookmarks,
    switches: switches,
    part: part,
    onPart: onPart,
  ),
);

final class _ContentsSheet extends StatefulWidget {
  const new({
    required this.entries,
    required this.current,
    required this.edit,
    required this.bookmarks,
    required this.switches,
    required this.part,
    required this.onPart,
  });

  final List<ReaderContentsEntry> entries;
  final ValueListenable<int> current;
  final ReaderContentsEdit? edit;
  final ReaderBookmarks? bookmarks;
  final bool switches;
  final ReaderPanelPart part;
  final ValueChanged<ReaderPanelPart>? onPart;

  @override
  State<_ContentsSheet> createState() => _ContentsSheetState();
}

final class _ContentsSheetState extends State<_ContentsSheet> {
  late ReaderPanelPart _part = widget.part;

  void _pick(int index, {required bool byKey}) =>
      Navigator.of(context).pop((part: _part, index: index));

  void _leave() => Navigator.of(context).pop();

  void _swap(ReaderPanelPart part) {
    widget.onPart?.call(part);
    setState(() => _part = part);
  }

  @override
  Widget build(BuildContext context) {
    final bookmarks = widget.bookmarks;
    final switcher = bookmarks != null && widget.switches
        ? ReaderPanelSwitch(part: _part, onPick: _swap)
        : null;
    return Padding(
      // The filter's keyboard comes up over the sheet's end.
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: bookmarks == null
          ? _contents(null)
          // A bookmark taken away says so over the list, and is offered back.
          : OverlayMessenger(
              child: _part == ReaderPanelPart.bookmarks
                  ? ReaderBookmarksView(
                      bookmarks: bookmarks,
                      switcher: switcher,
                      onPick: _pick,
                      onLeave: _leave,
                    )
                  : _contents(switcher),
            ),
    );
  }

  Widget _contents(Widget? switcher) => ReaderContentsView(
    entries: widget.entries,
    current: widget.current,
    switcher: switcher,
    edit: switch (widget.edit) {
      (run: final run?, :final reason) => (
        run: () {
          _leave();
          run();
        },
        reason: reason,
      ),
      final edit => edit,
    },
    onPick: _pick,
    onLeave: _leave,
  );
}
