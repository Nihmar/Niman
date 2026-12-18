/// The command palette (#155) as one search: a field over whatever is on
/// screen, and under it the notes, the tasks, the commands and the settings
/// that answer it, with the chips All, Notes, Tasks and Commands at the field's
/// right to keep to one of them.
///
/// Typing filters all of them; ↑↓ move, ↵ runs the command, opens the note or
/// the task, `Tab` moves between the chips, esc dismisses — the footer says
/// so, so nobody has to be taught it. The last row, always there when
/// something is typed, lists every result in the Search column. With nothing
/// typed it offers what was used last.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:niman/src/core/settings/library_features.dart';
import 'package:niman/src/home/home_action.dart';
import 'package:niman/src/search/task_events.dart';
import 'package:niman/src/ui/app_shortcuts.dart';
import 'package:niman/src/ui/home/home_icons.dart';
import 'package:niman/src/ui/keyboard_presence.dart';
import 'package:niman/src/ui/palette/palette_action_line.dart';
import 'package:niman/src/ui/palette/palette_choice.dart';
import 'package:niman/src/ui/palette/palette_command.dart';
import 'package:niman/src/ui/palette/palette_command_line.dart';
import 'package:niman/src/ui/palette/palette_field.dart';
import 'package:niman/src/ui/palette/palette_filter.dart';
import 'package:niman/src/ui/palette/palette_footer.dart';
import 'package:niman/src/ui/palette/palette_heading.dart';
import 'package:niman/src/ui/palette/palette_list.dart';
import 'package:niman/src/ui/palette/palette_match.dart';
import 'package:niman/src/ui/palette/palette_note_line.dart';
import 'package:niman/src/ui/palette/palette_note_search.dart';
import 'package:niman/src/ui/palette/palette_off_command.dart';
import 'package:niman/src/ui/palette/palette_reveal.dart';
import 'package:niman/src/ui/palette/palette_row.dart';
import 'package:niman/src/ui/palette/palette_setting.dart';
import 'package:niman/src/ui/palette/palette_setting_line.dart';
import 'package:niman/src/ui/palette/palette_show_all_line.dart';
import 'package:niman/src/ui/palette/palette_task_line.dart';
import 'package:niman/src/ui/palette/palette_tasks.dart';
import 'package:niman/src/ui/palette/pinned_commands.dart';
import 'package:niman/src/ui/strings.dart';

List<PaletteSetting> _noSettings() => const [];

/// Shows the palette on the chip [filter] and resolves to what was picked, or
/// null.
///
/// [commands] are the ones that can run here and now. [searchNotes] finds
/// the notes by name and [searchText], when given, the ones whose text holds
/// the words; [tasks] lists the open tasks, none when null. [settings] is
/// read once, when a text first needs it. [onTogglePin] pins and unpins a
/// command (#208); null leaves the pins out. [offCommands] are the commands
/// whose feature is off: never listed, they only let the palette say so when a
/// query matches nothing else of the commands. [top] is how far under the
/// window's top the panel hangs, [showAll] whether there is a last row, with
/// the Search column to list the results in, and [beside] whether they open
/// beside the open note.
Future<PaletteChoice?> showCommandPalette(
  BuildContext context, {
  required List<PaletteCommand> commands,
  required Future<List<String>> Function(String query) searchNotes,
  Future<List<String>> Function(String query)? searchText,
  PaletteTasks? tasks,
  List<AppCommand> recentCommands = const [],
  List<String> recentNotes = const [],
  List<PaletteSetting> Function() settings = _noSettings,
  List<PaletteOffCommand> offCommands = const [],
  Future<List<HomeAction>> Function()? homeActions,
  PaletteFilter filter = PaletteFilter.all,
  void Function(AppCommand command)? onTogglePin,
  bool beside = true,
  bool showAll = true,
  double top = CommandPalette.defaultTop,
}) {
  return showGeneralDialog<PaletteChoice>(
    context: context,
    barrierDismissible: true,
    barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
    barrierColor: Colors.black26,
    transitionDuration: const Duration(milliseconds: 120),
    pageBuilder: (context, _, _) => CommandPalette(
      commands: commands,
      offCommands: offCommands,
      searchNotes: searchNotes,
      searchText: searchText,
      tasks: tasks,
      recentCommands: recentCommands,
      recentNotes: recentNotes,
      settings: settings,
      homeActions: homeActions,
      onTogglePin: onTogglePin,
      filter: filter,
      beside: beside,
      showAll: showAll,
      top: top,
    ),
  );
}

