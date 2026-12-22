import 'dart:async';

import 'package:flutter/material.dart';
import 'package:niman/src/ui/selection_bar/selection_bar_panel.dart';
import 'package:niman/src/ui/selection_bar/selection_bar_placement.dart';
import 'package:niman/src/ui/selection_bar/selection_more_sheet.dart';
import 'package:niman/src/ui/selection_bar/selection_offer.dart';
import 'package:niman/src/ui/selection_bar/text_app.dart';
import 'package:niman/src/ui/selection_bar/text_apps.dart';
import 'package:niman/src/ui/strings.dart';

/// The thumb's menu of a selection: a compact bar beside the words, the
/// colours to highlight in and what is done most on it, the rest behind
/// *More* (docs/design/selection-bar/README.md).
///
/// It takes the place of the system's toolbar, whose five words and an
/// overflow as tall as the screen put every installed app before Niman's own
/// commands. It fills the box it is given, and takes no tap outside itself.
final class SelectionBar extends StatefulWidget {
  /// The bar of [offer], beside a selection whose top is at [above] and
  /// whose bottom at [below].
  const new({
    required this.offer,
    required this.above,
    required this.below,
    required this.gapAbove,
    required this.gapBelow,
    super.key,
  });

  /// What is offered.
  final SelectionOffer offer;

  /// The middle of the selection's top, in the coordinates of the box the
  /// bar is placed in.
  final Offset above;

  /// The middle of its bottom.
  final Offset below;

  /// What is left free over the selection.
  final double gapAbove;

  /// What is left free under it, for the handles.
  final double gapBelow;

  @override
  State<SelectionBar> createState() => _SelectionBarState();
}

final class _SelectionBarState extends State<SelectionBar> {
  /// Whether the *More* sheet is over the page: the bar steps aside, and is
  /// back if the sheet is closed on nothing.
  bool _aside = false;

  /// Whether the sheet is on its way: the text and the apps are waited for,
  /// and a second tap meanwhile opens no second one.
  bool _opening = false;

  @override
  void initState() {
    super.initState();
    // Asked now, so the sheet knows the apps by the time it is opened.
    unawaited(_apps?.prepare());
  }

  /// The apps the text may be handed to, if any.
  TextApps? get _apps => widget.offer.leaves ? TextApps.platform : null;

  Future<void> _more() async {
    if (_opening) return;
    _opening = true;
    final offer = widget.offer;
    final apps = _apps;
    final messenger = ScaffoldMessenger.maybeOf(context);
    offer.hold?.call();
    await apps?.prepare();
    final text = await offer.text();
    if (!mounted) return;
    setState(() => _aside = true);
    final choice = await showSelectionMoreSheet(
      context,
      offer: offer,
      text: text,
      apps: apps,
    );
    _opening = false;
    if (mounted) setState(() => _aside = false);
    switch (choice) {
      case null:
        break;
      case SelectionMoreCommand(:final command):
        command.run();
      case SelectionMoreApp(:final app):
        offer.done();
        await _open(app, text, apps!, messenger);
    }
  }

  Future<void> _open(
    TextApp app,
    String text,
    TextApps apps,
    ScaffoldMessengerState? messenger,
  ) async {
    if (await apps.open(app, text)) return;
    messenger?.showSnackBar(
      SnackBar(content: Text(AppStrings.otherAppsFailed(app.name))),
    );
  }

  @override
  Widget build(BuildContext context) => Visibility(
    visible: !_aside,
    maintainState: true,
    maintainAnimation: true,
    maintainSize: true,
    child: SelectionBarPlacement(
      above: widget.above,
      below: widget.below,
      gapAbove: widget.gapAbove,
      gapBelow: widget.gapBelow,
      child: SelectionBarPanel(
        offer: widget.offer,
        onMore: () => unawaited(_more()),
      ),
    ),
  );
}
