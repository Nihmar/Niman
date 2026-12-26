import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:niman/src/editor/toolbar_item.dart';
import 'package:niman/src/ui/format_panel_columns.dart';
import 'package:niman/src/ui/format_panel_layout.dart';
import 'package:niman/src/ui/format_panel_page.dart';
import 'package:niman/src/ui/format_panel_pages.dart';
import 'package:niman/src/ui/format_panel_presence.dart';
import 'package:niman/src/ui/format_panel_tab.dart';
import 'package:niman/src/ui/note_edit_commands.dart';
import 'package:niman/src/ui/note_format_panel_state.dart';

/// The format panel (#1413): the controls the soft keyboard's place holds
/// while the keyboard is put away.
///
/// It sits at the foot of the note's bottom chrome, under the toolbar, and
/// takes [NoteFormatPanelState.visibleHeight] of room: what the keyboard has
/// left of its height. Its tiles are laid out at the full height and clipped
/// to what shows, so they slide in and out with the keyboard instead of
/// being squeezed. The room follows the window's insets frame by frame —
/// that is why it is not inside the chrome's `AnimatedSize`, which would
/// smooth the one thing that must not lag.
///
/// Its three sections are pages that a finger turns ([FormatPanelPages]), or
/// stand side by side where there is room for all of them
/// ([FormatPanelColumns]).
///
/// It is always mounted on a phone, closed it is nothing: that is how it
/// learns what the shell keeps under it before the keyboard ever comes up.
/// While it is open, Back closes it: the shells ask the note first
/// (`NoteViewHandle.handleBack`).
final class NoteFormatPanel extends StatefulWidget {
  /// The panel of [state], pressing through [commands], its tiles lit by
  /// [activeFormats].
  const new({
    required this.state,
    required this.commands,
    required this.activeFormats,
    super.key,
  });

  /// Whether the panel is open, its tab and its height.
  final NoteFormatPanelState state;

  /// What each control does.
  final NoteEditCommands commands;

  /// The formats on at the caret.
  final ValueListenable<Set<ToolbarItem>> activeFormats;

  @override
  State<NoteFormatPanel> createState() => _NoteFormatPanelState();
}

final class _NoteFormatPanelState extends State<NoteFormatPanel>
    with WidgetsBindingObserver {
  bool _measuring = false;
  FormatPanelPresence? _presence;

  /// The sections, built once: the panel's height moves with the keyboard
  /// frame by frame, and they do not. They listen for what changes them.
  late Widget _sections = _buildSections();

  @override
  void initState() {
    super.initState();
    widget.state.hosted = true;
    widget.state.addListener(_report);
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _presence = FormatPanelScope.maybeOf(context);
    widget.state.metricsChanged(View.of(context), silent: true);
  }

  /// Tells the shell whether the panel is on screen: with it up the keyboard
  /// is away, and the shell must not take that for the end of writing.
  void _report() =>
      _presence?.report(widget.state, showing: widget.state.showing);

  @override
  void didChangeMetrics() {
    if (mounted) widget.state.metricsChanged(View.of(context));
  }

  @override
  void didUpdateWidget(NoteFormatPanel oldWidget) {
    super.didUpdateWidget(oldWidget);
    _sections = _buildSections();
  }

  @override
  void dispose() {
    widget.state.hosted = false;
    widget.state.removeListener(_report);
    // The shell rebuilds on the report, which a tree being torn down cannot
    // take: it hears it once the frame is over.
    if (_presence case final presence? when widget.state.showing) {
      final state = widget.state;
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => presence.report(state, showing: false),
      );
    }
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  /// How far the panel's foot is from the window's, when that is more than
  /// the keyboard's own: what the shell keeps under the note (a tab bar, the
  /// gesture bar), which the panel is as tall as the keyboard less.
  void _measure() {
    if (_measuring) return;
    _measuring = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _measuring = false;
      final box = context.findRenderObject();
      if (!mounted || box is! RenderBox || !box.attached || !box.hasSize) {
        return;
      }
      final view = View.of(context);
      final ratio = view.devicePixelRatio;
      final bottom = box.localToGlobal(Offset(0, box.size.height)).dy;
      final under = view.physicalSize.height / ratio - bottom;
      // What is under the panel is the keyboard or the shell's own, whichever
      // is more: the shell's shows once the keyboard is below it, or is
      // gone. Space no more than the keyboard's says nothing about it.
      final inset = view.viewInsets.bottom / ratio;
      if (inset > 0 && under <= inset + 0.5) return;
      widget.state.floorMeasured(under);
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    return ListenableBuilder(
      listenable: state,
      builder: (context, _) {
        _measure();
        final visible = state.visibleHeight;
        return SizedBox(
          width: double.infinity,
          height: visible,
          child: visible <= 0 ? null : _content(context, state),
        );
      },
    );
  }

  Widget _content(BuildContext context, NoteFormatPanelState state) {
    final theme = Theme.of(context);
    final height = state.contentHeight;
    return ClipRect(
      child: OverflowBox(
        alignment: Alignment.topCenter,
        minHeight: height,
        maxHeight: height,
        child: Material(
          key: const Key('format-panel'),
          color: theme.colorScheme.surfaceContainer,
          child: _sections,
        ),
      ),
    );
  }

  Widget _buildSections() => LayoutBuilder(
    builder: (context, constraints) => switch (FormatPanelLayout.of(
      context,
      width: constraints.maxWidth,
      height: constraints.maxHeight,
    )) {
      FormatPanelLayout.columns => FormatPanelColumns(
        page: (tab) => _page(tab, side: true),
      ),
      FormatPanelLayout.pages => FormatPanelPages(
        key: ValueKey(constraints.maxWidth),
        state: widget.state,
        width: constraints.maxWidth,
        page: _page,
      ),
    },
  );

  Widget _page(FormatPanelTab tab, {bool side = false}) =>
      ValueListenableBuilder(
        valueListenable: widget.activeFormats,
        builder: (context, active, _) => FormatPanelPage(
          tab: tab,
          actions: widget.commands.toolbarActions(),
          menus: widget.commands.toolbarMenus(),
          active: active,
          side: side,
        ),
      );
}