/// The palette's panel.
final class CommandPalette extends StatefulWidget {
  /// A palette over [commands] and the notes [searchNotes] finds.
  const new({
    required this.commands,
    required this.searchNotes,
    this.searchText,
    this.tasks,
    this.recentCommands = const [],
    this.recentNotes = const [],
    this.settings = _noSettings,
    this.offCommands = const [],
    this.homeActions,
    this.onTogglePin,
    this.filter = PaletteFilter.all,
    this.beside = true,
    this.showAll = true,
    this.top = defaultTop,
    super.key,
  });

  /// The commands on offer.
  final List<PaletteCommand> commands;

  /// The commands that would be on offer but for their feature being off
  /// (#1109).
  final List<PaletteOffCommand> offCommands;

  /// Finds notes by name.
  final Future<List<String>> Function(String query) searchNotes;

  /// Finds the notes whose text holds the words, asked when few have them in
  /// their name; null asks for none.
  final Future<List<String>> Function(String query)? searchText;

  /// The open tasks the Tasks chip and group list; null has neither.
  final PaletteTasks? tasks;

  /// Commands used lately, most recent first.
  final List<AppCommand> recentCommands;

  /// Notes opened lately, most recent first.
  final List<String> recentNotes;

  /// The settings rows the search can answer with (#229), read once, the
  /// first time something is typed: a setting is the rarest of what the
  /// palette finds and the slowest to want.
  final List<PaletteSetting> Function() settings;

  /// The Home's actions (#535), read once the palette is up so it never
  /// waits on the file; null for none.
  final Future<List<HomeAction>> Function()? homeActions;

  /// Pins or unpins a command (#208); null leaves the pins out.
  final void Function(AppCommand command)? onTogglePin;

  /// The chip the palette opens on.
  final PaletteFilter filter;

  /// Whether the last row's results open beside the open note: a phone's
  /// open as its page.
  final bool beside;

  /// Whether a text typed has the last row, which lists every result: not
  /// with the search switched off.
  final bool showAll;

  /// How far under the window's top the panel hangs.
  final double top;

  /// How wide the panel runs.
  static const double width = 620;

  /// The panel's room above it where nothing anchors it.
  static const double defaultTop = 64;

  @override
  State<CommandPalette> createState() => _CommandPaletteState();
}

final class _CommandPaletteState extends State<CommandPalette> {
  final TextEditingController _query = TextEditingController();
  final ScrollController _scroll = ScrollController();

  /// The selected row's, to bring it into view when the arrows move it.
  final GlobalKey _selectedRow = GlobalKey();
  late final PaletteNoteSearch _search = PaletteNoteSearch(
    byName: widget.searchNotes,
    inText: widget.searchText == null
        ? null
        : (text) => _filter.showsNotes
              ? widget.searchText!(text)
              : Future.value(const []),
    onNames: _namesLanded,
    onText: _textLanded,
  );
  late final Map<AppCommand, PaletteCommand> _byCommand = {
    for (final command in widget.commands) command.command: command,
  };
  late final List<PaletteFilter> _chips = [
    PaletteFilter.all,
    PaletteFilter.notes,
    if (widget.tasks != null) PaletteFilter.tasks,
    PaletteFilter.commands,
  ];
  late PaletteFilter _filter = _chips.contains(widget.filter)
      ? widget.filter
      : PaletteFilter.all;

  List<PaletteCommand> _commands = const [];

  /// The notes the name found, or the recent ones with nothing typed.
  List<String> _notes = const [];

