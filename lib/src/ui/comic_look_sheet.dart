/// How the comics look and read (#1420): the sheet the comic's look button
/// opens and Settings → Look and reading opens too.
///
/// Over one comic it sets the choice made for that comic, which wins over
/// what the comic says of itself and over the library's look; over all the
/// comics it sets the look, the starting point of each. Every pick is kept at
/// once, and an open comic follows it behind the sheet.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:niman/src/comic/comic_choice.dart';
import 'package:niman/src/comic/comic_hints.dart';
import 'package:niman/src/comic/comic_layout.dart';
import 'package:niman/src/comic/comic_look.dart';
import 'package:niman/src/comic/comic_look_source.dart';
import 'package:niman/src/comic/comic_looks.dart';
import 'package:niman/src/comic/comic_recognised.dart';
import 'package:niman/src/comic/comic_width.dart';
import 'package:niman/src/core/custom_theme.dart';
import 'package:niman/src/library/session.dart';
import 'package:niman/src/library/session_comic_look.dart';
import 'package:niman/src/reading/outside_comic_look.dart';
import 'package:niman/src/ui/action_sheet.dart';
import 'package:niman/src/ui/comic_layout_controls.dart';
import 'package:niman/src/ui/comic_look_appearance.dart';
import 'package:niman/src/ui/comic_look_target.dart';
import 'package:niman/src/ui/comic_segments.dart';
import 'package:niman/src/ui/strings.dart';

/// Opens the sheet that sets how the comics look: [session]'s library's, or
/// [source]'s when one is given. With a [target], the comic open in a pane, it
/// opens on that comic's own choices; without one there is no comic to set,
/// and it is the look alone. A pointer's menu grows from [anchor], the
/// control that opened it.
Future<void> showComicLookSheet(
  BuildContext context, {
  LibrarySession? session,
  ComicLookSource? source,
  ComicLookTarget? target,
  Rect? anchor,
}) => showActionSheet<void>(
  context,
  sheetKey: const Key('comic-look-sheet'),
  anchor: anchor,
  title: AppStrings.comicLookTitle,
  maxHeightFraction: 0.9,
  items: (context) => [
    ComicLookPanel(session: session, source: source, target: target),
  ],
);

/// What the sheet sets.
enum _Scope { comic, all }

/// The comic's own choices, or the look of all the comics.
final class ComicLookPanel extends StatefulWidget {
  /// The panel for [source]'s comics, or [session]'s library's when none is
  /// given; [target] is the comic open, when one is.
  new({
    LibrarySession? session,
    ComicLookSource? source,
    this.target,
    super.key,
  }) : assert(session != null || source != null, 'a look to set'),
       source = source ?? SessionComicLook(session!);

  /// Where the look is read from and kept.
  final ComicLookSource source;

  /// The comic open, or null when the sheet is opened from the settings.
  final ComicLookTarget? target;

  @override
  State<ComicLookPanel> createState() => _ComicLookPanelState();
}

final class _ComicLookPanelState extends State<ComicLookPanel> {
  ComicLook? _look;
  double? _automaticWidth;
  List<CustomTheme> _custom = const <CustomTheme>[];
  late ComicChoice _choice = widget.target?.choice ?? const ComicChoice();
  late _Scope _scope = widget.target == null ? _Scope.all : _Scope.comic;

  /// Whether the comics are the ones opened from outside any library, whose
  /// look is the device's.
  bool get _outside => widget.source is OutsideComicLook;

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  Future<void> _load() async {
    final look = await widget.source.look;
    final custom = await widget.source.customThemes();
    final automaticWidth = await widget.source.automaticWidth;
    if (!mounted) return;
    setState(() {
      _look = look;
      _custom = custom;
      _automaticWidth = automaticWidth;
    });
  }

  Future<void> _setLook(ComicLook look) async {
    setState(() => _look = look);
    await widget.source.setLook(look);
  }

  Future<void> _setChoice(ComicChoice choice) async {
    setState(() => _choice = choice);
    await widget.target?.onChoice(choice);
  }

  /// The width's slider moves: the open comic follows it, and the width is
  /// kept when the slider is let go.
  void _adjustWidth(ComicLook look, ComicWidth width) {
    if (_scope == _Scope.comic) {
      final choice = _choice.copyWith(width: width);
      setState(() => _choice = choice);
      widget.target?.onAdjust(choice);
    } else {
      final next = look.copyWith(width: width);
      setState(() => _look = next);
      ComicLooks.preview(next);
    }
  }

  /// A pick of one of the controls: the comic's choice, or the look, as the
  /// sheet is set over one or over all.
  void _pick(
    ComicLook look, {
    required ComicChoice Function(ComicChoice choice) choice,
    required ComicLook Function(ComicLook look) all,
  }) => unawaited(
    _scope == _Scope.comic ? _setChoice(choice(_choice)) : _setLook(all(look)),
  );

