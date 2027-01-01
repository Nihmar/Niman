/// How the books look (#280): the sheet the book's Aa button opens and
/// Settings → Look and reading opens too, on the same values.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:niman/src/core/custom_theme.dart';
import 'package:niman/src/core/settings/library_config.dart';
import 'package:niman/src/epub/epub_hyphens.dart';
import 'package:niman/src/epub/epub_look.dart';
import 'package:niman/src/epub/epub_look_source.dart';
import 'package:niman/src/epub/epub_looks.dart';
import 'package:niman/src/epub/epub_spacing.dart';
import 'package:niman/src/library/session.dart';
import 'package:niman/src/library/session_epub_look.dart';
import 'package:niman/src/ui/action_sheet.dart';
import 'package:niman/src/ui/app_switch_list_tile.dart';
import 'package:niman/src/ui/comic_segments.dart';
import 'package:niman/src/ui/epub_look_slider.dart';
import 'package:niman/src/ui/epub_look_tab.dart';
import 'package:niman/src/ui/epub_look_target.dart';
import 'package:niman/src/ui/epub_look_theme_tab.dart';
import 'package:niman/src/ui/epub_own_look.dart';
import 'package:niman/src/ui/epub_theme.dart';
import 'package:niman/src/ui/strings.dart';

/// What the books' [look] reads as on its Settings row: the face and the
/// size, what changes the reading most.
String epubLookSummary(EpubLook look) {
  final size = AppStrings.textScaleValue(look.textScale);
  return '${epubFontLabel(look.font)} · $size';
}

/// Opens the sheet that sets how the books look: [session]'s library's, or
/// [source]'s when one is given. Every pick is kept at once, and an open book
/// follows it behind the sheet. A pointer's menu grows from [anchor], the
/// control that opened it.
Future<void> showEpubLookSheet(
  BuildContext context, {
  LibrarySession? session,
  EpubLookSource? source,
  EpubLookTarget? target,
  Rect? anchor,
}) => showActionSheet<void>(
  context,
  sheetKey: const Key('epub-look-sheet'),
  anchor: anchor,
  title: AppStrings.epubLookTitle,
  // The book is what the sheet changes: it stays in sight, as it is.
  maxHeightFraction: 0.55,
  scrim: false,
  items: (context) => [
    EpubLookPanel(session: session, source: source, target: target),
  ],
);

/// The books' look, a tab for each group of its settings ([EpubLookTab]).
final class EpubLookPanel extends StatefulWidget {
  /// The panel for [source]'s books, or [session]'s library's when none is
  /// given.
  new({LibrarySession? session, EpubLookSource? source, this.target, super.key})
    : assert(session != null || source != null, 'a look to set'),
      source = source ?? SessionEpubLook(session!);

  /// Where the look is read from and kept.
  final EpubLookSource source;

  /// The book it was opened from; null where there is none, the settings.
  final EpubLookTarget? target;

  @override
  State<EpubLookPanel> createState() => _EpubLookPanelState();
}