  /// The notes the text found, below the others: adopted once nothing
  /// the pointer or the arrows are on would move for them.
  List<String> _inText = const [];
  List<String>? _heldInText;
  List<TaskEventHit> _tasks = const [];
  List<PaletteSetting>? _allSettings;
  List<PaletteSetting> _settings = const [];
  List<HomeAction> _allActions = const [];
  List<HomeAction> _actions = const [];

  /// The feature the typed text found commands of, none of them on offer
  /// (#1109), or null.
  LibraryFeature? _offFeature;

  /// What the list holds, headings and rows, and the rows ↑↓ walk.
  List<Object> _entries = const [];
  List<PaletteChoice> _items = const [];
  int _selected = 0;

  /// The arrows or the pointer put the selection somewhere since the text
  /// last changed.
  bool _touched = false;

  /// Whether the notes named by the text typed have come in.
  bool _namesIn = false;

  /// Set once something was picked: Enter can arrive both as a key and
  /// as the field's submit, and the second must not pop the screen below.
  bool _chosen = false;

  /// Enter arrived while the notes for the text typed were being looked up:
  /// the choice waits for the fresh list and is made from it, instead of
  /// running a row of the text before (#1034).
  bool _chooseWhenFresh = false;

  @override
  void initState() {
    super.initState();
    _notes = widget.recentNotes.take(8).toList();
    _computeNow('');
    _rebuildList();
    // A pin from a row re-ranks the list under it (#208): the row moves
    // to the pinned head, or leaves it, without reopening the palette.
    PinnedCommands.current.addListener(_onPins);
    unawaited(_loadActions());
  }