  /// What the controls show: the layout the comic is read in, or the
  /// look alone where it is the look that is set.
  ComicLayout _layoutOf(ComicLook look) => _scope == _Scope.comic
      ? ComicLayout.resolve(
          look,
          widget.target?.hints ?? const ComicHints(),
          _choice,
        )
      : ComicLayout.resolve(look, const ComicHints(), const ComicChoice());

  @override
  Widget build(BuildContext context) {
    final look = _look;
    if (look == null) {
      return const Padding(
        padding: EdgeInsets.all(16),
        child: LinearProgressIndicator(),
      );
    }
    final target = widget.target;
    final comic = _scope == _Scope.comic && target != null;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (target != null) _scopeRow(),
        _hint(target),
        if (comic) _recognised(target),
        ComicLayoutControls(
          // What one scope had set is not offered to the other.
          key: ValueKey(_scope),
          layout: _layoutOf(look),
          automaticWidth: _automaticWidth,
          onMode: (mode) => _pick(
            look,
            choice: (c) => c.copyWith(mode: mode),
            all: (l) => l.copyWith(mode: mode),
          ),
          onWidth: (width) => _pick(
            look,
            choice: (c) => c.copyWith(width: width),
            all: (l) => l.copyWith(width: width),
          ),
          onWidthAdjusted: (width) => _adjustWidth(look, width),
          onAxis: (axis) => _pick(
            look,
            choice: (c) => c.copyWith(axis: axis),
            all: (l) => l.copyWith(axis: axis),
          ),
          onDirection: (direction) => _pick(
            look,
            choice: (c) => c.copyWith(direction: direction),
            all: (l) => l.copyWith(direction: direction),
          ),
          onSpreads: (spreads) => _pick(
            look,
            choice: (c) => c.copyWith(spreads: spreads),
            all: (l) => l.copyWith(spreads: spreads),
          ),
          onCoverAlone: (alone) => _pick(
            look,
            choice: (c) => c.copyWith(coverAlone: alone),
            all: (l) => l.copyWith(coverAlone: alone),
          ),
        ),
        if (comic)
          _reset()
        else
          ComicLookAppearance(
            look: look,
            custom: _custom,
            onLook: (look) => unawaited(_setLook(look)),
          ),
        const SizedBox(height: 8),
      ],
    );
  }

  /// What the sheet applies to: this comic, or all of them. From the
  /// settings there is no comic, and no row.
  Widget _scopeRow() => ComicSegments<_Scope>(
    key: const Key('comic-look-scope'),
    title: AppStrings.comicAppliesTo,
    value: _scope,
    options: [
      (_Scope.comic, AppStrings.comicScopeThis),
      (
        _Scope.all,
        _outside ? AppStrings.comicScopeDevice : AppStrings.comicScopeLibrary,
      ),
    ],
    onChanged: (scope) => setState(() => _scope = scope),
  );

  Widget _hint(ComicLookTarget? target) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
    child: Text(
      _scope == _Scope.comic && target != null
          ? AppStrings.comicScopeThisHint(target.name)
          : _outside
          ? AppStrings.comicScopeDeviceHint
          : AppStrings.comicScopeLibraryHint,
      key: const Key('comic-look-hint'),
      style: Theme.of(context).textTheme.bodySmall,
    ),
  );

  /// What the comic said of itself, when it said something.
  Widget _recognised(ComicLookTarget target) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
    child: Wrap(
      spacing: 8,
      runSpacing: 4,
      children: [
        for (final reason in target.recognised)
          Chip(
            key: Key('comic-look-recognised-${reason.name}'),
            visualDensity: VisualDensity.compact,
            avatar: const Icon(Icons.auto_awesome_outlined, size: 16),
            label: Text(switch (reason) {
              ComicRecognised.manga => AppStrings.comicRecognisedManga,
              ComicRecognised.webtoon => AppStrings.comicRecognisedWebtoon,
              ComicRecognised.strips => AppStrings.comicRecognisedStrips,
            }),
          ),
      ],
    ),
  );

  /// Takes the choices made for the comic away. It shows where the sheet is
  /// over one comic, and is disabled while nothing was chosen.
  Widget _reset() => Align(
    alignment: AlignmentDirectional.centerStart,
    child: Padding(
      padding: const EdgeInsets.fromLTRB(8, 8, 8, 0),
      child: TextButton(
        key: const Key('comic-look-reset'),
        onPressed: _choice.isEmpty
            ? null
            : () => unawaited(_setChoice(const ComicChoice())),
        child: Text(
          _outside
              ? AppStrings.comicUseDeviceLook
              : AppStrings.comicUseLibraryLook,
        ),
      ),
    ),
  );
}
