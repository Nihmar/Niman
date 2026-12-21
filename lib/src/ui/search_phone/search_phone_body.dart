import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:niman/src/core/settings/library_features.dart';
import 'package:niman/src/library/session.dart';
import 'package:niman/src/search/task_events.dart';
import 'package:niman/src/ui/hidden_slot.dart';
import 'package:niman/src/ui/search_memory.dart';
import 'package:niman/src/ui/search_phone/search_phone_chip.dart';
import 'package:niman/src/ui/search_phone/search_phone_chips.dart';
import 'package:niman/src/ui/search_phone/search_phone_commands.dart';
import 'package:niman/src/ui/search_phone/search_phone_host.dart';
import 'package:niman/src/ui/search_phone/search_phone_tasks.dart';
import 'package:niman/src/ui/search_task_events.dart';

/// What sits under the phone's query box: the chips, and the list the chosen
/// one names.
///
/// The notes are the page's own list and are kept: hidden under another chip,
/// they keep their rows and their scroll, and a press on a chip builds none of
/// them again — the page hands them over as one widget, and the body holds
/// only which chip is chosen. The tasks and the commands are made when their
/// chip is chosen and are gone when it is not, so nothing is read or ranked
/// for a list that is not on show; the tasks' count alone is read for the chip.
///
/// The chip chosen stays while the query changes, and a page opened afresh
/// starts on the notes again.
final class SearchPhoneBody extends StatefulWidget {
  /// The body of the page: [notes] is its list of notes and the lines over
  /// it, [notesCount] their count as it is written, or null while it is not
  /// known. [replacing] is replace mode, which has the notes alone.
  const new({
    required this.host,
    required this.session,
    required this.query,
    required this.filtersOn,
    required this.onAddFilter,
    required this.memory,
    required this.canReplace,
    required this.onReplace,
    required this.notesCount,
    required this.replacing,
    required this.notes,
    this.taskEvents,
    this.onOpenTaskEvent,
    this.eventTimesClock = false,
    super.key,
  });

  /// What the shell lends the page.
  final SearchPhoneHost host;

  /// The open library.
  final LibrarySession session;

  /// The query box's text.
  final TextEditingController query;

  /// Whether the query holds a filter.
  final bool filtersOn;

  /// Adds the text of a filter to the query.
  final ValueChanged<String> onAddFilter;

  /// The saved searches, which the app bar's bookmark keeps.
  final SearchMemory memory;

  /// Whether there is something to replace, and what Replace does: the app
  /// bar's button.
  final bool canReplace;

  /// Starts a replace across the matching notes.
  final VoidCallback onReplace;

  /// The notes' count, as it is written, or null.
  final String? notesCount;

  /// Whether replace mode is on.
  final bool replacing;

  /// The list of notes, and what stands over it.
  final Widget notes;

  /// The tasks in memory; null in a host without them.
  final TaskEvents? taskEvents;

  /// Opens a task.
  final void Function(TaskEventHit hit)? onOpenTaskEvent;

  /// Whether a time is read as a clock rather than as written.
  final bool eventTimesClock;

  @override
  State<SearchPhoneBody> createState() => _SearchPhoneBodyState();
}

final class _SearchPhoneBodyState extends State<SearchPhoneBody> {
  SearchPhoneChip _chip = SearchPhoneChip.notes;
  SearchPhoneTasks? _tasks;
  ValueListenable<TickerModeData>? _shown;
  bool _wasShown = true;

  @override
  void initState() {
    super.initState();
    _tasks = _tasksOf(widget.taskEvents);
    widget.host.toolbar.attach(
      query: widget.query,
      memory: widget.memory,
      replace: widget.onReplace,
    );
    widget.host.toolbar.canReplace = widget.canReplace;
  }

  SearchPhoneTasks? _tasksOf(TaskEvents? events) =>
      events == null ? null : SearchPhoneTasks(events);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // The page is kept while another place is on screen: coming back to it is
    // a fresh opening.
    final shown = TickerMode.getValuesNotifier(context);
    if (identical(shown, _shown)) return;
    _shown?.removeListener(_toggled);
    _shown = shown..addListener(_toggled);
  }

  @override
  void didUpdateWidget(covariant SearchPhoneBody oldWidget) {
    super.didUpdateWidget(oldWidget);
    widget.host.toolbar.canReplace = widget.canReplace;
    if (widget.taskEvents != oldWidget.taskEvents) {
      _tasks?.dispose();
      _tasks = _tasksOf(widget.taskEvents);
    }
  }

  @override
  void dispose() {
    widget.host.toolbar.detach();
    _shown?.removeListener(_toggled);
    _tasks?.dispose();
    super.dispose();
  }

  void _toggled() {
    final shown = _shown?.value.enabled ?? false;
    final reopened = shown && !_wasShown;
    _wasShown = shown;
    if (reopened) setState(() => _chip = SearchPhoneChip.notes);
  }

  @override
  Widget build(BuildContext context) {
    final tasks = _tasks;
    final features = widget.session.librarySettings.features;
    return ListenableBuilder(
      listenable: Listenable.merge([widget.query, features, ?tasks]),
      builder: (context, _) {
        final text = widget.query.text.trim();
        final tasksOn =
            tasks != null && features.value.isOn(LibraryFeature.todo);
        // A chip of a feature turned off is gone, and the notes take its place.
        final chip = _chip == SearchPhoneChip.tasks && !tasksOn
            ? SearchPhoneChip.notes
            : _chip;
        // Nothing typed lists the searches remembered, which are the notes'.
        final shown = widget.replacing || text.isEmpty
            ? SearchPhoneChip.notes
            : chip;
        return Column(
          children: [
            if (!widget.replacing)
              SearchPhoneChips(
                selected: chip,
                onSelected: (chip) => setState(() => _chip = chip),
                notes: text.isEmpty ? null : widget.notesCount,
                tasks: tasksOn && text.isNotEmpty
                    ? searchCountLabel(tasks.hits(text).length)
                    : null,
                tasksOn: tasksOn,
                session: widget.session,
                filtersOn: widget.filtersOn,
                onAddFilter: widget.onAddFilter,
              ),
            Expanded(
              key: const Key('search-phone-lists'),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  HiddenSlot(
                    hidden: shown != SearchPhoneChip.notes,
                    child: widget.notes,
                  ),
                  if (shown == SearchPhoneChip.tasks)
                    SearchPhoneTaskList(
                      tasks: tasks!,
                      query: widget.query,
                      onOpen: widget.onOpenTaskEvent,
                      eventTimesClock: widget.eventTimesClock,
                    ),
                  if (shown == SearchPhoneChip.commands)
                    SearchPhoneCommandList(
                      host: widget.host,
                      query: widget.query,
                    ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}
