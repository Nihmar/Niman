/// Presents the phone's More sheet over the place on screen while
/// [PhoneNavigation.more] says More is up: from the bar's More, and again
/// when Back from a page opened under More lands there. What the sheet chose
/// runs once it is gone, as the New sheet's flow does.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:niman/src/ui/more/more_choice.dart';
import 'package:niman/src/ui/more/more_host.dart';
import 'package:niman/src/ui/more/more_sheet.dart';
import 'package:niman/src/ui/phone/phone_navigation.dart';

/// The shell's host of the More sheet.
final class MoreSheetPresenter extends StatefulWidget {
  /// Presents the sheet over [child] while [phone]'s More is up, asking
  /// [host] for what it lists and how its rows run.
  const new({
    required this.phone,
    required this.host,
    required this.child,
    super.key,
  });

  /// Where the phone is among its bar, More and its pages.
  final PhoneNavigation phone;

  /// The shell's side of the sheet.
  final MoreHost host;

  /// What the shell draws under the sheet.
  final Widget child;

  @override
  State<MoreSheetPresenter> createState() => _MoreSheetPresenterState();
}

final class _MoreSheetPresenterState extends State<MoreSheetPresenter> {
  bool _open = false;
  bool _opening = false;

  @override
  void initState() {
    super.initState();
    widget.phone.more.addListener(_onMore);
    if (widget.phone.more.value) _scheduleOpen();
  }

  @override
  void didUpdateWidget(covariant MoreSheetPresenter oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.phone != widget.phone) {
      oldWidget.phone.more.removeListener(_onMore);
      widget.phone.more.addListener(_onMore);
    }
  }

  @override
  void dispose() {
    widget.phone.more.removeListener(_onMore);
    super.dispose();
  }

  void _onMore() {
    if (!mounted) return;
    if (widget.phone.more.value) {
      if (!_open && !_opening) _scheduleOpen();
    } else if (_open) {
      Navigator.of(context).pop();
    }
  }

  void _scheduleOpen() {
    _opening = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _opening = false;
      if (!mounted || !widget.phone.more.value || _open) return;
      unawaited(_show());
    });
  }

  Future<void> _show() async {
    _open = true;
    final choice = await showModalBottomSheet<MoreChoice>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      useSafeArea: true,
      builder: (context) => MoreSheet(host: widget.host),
    );
    _open = false;
    if (!mounted) return;
    if (choice != null) {
      await _run(choice);
    } else if (widget.phone.more.value) {
      widget.phone.closeMore();
    }
  }

  Future<void> _run(MoreChoice choice) async {
    switch (choice) {
      case MorePlaceChoice(:final tab):
        widget.phone.openFromMore(tab);
      case MoreSyncChoice():
        widget.phone.closeMore();
        widget.host.openSyncPanel(widget.host.context());
      case MoreMenuChoice(:final part):
        widget.phone.closeMore();
        await widget.host.openMenuPart(part);
      case MoreAttachmentsChoice():
        widget.phone.closeMore();
        widget.host.openAttachments();
      case MoreTrashChoice():
        widget.phone.closeMore();
        widget.host.openTrash(widget.host.context());
    }
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