  @override
  void dispose() {
    PinnedCommands.current.removeListener(_onPins);
    _search.dispose();
    _query.dispose();
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _loadActions() async {
    final load = widget.homeActions;
    if (load == null) return;
    final actions = await load();
    if (!mounted) return;
    setState(() {
      _allActions = actions;
      _actions = _rankActions(_query.text);
      _rebuildList();
    });
  }

  /// An action's name in the palette: `Home: Meeting…`, like a command.
  static String _actionName(HomeAction action) =>
      '${AppStrings.tabHome}: ${homeActionLabel(action)}'
      '${action.asks ? '…' : ''}';

  /// The actions [query] finds; nothing with nothing typed, so the
  /// palette still opens on what was used.
  List<HomeAction> _rankActions(String query) {
    if (query.trim().isEmpty || !_filter.showsCommands) return const [];
    return paletteRank(
      _allActions,
      query,
      name: _actionName,
      id: (a) => a.id,
    ).take(6).toList();
  }

  void _onPins() {
    if (!mounted) return;
    setState(() {
      _commands = _rankCommands(_query.text);
      _rebuildList();
    });
  }

  List<PaletteCommand> _rankCommands(String query) {
    if (!_filter.showsCommands) return const [];
    final ranked = paletteRank(
      widget.commands,
      query,
      name: (c) => '${c.name} ${c.keywords}',
      id: (c) => c.command,
      recent: widget.recentCommands,
    );
    if (query.trim().isEmpty) {
      // Pinned first, in pinning order, then what was used lately (#208).
      // A pinned command that cannot run here is not among [commands],
      // so it is not listed: the palette offers only what can run.
      final pinned = [
        for (final command in PinnedCommands.current.value)
          ?ranked.where((c) => c.command == command).firstOrNull,
      ];
      return [
        ...pinned,
        ...ranked.where((c) => !pinned.contains(c)),
      ].take(8 + pinned.length).toList();
    }
    return ranked.take(12).toList();
  }

  /// The settings rows [query] finds; nothing with nothing typed, since
  /// the palette opens on what was used, and a setting never was. The rows
  /// are gathered here, once, the first time they are asked for.
  List<PaletteSetting> _rankSettings(String query) {
    if (query.trim().isEmpty || !_filter.showsCommands) return const [];
    return paletteRank(
      _allSettings ??= widget.settings(),
      query,
      name: (s) => '${s.area} ${s.title} ${s.keywords}',
      id: (s) => s.title,
    ).take(5).toList();
  }

  /// The open tasks whose text holds [query]'s words: read from memory.
  List<TaskEventHit> _rankTasks(String query) {
    final tasks = widget.tasks;
    if (tasks == null || !_filter.showsTasks || query.trim().isEmpty) {
      return const [];
    }
    return tasks.hits(query);
  }

  /// The feature [query] found commands of when none is on offer: the
  /// quiet line's, so a list with no command says why (#1109).
  LibraryFeature? _offFeatureFor(String query) {
    if (query.trim().isEmpty || _commands.isNotEmpty) return null;
    if (!_filter.showsCommands) return null;
    return paletteRank(
      widget.offCommands,
      query,
      name: (o) => o.command.name,
      id: (o) => o.command.command,
    ).firstOrNull?.feature;
  }

  /// What the text answers on the spot: everything but the notes.
  void _computeNow(String query) {
    _commands = _rankCommands(query);
    _settings = _rankSettings(query);
    _actions = _rankActions(query);
    _tasks = _rankTasks(query);
    _offFeature = _offFeatureFor(query);
  }

  /// How many of [_commands] are the pinned ones at the head: what the
  /// PINNED heading covers.
  int get _pinnedShown {
    if (_query.text.trim().isNotEmpty) return 0;
    var count = 0;
    for (final command in _commands) {
      if (!PinnedCommands.isPinned(command.command)) break;
      count++;
    }
    return count;
  }

  /// The note the text names, to make: when no note has that name.
  PaletteNewNoteChoice? get _newNote {
    final text = _query.text.trim();
    final command = _byCommand[AppCommand.newNote];
    if (text.isEmpty || command == null || !_namesIn) return null;
    if (!_filter.showsCommands) return null;
    final typed = text.toLowerCase();
    for (final path in _notes) {
      if (paletteNoteName(path).toLowerCase() == typed) return null;
    }
    return PaletteNewNoteChoice(text);
  }

  /// Rebuilds the list and the rows ↑↓ walk from what is held.
  void _rebuildList() {
    _entries = paletteList(
      chip: _filter != PaletteFilter.all,
      notes: _filter.showsNotes ? [..._notes, ..._inText] : const [],
      tasks: _tasks,
      commands: _commands,
      pinned: _pinnedShown,
      actions: _actions,
      newNote: _newNote,
      settings: _settings,
    );
    _items = [
      for (final entry in _entries)
        if (entry is PaletteChoice) entry,
      if (widget.showAll && _query.text.trim().isNotEmpty)
        PaletteShowAllChoice(_query.text),
    ];
  }

  /// How many rows are in the list, the last row set apart not among them.
  int get _listRows =>
      _items.length - (_items.lastOrNull is PaletteShowAllChoice ? 1 : 0);

  /// Pins or unpins the command at [index] of the list, if it is one.
  void _togglePin(int index) {
    final onTogglePin = widget.onTogglePin;
    if (onTogglePin == null) return;
    if (index < 0 || index >= _items.length) return;
    if (_items[index] case PaletteCommandChoice(:final command)) {
      onTogglePin(command);
    }
  }

  /// Rebuilds with [change] made, the selection kept on its row when [keep].
  void _update(VoidCallback change, {bool keep = false}) {
    final held = keep && _selected < _items.length ? _items[_selected] : null;
    setState(() {
      change();
      _rebuildList();
      if (held == null) return;
      final at = _items.indexWhere((row) => samePaletteChoice(row, held));
      _selected = at < 0 ? 0 : at;
    });
    if (_selected >= _items.length) _selected = 0;
  }

  void _refresh(String query) {
    // A new text voids the search in flight and the Enter queued on it.
    _chooseWhenFresh = false;
    _touched = false;
    _namesIn = false;
    _heldInText = null;
    _update(() {
      _inText = const [];
      _computeNow(query);
      if (query.trim().isEmpty) _notes = widget.recentNotes.take(8).toList();
      _selected = 0;
    });
    // Another list, or a shorter one: back to its top, where row 0 is.
    if (_scroll.hasClients) _scroll.jumpTo(_scroll.position.minScrollExtent);
    _askNotes(query);
  }

  void _askNotes(String query) {
    if (_filter == PaletteFilter.tasks) {
      _search.cancel();
    } else {
      _search.ask(query);
    }
  }

  void _setFilter(PaletteFilter filter) {
    if (filter == _filter) return;
    _chooseWhenFresh = false;
    _touched = false;
    _update(() {
      _filter = filter;
      _inText = const [];
      _heldInText = null;
      _computeNow(_query.text);
      _selected = 0;
    });
    if (_scroll.hasClients) _scroll.jumpTo(_scroll.position.minScrollExtent);
    _askNotes(_query.text);
  }

  /// The notes the text names came in: the list is theirs now.
  void _namesLanded(List<String> names) {
    if (!mounted) return;
    final choose = _chooseWhenFresh;
    _update(() {
      _namesIn = true;
      _chooseWhenFresh = false;
      _notes = names.take(20).toList();
    });
    if (choose) _choose();
  }

  /// The notes holding the text came in, after the names: they are listed
  /// under the notes there already, and never move what the pointer or the
  /// arrows are on — one below the notes holds them back (see [_adopt]).
  void _textLanded(List<String> notes) {
    if (!mounted) return;
    _heldInText = notes.take(12).toList();
    _adopt();
  }

  /// Lists the notes held back, unless the selection was put on a row under
  /// the notes: it would move down for them.
  void _adopt() {
    final held = _heldInText;
    if (held == null) return;
    final notes = _filter.showsNotes ? _notes.length + _inText.length : 0;
    if (_touched && _selected >= notes) return;
    _heldInText = null;
    _update(() => _inText = held, keep: true);
  }

  /// Whether Enter has to wait: the notes for what is typed are not in yet,
  /// and what is on the list may be gone when they are.
  bool get _waitsForNotes => _search.pending && _filter.showsNotes;

  /// Selects the row at [index] (the pointer moved onto it).
  void _select(int index) {
    if (index == _selected || index < 0 || index >= _items.length) return;
    _touched = true;
    setState(() => _selected = index);
    _adopt();
  }

  void _move(int step) {
    final count = _items.length;
    if (count == 0) return;
    _touched = true;
    setState(() => _selected = (_selected + step) % count);
    revealPaletteRow(
      _scroll,
      _selectedRow,
      first: _selected == 0,
      last: _selected == _listRows - 1,
    );
    _adopt();
  }

  void _choose([int? index]) {
    final items = _items;
    final at = index ?? _selected;
    if (_chosen || at < 0 || at >= items.length) return;
    // Enter waits for the search for the typed text and chooses from its
    // list (#1034); a tap names the row it hit.
    if (index == null && _waitsForNotes) {
      _chooseWhenFresh = true;
      return;
    }
    _chosen = true;
    Navigator.of(context).pop(items[at]);
  }

  void _leave([PaletteChoice? choice]) {
    if (_chosen) return;
    _chosen = true;
    Navigator.of(context).pop(choice);
  }

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent && event is! KeyRepeatEvent) {
      return KeyEventResult.ignored;
    }
    switch (event.logicalKey) {
      case LogicalKeyboardKey.arrowDown:
        _move(1);
      case LogicalKeyboardKey.arrowUp:
        _move(-1);
      case LogicalKeyboardKey.enter || LogicalKeyboardKey.numpadEnter:
        _choose();
      // Tab and Shift+Tab move between the chips; the field keeps the focus.
      case LogicalKeyboardKey.tab:
        final back = HardwareKeyboard.instance.isShiftPressed;
        _setFilter(_filter.moved(_chips, back ? -1 : 1));
      // Alt+P pins or unpins what is selected (#208): the footer says so.
      case LogicalKeyboardKey.keyP when HardwareKeyboard.instance.isAltPressed:
        _togglePin(_selected);
      case LogicalKeyboardKey.escape:
        _leave();
      default:
        return KeyEventResult.ignored;
    }
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    // The keys shown depend on there being keys to press (#230), and a
    // keyboard can arrive while the palette is open.
    return ListenableBuilder(
      listenable: KeyboardPresence.shared,
      builder: (context, _) => _panelWithKeys(context),
    );
  }

  /// The line of [choice].
  Widget _line(PaletteChoice choice, {required bool keys}) => switch (choice) {
    PaletteCommandChoice(:final command) => PaletteCommandLine(
      command: _byCommand[command]!,
      pin: widget.onTogglePin,
      keys: keys,
    ),
    PaletteActionChoice(:final action) => PaletteActionLine(
      action: action,
      name: _actionName(action),
    ),
    // Dimmed while the search for the typed text is out: they are not its
    // hits yet.
    PaletteNoteChoice(:final path) => Opacity(
      opacity: _search.pending && _notes.contains(path) ? 0.5 : 1,
      child: PaletteNoteLine(path: path),
    ),
    PaletteSettingChoice(:final setting) => PaletteSettingLine(
      setting: setting,
    ),
    PaletteTaskChoice(:final hit) => PaletteTaskLine(
      hit: hit,
      today: widget.tasks!.today(),
    ),
    PaletteNewNoteChoice(:final name) => PaletteCommandLine(
      command: PaletteCommand(
        command: AppCommand.newNote,
        name: AppStrings.paletteNewNote(name),
        binding: _byCommand[AppCommand.newNote]!.binding,
      ),
      keys: keys,
    ),
    PaletteShowAllChoice() => PaletteShowAllLine(
      beside: widget.beside,
      keys: keys,
    ),
    PaletteFeaturesChoice() => const SizedBox.shrink(),
  };

  Widget _panelWithKeys(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final keys = KeyboardPresence.shared.attached;
    final muted = theme.textTheme.bodySmall?.copyWith(
      color: scheme.onSurfaceVariant,
    );
    var index = 0;
    Widget row(PaletteChoice choice) {
      final at = index++;
      return PaletteRow(
        key: Key('palette-item-$at'),
        selected: at == _selected,
        anchor: at == _selected ? _selectedRow : null,
        // The pointer moves the selection with it, as every palette
        // does: the row under the hand is the row ↵ runs and Alt+P pins
        // (0.0.8 test round — pinning acted on a row elsewhere).
        onHover: () => _select(at),
        onTap: () => _choose(at),
        child: _line(choice, keys: keys),
      );
    }

    final showAll = _items.lastOrNull is PaletteShowAllChoice;
    return SafeArea(
      child: Align(
        alignment: Alignment.topCenter,
        child: Padding(
          padding: EdgeInsets.fromLTRB(16, widget.top, 16, 16),
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: CommandPalette.width,
              // The list has what the row set apart under it leaves, as tall
              // as it had before it.
              maxHeight: 520,
            ),
            child: Material(
              key: const Key('command-palette'),
              elevation: 8,
              borderRadius: BorderRadius.circular(10),
              clipBehavior: Clip.antiAlias,
              color: scheme.surfaceContainerHigh,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ColoredBox(
                    color: scheme.surfaceContainerHighest,
                    child: Focus(
                      onKeyEvent: _onKey,
                      child: PaletteField(
                        controller: _query,
                        onChanged: _refresh,
                        onSubmitted: _choose,
                        chips: _chips,
                        selected: _filter,
                        onSelected: _setFilter,
                      ),
                    ),
                  ),
                  const Divider(height: 1),
                  Flexible(
                    child: _listRows == 0
                        ? Padding(
                            padding: const EdgeInsets.all(16),
                            child: Text(
                              AppStrings.paletteNoResults,
                              style: muted,
                            ),
                          )
                        : ListView(
                            controller: _scroll,
                            shrinkWrap: true,
                            padding: const EdgeInsets.symmetric(vertical: 6),
                            children: [
                              for (final entry in _entries)
                                if (entry is PaletteChoice)
                                  row(entry)
                                else
                                  PaletteHeading(entry as String),
                            ],
                          ),
                  ),
                  if (showAll) ...[
                    const Divider(height: 1),
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: row(_items.last),
                    ),
                  ],
                  const Divider(height: 1),
                  PaletteFooter(
                    keys: keys,
                    pinning: widget.onTogglePin != null,
                    offFeature: _offFeature,
                    onOpenFeatures: () => _leave(const PaletteFeaturesChoice()),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