final class _EpubLookPanelState extends State<EpubLookPanel>
    with SingleTickerProviderStateMixin {
  /// Steps of 5% between [minTextScale] and [maxBookTextScale], as the
  /// note text size has; a book goes larger than a note (#1274).
  static final int _textScaleSteps = ((maxBookTextScale - minTextScale) * 20)
      .round();

  /// The look of all the books, once read.
  EpubLook? _look;

  /// Whether what is changed is the open book's alone: so the sheet opens for
  /// a book that has something of its own.
  late bool _alone = !(_own?.choice.isEmpty ?? true);

  EpubOwnLook? get _own => widget.target?.own;
  List<CustomTheme> _custom = const <CustomTheme>[];

  /// The notes' column, where the books follow it; null for none.
  double? _notesWidth;

  late final TabController _tabs = TabController(
    length: EpubLookTab.values.length,
    vsync: this,
  );

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final look = await widget.source.look;
    final custom = await widget.source.customThemes();
    final notesWidth = await widget.source.notesColumnWidth;
    if (!mounted) return;
    setState(() {
      _look = look;
      _notesWidth = notesWidth;
      _custom = custom;
    });
  }

  /// Keeps [look], of the open book alone or of all of them; [everywhere] for
  /// what no book has of its own.
  Future<void> _set(EpubLook look, {bool everywhere = false}) async {
    final own = _own;
    if (_alone && !everywhere && own != null) {
      setState(() => own.change(own.look, look));
      return;
    }
    setState(() => _look = look);
    await widget.source.setLook(look);
  }

  /// Shows [look] on the open books, while a slider moves; nothing is kept.
  void _preview(EpubLook look) {
    final own = _own;
    if (_alone && own != null) {
      setState(() => own.change(own.look, look, kept: false));
      return;
    }
    setState(() => _look = look);
    EpubLooks.preview(look);
  }

  @override
  Widget build(BuildContext context) {
    final look = _look;
    if (look == null) {
      return const Padding(
        padding: EdgeInsets.all(16),
        child: LinearProgressIndicator(),
      );
    }
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (_own case final own?) _scope(own),
        TabBar(
          controller: _tabs,
          labelPadding: const EdgeInsets.symmetric(horizontal: 4),
          tabs: [
            for (final tab in EpubLookTab.values)
              Tab(
                key: Key('epub-look-tab-${tab.name}'),
                child: Text(tab.label, overflow: TextOverflow.ellipsis),
              ),
          ],
        ),
        ListenableBuilder(
          listenable: _tabs,
          // As tall as the tallest, so that nothing moves from one to
          // another.
          builder: (context, _) => IndexedStack(
            index: _tabs.index,
            children: [
              for (final tab in EpubLookTab.values)
                Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    ..._contents(tab, _shown(tab, look)),
                    _reset(tab, _shown(tab, look)),
                  ],
                ),
            ],
          ),
        ),
        const SizedBox(height: 8),
      ],
    );
  }

  List<Widget> _contents(EpubLookTab tab, EpubLook look) => [
    if (tab == EpubLookTab.text) ...[_fonts(look), _size(look)],
    if (tab == EpubLookTab.theme)
      EpubLookThemeTab(
        look: look,
        custom: _custom,
        onPick: (look) => unawaited(_set(look, everywhere: true)),
      ),
    if (tab == EpubLookTab.page) _mode(look),
    for (final measure in tab.measures) _measure(measure, look),
    for (final toggle in tab.toggles)
      if (toggle != EpubToggle.pages) _toggle(toggle, look),
  ];

  Widget _measure(EpubMeasure measure, EpubLook look) => EpubLookSlider.measure(
    measure,
    look: look,
    automatic: measure == EpubMeasure.column ? _notesWidth : null,
    disabledLabel: switch (measure) {
      EpubMeasure.weight when !epubHasWeights(look.font) =>
        AppStrings.epubWeightOnlyLiterata,
      // A column wider than the screen is no column.
      EpubMeasure.column when MediaQuery.sizeOf(context).width <= measure.min =>
        AppStrings.epubColumnFull,
      _ => null,
    },
    onAdjust: _preview,
    onPick: (look) => unawaited(_set(look)),
  );

  /// Whether the book is scrolled or turned, as a comic's look asks it.
  Widget _mode(EpubLook look) => ComicSegments<bool>(
    key: const Key('epub-look-pages'),
    title: AppStrings.comicModeTitle,
    value: look.spacing.isOn(EpubToggle.pages),
    options: [
      (false, AppStrings.comicModeStream),
      (true, AppStrings.comicModePages),
    ],
    onChanged: (pages) => unawaited(
      _set(
        look.copyWith(
          spacing: look.spacing.withToggle(EpubToggle.pages, on: pages),
        ),
      ),
    ),
  );

  Widget _toggle(EpubToggle toggle, EpubLook look) {
    final target = widget.target;
    final missing =
        toggle == EpubToggle.hyphenate &&
        target != null &&
        !EpubHyphens.serves(target.language);
    return AppSwitchListTile(
      key: Key('epub-look-${toggle.name}'),
      title: Text(switch (toggle) {
        EpubToggle.justify => AppStrings.epubJustifyTitle,
        EpubToggle.pages => AppStrings.comicModePages,
        EpubToggle.twoPages => AppStrings.epubTwoPagesTitle,
        EpubToggle.hyphenate => AppStrings.epubHyphenateTitle,
      }),
      subtitle: missing ? Text(AppStrings.epubHyphenateMissing) : null,
      value: look.spacing.isOn(toggle) && !missing,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16),
      onChanged:
          missing ||
              toggle == EpubToggle.twoPages &&
                  !look.spacing.isOn(EpubToggle.pages)
          ? null
          : (on) => unawaited(
              _set(
                look.copyWith(spacing: look.spacing.withToggle(toggle, on: on)),
              ),
            ),
    );
  }

  /// Puts the tab's settings back; disabled while there is nothing to.
  Widget _reset(EpubLookTab tab, EpubLook look) {
    final own = tab == EpubLookTab.theme || !_alone ? null : _own;
    final reset = tab.reset(look);
    final VoidCallback? onPressed;
    if (own != null) {
      onPressed = own.choice.isEmpty ? null : () => setState(own.clear);
    } else {
      onPressed = reset == look
          ? null
          : () => unawaited(_set(reset, everywhere: true));
    }
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(8, 8, 8, 0),
        child: TextButton(
          key: Key('epub-look-reset-${tab.name}'),
          onPressed: onPressed,
          child: Text(
            own != null
                ? AppStrings.epubUseSharedLook
                : AppStrings.epubResetTab,
          ),
        ),
      ),
    );
  }

  /// What [tab] shows and changes: the open book's look, or the one of all the
  /// books, [shared] — where the theme and what is around the text always are.
  EpubLook _shown(EpubLookTab tab, EpubLook shared) => switch (_own) {
    final own? when _alone && tab != EpubLookTab.theme => own.look,
    _ => shared,
  };

  /// Whether what is changed is this book's or every book's.
  Widget _scope(EpubOwnLook own) => ListenableBuilder(
    listenable: _tabs,
    builder: (context, _) {
      final shared = _tabs.index == EpubLookTab.theme.index;
      final alone = _alone && !shared;
      return Padding(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SegmentedButton<bool>(
              key: const Key('epub-look-scope'),
              showSelectedIcon: false,
              segments: [
                ButtonSegment(
                  value: true,
                  label: Text(AppStrings.epubScopeThis),
                ),
                ButtonSegment(
                  value: false,
                  label: Text(AppStrings.epubScopeAll),
                ),
              ],
              selected: {alone},
              onSelectionChanged: shared
                  ? null
                  : (picked) => setState(() => _alone = picked.single),
            ),
            const SizedBox(height: 4),
            Text(
              shared
                  ? AppStrings.epubThemeForAll
                  : alone
                  ? AppStrings.epubScopeThisHint
                  : AppStrings.epubScopeAllHint,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      );
    },
  );

  /// The faces, each named in itself.
  Widget _fonts(EpubLook look) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppStrings.epubFontTitle,
          style: Theme.of(context).textTheme.bodyLarge,
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final font in EpubFont.values)
              ChoiceChip(
                key: Key('epub-look-font-${font.name}'),
                label: Text(
                  epubFontLabel(font),
                  style: TextStyle(
                    fontFamily: epubFontFamily(font).family,
                    fontFamilyFallback: epubFontFamily(font).fallback,
                  ),
                ),
                selected: look.font == font,
                onSelected: (_) => unawaited(_set(look.copyWith(font: font))),
              ),
          ],
        ),
      ],
    ),
  );

  /// The text size, shown on the book as the slider moves.
  Widget _size(EpubLook look) => EpubLookSlider(
    sliderKey: const Key('epub-look-size'),
    title: AppStrings.epubTextSizeTitle,
    label: AppStrings.textScaleValue(look.textScale),
    value: look.textScale,
    min: minTextScale,
    max: maxBookTextScale,
    divisions: _textScaleSteps,
    onAdjust: (scale) => _preview(look.copyWith(textScale: scale)),
    onPick: (scale) => unawaited(_set(look.copyWith(textScale: scale))),
  );
}
