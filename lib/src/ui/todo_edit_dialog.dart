/// Add/edit dialog over one todo.txt line (T-TD-06).
///
/// The dialog edits the description text (with `+`/`@`/`#` completion
/// from the known-token pool; the current tokens also show as removable
/// chips, and three add buttons start a new token even on a fresh task)
/// plus three managed fields — priority, due date and reminder —
/// that rewrite only their own slot ([withKeyValueTag] for `due:`/`rem:`),
/// so unknown tags (`foo:bar`, …) survive verbatim. The Repeat row under the
/// reminder reads and writes the `rec:` tag in the text itself, so a `rec:`
/// typed there and the row are one thing (#1189). A picker the
/// user never touches leaves its text exactly as typed. Resolves to the
/// new raw line, or null on cancel. An edit can also delete the task:
/// tap is how a row is opened on every platform, so the dialog is where
/// deleting is found without knowing the long-press menu exists.
///
/// The description wraps and grows downward rather than scrolling
/// sideways (#267), yet stays one todo.txt line: Enter saves, and a line
/// break never gets in. A wide window gives the dialog more width, and
/// one with the room picks the due date and the reminder in place, under
/// their rows, rather than in pickers stacked over the dialog (#268).
///
/// Typing `[[` in the description lists the library's notes under it, the
/// ones the editor's wikilink panel lists, and picking one writes the link
/// the editor would write (#1152).
library;

import 'package:flutter/material.dart';
import 'package:niman/src/core/logging.dart';
import 'package:niman/src/core/recurrence/recurrence_rule.dart';
import 'package:niman/src/core/recurrence/recurrence_unit.dart';
import 'package:niman/src/core/settings/library_settings.dart';
import 'package:niman/src/links/suggester.dart';
import 'package:niman/src/todo/parser.dart';
import 'package:niman/src/todo/recurring_line.dart';
import 'package:niman/src/todo/reminder_health.dart';
import 'package:niman/src/ui/device_shape.dart';
import 'package:niman/src/ui/form_pair.dart';
import 'package:niman/src/ui/os_pickers.dart';
import 'package:niman/src/ui/pointer_density.dart';
import 'package:niman/src/ui/repeat_custom.dart';
import 'package:niman/src/ui/repeat_row.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:niman/src/ui/todo_completion_list.dart';
import 'package:niman/src/ui/todo_date_panel.dart';
import 'package:niman/src/ui/todo_date_row.dart';
import 'package:niman/src/ui/todo_description_field.dart';
import 'package:niman/src/ui/todo_link_options.dart';
import 'package:niman/src/ui/todo_link_suggestions.dart';
import 'package:niman/src/ui/todo_priority_chips.dart';
import 'package:niman/src/ui/todo_reminder_warning.dart';
import 'package:niman/src/ui/todo_repeat_presets.dart';
import 'package:niman/src/ui/todo_token_chips.dart';
import 'package:niman/src/ui/todo_token_completion.dart';

/// Shows the add ([initial] null) or edit dialog.
///
/// [today] stamps the creation date of an added task and seeds the
/// pickers. [knownTokens] (sigil-included: `+p`, `@c`, `#t`) completes
/// the word under the caret. [due], with no [initial], fills the due date
/// in — Add task from a day (#730). [linkSuggester] gives the library's
/// notes for a `[[` link typed in the text (#1152). [onDelete], given only with
/// [initial], shows Delete: the dialog closes as a cancel, then it runs.
Future<String?> showTodoTaskDialog(
  BuildContext context, {
  required DateTime today,
  TodoTask? initial,
  String text = '',
  DateTime? due,
  Set<String> knownTokens = const <String>{},
  WikilinkSuggester? Function()? linkSuggester,
  VoidCallback? onDelete,
  ReminderHealth health = ReminderHealth.ok,
  Future<bool> Function()? onOpenReminderSettings,
  String? title,
  String? confirmLabel,
}) {
  final phone = !isWideShell(context);
  Widget editor(BuildContext context) => TodoTaskEditor(
    onClose: (line) => Navigator.pop(context, line),
    initial: initial,
    text: text,
    due: due,
    today: today,
    knownTokens: knownTokens,
    linkSuggester: linkSuggester,
    onDelete: initial == null ? null : onDelete,
    health: health,
    onOpenReminderSettings: onOpenReminderSettings,
    title: title,
    confirmLabel: confirmLabel,
    shape: phone ? TodoEditorShape.sheet : TodoEditorShape.dialog,
  );
  // A phone's comes up from under the thumb, over the keyboard, as an
  // event's does.
  return phone
      ? showModalBottomSheet<String>(
          context: context,
          isScrollControlled: true,
          useSafeArea: true,
          builder: editor,
        )
      : showDialog<String>(context: context, builder: editor);
}

/// Description field with token completion, priority dropdown, due and
/// reminder pickers, Cancel/Save (Save stays disabled while the
/// description is blank), and Delete in the title bar when editing: as a
/// dialog, as a phone's sheet, or as the panel beside a tablet's task list
/// (#1266).
final class TodoTaskEditor extends StatefulWidget {
  /// The editor over [initial] (null: a task being added), whose Save and
  /// Cancel hand [onClose] the new line or null.
  const new({
    required this.onClose,
    required this.initial,
    required this.text,
    required this.due,
    required this.today,
    required this.knownTokens,
    required this.linkSuggester,
    required this.onDelete,
    required this.health,
    required this.onOpenReminderSettings,
    required this.title,
    required this.confirmLabel,
    this.shape = TodoEditorShape.dialog,
    super.key,
  });

  /// Closes the editor with the new line, or with null on a cancel.
  final ValueChanged<String?> onClose;

  /// What the editor is drawn as.
  final TodoEditorShape shape;

  /// The task edited; null while one is being added.
  final TodoTask? initial;

  /// A new task's text to start from — a Home action's project and
  /// context (#535), with the caret before them.
  final String text;

  /// The due date a new task starts with, or null.
  final DateTime? due;

  /// The day an added task is stamped with, and the pickers start from.
  final DateTime today;

  /// The tokens the description's completion offers (`+p`, `@c`, `#t`).
  final Set<String> knownTokens;

  /// The notes a `[[` link can name; null offers none.
  final WikilinkSuggester? Function()? linkSuggester;

  /// Deletes the task; null leaves Delete out.
  final VoidCallback? onDelete;

  /// The reminder preconditions as last known; a failing one is warned
  /// about under the reminder row, when one is set. A reminder scheduled
  /// silently is the whole bug this guards (T-TD-07).
  final ReminderHealth health;

  /// Opens the system screen that fixes [health]; null leaves the action
  /// out.
  final Future<bool> Function()? onOpenReminderSettings;

  /// The title and the save button's words when they are not the add or
  /// edit dialog's own.
  final String? title;

  /// The save button's words, when not the dialog's own.
  final String? confirmLabel;

  @override
  State<TodoTaskEditor> createState() => _TodoTaskEditorState();
}

final class _TodoTaskEditorState extends State<TodoTaskEditor> {
  static const AppLogger _log = AppLogger(name: 'todo');

  late final TextEditingController _field = TextEditingController.fromValue(
    TextEditingValue(
      text: widget.initial?.description ?? widget.text,
      selection: TextSelection.collapsed(
        offset: widget.initial == null ? 0 : widget.initial!.description.length,
      ),
    ),
  );
  late final FocusNode _focus = FocusNode();

  /// The notes offered while a `[[` link is typed (#1152).
  late final TodoLinkSuggestions _links = TodoLinkSuggestions(
    _field,
    () => widget.linkSuggester?.call(),
  );

  late String? _priority = widget.initial?.priority;
  late DateTime? _due = widget.initial?.due ?? widget.due;
  late DateTime? _reminder = widget.initial?.reminder;

  /// Whether the pickers were touched (only then is their slot
  /// rewritten — an untouched edit keeps the text byte-identical). A due
  /// date the dialog was opened with counts as touched: it is there to be
  /// written.
  late bool _dueDirty = widget.due != null;
  bool _reminderDirty = false;

  /// The date picked in place right now, on a window with the room; one
  /// at a time.
  _DatePanel? _open;

  /// Where the open panel is, to bring it into view.
  final GlobalKey _panelKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    // Rebuild on focus change so the inline completion suggestions appear
    // and disappear with the field's focus (they must not linger after a
    // pick, which leaves the caret past any token).
    _focus.addListener(_onFocusChanged);
  }

  @override
  void dispose() {
    _focus.removeListener(_onFocusChanged);
    _links.dispose();
    _field.dispose();
    _focus.dispose();
    super.dispose();
  }

  /// [FocusNode] callback: [setState] when focus toggles (see [initState]).
  void _onFocusChanged() {
    if (!_focus.hasFocus) _links.close();
    setState(() {});
  }

  /// Known tokens completing the word under the caret.
  Iterable<String> _options(TextEditingValue value) =>
      todoTokenOptions(value, widget.knownTokens);

  /// Replaces the word under the caret with [selection] (the known-token
  /// completion pick), keeping the rest of the description untouched.
  void _insertOption(String selection) {
    final next = withTodoTokenOption(_field.value, selection);
    if (next == null) return;
    _field.value = next;
    // The list is built from what the field holds, and a programmatic value
    // does not rebuild this widget: without this the pool kept offering the
    // token the caret had just left (#311).
    setState(() {});
  }

  /// The distinct `+`/`@`/`#` tokens of the current field text (parsed
  /// live, so typed tokens appear as chips immediately).
  List<String> _fieldTokens() {
    final task = parseTodoLine(_field.text);
    return <String>{
      for (final value in task.projects) '+$value',
      for (final value in task.contexts) '@$value',
      for (final value in task.hashtags) '#$value',
    }.toList();
  }

  /// Removes [token] from the field text.
  void _removeToken(String token) {
    _log.debug('todo dialog token removed: $token');
    final text = withoutToken(_field.text, token);
    _field.value = TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
    setState(() {});
  }

  /// Starts a `+`/`@`/`#` token at the end of the field text and
  /// focuses it: typing continues the token, with the known-token
  /// completion popup offering matches (T-TD-06). The explicit buttons
  /// matter on a fresh task, where no chips exist yet to reveal that
  /// tokens can be typed.
  void _insertSigil(String sigil) {
    _log.debug('todo dialog token add: $sigil');
    final head = _field.text;
    final spaced = head.isEmpty || head.endsWith(' ') || head.endsWith('\t')
        ? head
        : '$head ';
    final text = '$spaced$sigil';
    _field.value = TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
    _focus.requestFocus();
    setState(() {});
  }

  /// Opens [panel] in place, or closes it when it is open; the other
  /// closes. Scrolls it into view once it is laid out.
  void _toggle(_DatePanel panel) {
    final opening = _open != panel;
    _log.debug(
      'todo dialog ${panel.name} panel ${opening ? 'open' : 'closed'}',
    );
    setState(() => _open = opening ? panel : null);
    if (opening) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _revealPanel());
    }
  }

  /// Scrolls the open panel into view: under the last row, it can open
  /// below the dialog's fold.
  Future<void> _revealPanel() async {
    final panelContext = _panelKey.currentContext;
    if (panelContext == null || !panelContext.mounted) return;
    await Scrollable.ensureVisible(
      panelContext,
      duration: const Duration(milliseconds: 200),
      alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
    );
  }

  /// Picks the due date (writes/updates `due:` on save).
  Future<void> _pickDue() async {
    if (todoPicksInPlace(context)) return _toggle(_DatePanel.due);
    final today = _day(widget.today);
    final picked = await showDayPicker(
      context,
      initialDate: _due ?? today,
      firstDate: todoFirstDate,
      lastDate: todoLastDate,
    );
    if (picked == null || !mounted) {
      return;
    }
    _setDue(picked);
  }

  /// Keeps [picked] as the due date, closing the panel it came from.
  void _setDue(DateTime picked) {
    _log.debug('todo dialog due: ${formatTodoDate(picked)}');
    setState(() {
      _due = picked;
      _dueDirty = true;
      _open = null;
    });
  }

  /// Picks the reminder day and time (writes `rem:` on save).
  Future<void> _pickReminder() async {
    if (todoPicksInPlace(context)) return _toggle(_DatePanel.reminder);
    final today = _day(widget.today);
    final date = await showDayPicker(
      context,
      initialDate: _reminder ?? today,
      firstDate: todoFirstDate,
      lastDate: todoLastDate,
    );
    if (date == null || !mounted) {
      return;
    }
    final time = await showClockPicker(
      context,
      initialTime: TimeOfDay.fromDateTime(_reminder ?? widget.today),
    );
    if (time == null || !mounted) {
      return;
    }
    _setReminder(
      DateTime(date.year, date.month, date.day, time.hour, time.minute),
    );
  }

  /// Keeps [stamp] as the reminder, closing the panel it came from.
  void _setReminder(DateTime stamp) {
    _log.debug('todo dialog reminder: ${formatTodoStamp(stamp)}');
    setState(() {
      _reminder = stamp;
      _reminderDirty = true;
      _open = null;
    });
  }

  /// Writes [rule] as the line's `rec:` (removes it when null): the field
  /// text is where the tag lives, so the row and a typed `rec:` agree.
  void _setRule(RecurrenceRule? rule) {
    _log.debug('todo dialog repeat: ${rule?.token}');
    final text = withKeyValueTag(_field.text, 'rec', rule?.token);
    _field.value = TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
    setState(() {
      if (rule == null && _open == _DatePanel.repeat) _open = null;
    });
  }

  /// Opens the custom editor under the Repeat row, or closes it. A task
  /// with no rule yet starts at every day, so the editor shows what is set.
  void _toggleRepeat(RecurrenceRule? current) {
    if (_open != _DatePanel.repeat && current == null) {
      _setRule(RecurrenceRule(unit: RecurrenceUnit.day));
    }
    _toggle(_DatePanel.repeat);
  }

  /// Builds the result line from the field text and the managed fields.
  String _result(String text) {
    var description = text;
    final initial = widget.initial;
    if (initial == null || _dueDirty) {
      description = withKeyValueTag(
        description,
        'due',
        _due == null ? null : formatTodoDate(_due!),
      );
    }
    if (initial == null || _reminderDirty) {
      description = withKeyValueTag(
        description,
        'rem',
        _reminder == null ? null : formatTodoStamp(_reminder!),
      );
    }
    if (initial == null) {
      return formatTodoLine(
        completed: false,
        creationDate: _day(widget.today),
        description: description,
      );
    }
    return formatTodoLine(
      completed: initial.completed,
      priority: _priority,
      completionDate: initial.completionDate,
      creationDate: initial.creationDate,
      description: description,
    );
  }

  void _save() {
    final text = _field.text.trim();
    if (text.isEmpty) {
      return;
    }
    _log.debug('todo dialog saved');
    widget.onClose(_result(text));
  }

  @override
  Widget build(BuildContext context) {
    final adding = widget.initial == null;
    final tokens = _fieldTokens();
    final wide = MediaQuery.sizeOf(context).width >= wideBreakpoint;
    switch (widget.shape) {
      case TodoEditorShape.panel:
        return _panel(context, adding, tokens);
      case TodoEditorShape.sheet:
        return _sheet(context, adding, tokens);
      case TodoEditorShape.dialog:
        break;
    }
    return AlertDialog(
      title: _title(adding),
      // A phone keeps the dialog's own width; a desktop has the room for a
      // description to read as a sentence (#267).
      content: SizedBox(
        width: wide ? _wideWidth : null,
        child: _content(context, tokens),
      ),
      actions: [
        TextButton(
          onPressed: () => widget.onClose(null),
          child: Text(AppStrings.todoCancel),
        ),
        _saveButton(),
      ],
    );
  }

  Widget _saveButton() => FilledButton(
    key: const Key('todo-dialog-save'),
    onPressed: _field.text.trim().isEmpty ? null : _save,
    child: Text(widget.confirmLabel ?? AppStrings.todoSave),
  );

  /// The editor as a phone's sheet: the title and Save stay in sight over
  /// the fields, which scroll above the keyboard. Dragging it away, or Back,
  /// is its Cancel.
  Widget _sheet(BuildContext context, bool adding, List<String> tokens) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        16,
        0,
        16,
        MediaQuery.viewInsetsOf(context).bottom +
            MediaQuery.paddingOf(context).bottom +
            12,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: DefaultTextStyle.merge(
                  style: Theme.of(context).textTheme.titleLarge,
                  child: _title(adding),
                ),
              ),
              const SizedBox(width: 8),
              _saveButton(),
            ],
          ),
          const SizedBox(height: 12),
          Flexible(child: _content(context, tokens)),
        ],
      ),
    );
  }

  /// The editor as a panel beside the list (#1266): the title and
  /// Delete over the fields, Cancel and Save under them.
  Widget _panel(BuildContext context, bool adding, List<String> tokens) {
    return Padding(
      key: const Key('todo-panel'),
      padding: const EdgeInsets.fromLTRB(20, 12, 12, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DefaultTextStyle.merge(
            style: Theme.of(context).textTheme.titleMedium,
            child: _title(adding),
          ),
          const SizedBox(height: 8),
          Expanded(child: _content(context, tokens)),
          const SizedBox(height: 8),
          OverflowBar(
            alignment: MainAxisAlignment.end,
            spacing: 8,
            children: [
              TextButton(
                onPressed: () => widget.onClose(null),
                child: Text(AppStrings.todoCancel),
              ),
              _saveButton(),
            ],
          ),
        ],
      ),
    );
  }

  /// The title, with Delete at its far end when editing: up in the
  /// corner, well away from Save, and out of the action row, which has
  /// no room for a third button on a phone.
  Widget _title(bool adding) {
    final text = Text(
      widget.title ??
          (adding ? AppStrings.todoAddTitle : AppStrings.todoEditTitle),
    );
    final onDelete = widget.onDelete;
    if (onDelete == null) return text;
    return Row(
      children: [
        Expanded(child: text),
        IconButton(
          key: const Key('todo-dialog-delete'),
          tooltip: AppStrings.todoDeleteAction,
          color: Theme.of(context).colorScheme.error,
          icon: const Icon(Icons.delete_outline),
          onPressed: () => _delete(onDelete),
        ),
      ],
    );
  }

  /// Closes the dialog as a cancel, then deletes: nothing is saved first.
  void _delete(VoidCallback onDelete) {
    _log.debug('todo dialog delete');
    widget.onClose(null);
    onDelete();
  }

  /// The dialog's width on a wide window (#267).
  static const double _wideWidth = 560;

  /// The dialog's body: the description with its completion and tokens,
  /// then the managed fields.
  Widget _content(BuildContext context, List<String> tokens) {
    return SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // The field's label stands on its border, over its top edge.
          const SizedBox(height: 6),
          // Completion is per-token, not whole-value: the word under the
          // caret is replaced, so a fresh task can type a description and
          // then pick `+project`/`@context`/`#tag` without losing it.
          // (flutter's RawAutocomplete would clobber the whole field with
          // the option, so this inline list replaces it as the overlay.)
          TodoDescriptionField(
            controller: _field,
            focusNode: _focus,
            links: _links,
            onSave: _save,
            onEdited: () => setState(() {}),
          ),
          if (_focus.hasFocus && _completions.isNotEmpty)
            // The pick is a tap outside the field, and on the desktops the
            // platform's own `onTapOutside` unfocuses on the pointer *down*:
            // the rebuild that followed removed the entry before the tap
            // could fire, so a suggestion did nothing at all (#311). Inside
            // the field's own tap region, the tap is the field's.
            TextFieldTapRegion(
              child: TodoCompletionList(
                options: _completions,
                onPicked: (option) {
                  _log.debug('todo dialog completion: $option');
                  _insertOption(option);
                },
              ),
            ),
          TodoLinkOptions(suggestions: _links),
          TodoTokenChips(
            tokens: tokens,
            onRemove: _removeToken,
            onAdd: _insertSigil,
          ),
          const SizedBox(height: 8),
          FormPair(
            first: _priorityRow(context),
            second: _dueRow(),
            belowSecond: _open != _DatePanel.due
                ? null
                : TodoDatePanel(
                    key: _panelKey,
                    initial: _due ?? _day(widget.today),
                    onPicked: _setDue,
                  ),
          ),
          _reminderAndRepeat(),
        ],
      ),
    );
  }

  /// The priority: chips after a flag, or a pointer's field.
  Widget _priorityRow(BuildContext context) {
    final choices = TodoPriorityChips(
      current: _priority,
      onChanged: _setPriority,
    );
    const key = Key('todo-dialog-priority');
    if (pointerDense(Theme.of(context))) {
      return KeyedSubtree(key: key, child: choices);
    }
    return Row(
      key: key,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.only(top: 10),
          child: Icon(Icons.flag_outlined, size: 20),
        ),
        const SizedBox(width: 8),
        Expanded(child: choices),
      ],
    );
  }

  Widget _dueRow() => TodoDateRow(
    icon: Icons.event_outlined,
    label: AppStrings.todoSortDue,
    pickKey: const Key('todo-dialog-due'),
    clearKey: const Key('todo-dialog-due-clear'),
    value: _due == null ? null : formatTodoDate(_due!),
    empty: AppStrings.todoNoDueDate,
    onPick: _pickDue,
    onClear: () {
      _log.debug('todo dialog due cleared');
      setState(() {
        _due = null;
        _dueDirty = true;
        if (_open == _DatePanel.due) _open = null;
      });
    },
  );

  Widget _reminderRow() => TodoDateRow(
    icon: Icons.alarm_outlined,
    label: AppStrings.todoReminderBody,
    pickKey: const Key('todo-dialog-reminder'),
    clearKey: const Key('todo-dialog-reminder-clear'),
    value: _reminder == null ? null : formatTodoStamp(_reminder!),
    empty: AppStrings.todoNoReminder,
    onPick: _pickReminder,
    onClear: () {
      _log.debug('todo dialog reminder cleared');
      setState(() {
        _reminder = null;
        _reminderDirty = true;
        if (_open == _DatePanel.reminder) _open = null;
      });
    },
  );

  /// What the reminder has open, and what is wrong with it.
  Widget? _belowReminder() {
    final open = _open == _DatePanel.reminder;
    final warned = _reminder != null && widget.health != ReminderHealth.ok;
    if (!open && !warned) return null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (open)
          TodoReminderPanel(
            key: _panelKey,
            initial: _reminder ?? widget.today,
            onPicked: _setReminder,
          ),
        if (warned)
          TodoReminderWarning(
            health: widget.health,
            onOpenSettings: widget.onOpenReminderSettings,
          ),
      ],
    );
  }

  /// The reminder and the Repeat row, and the custom editor under it when it
  /// is open.
  Widget _reminderAndRepeat() {
    final task = parseTodoLine(_field.text);
    final rule = recurrenceRuleOf(task);
    final value = recurrenceValueOf(task);
    final anchor = _due ?? _day(widget.today);
    return FormPair(
      first: _reminderRow(),
      belowFirst: _belowReminder(),
      second: RepeatRow(
        rule: rule,
        unreadable: rule == null ? value : null,
        anchor: anchor,
        presets: todoRepeatPresets(anchor),
        onChanged: _setRule,
        onCustomInPlace: () => _toggleRepeat(rule),
      ),
      belowSecond: _open != _DatePanel.repeat
          ? null
          : TodoPanelFrame(
              key: _panelKey,
              child: RepeatCustom(
                initial: rule,
                anchor: anchor,
                onChanged: _setRule,
              ),
            ),
    );
  }

  /// The known tokens completing the word under the caret, capped so a huge
  /// vocabulary never floods the dialog.
  List<String> get _completions => _options(_field.value).take(6).toList();

  void _setPriority(String? priority) {
    _log.debug('todo dialog priority: $priority');
    setState(() => _priority = priority);
  }

  /// Truncates [date] to day precision.
  DateTime _day(DateTime date) => DateTime(date.year, date.month, date.day);
}

/// What the task editor is drawn as.
enum TodoEditorShape {
  /// A dialog, in a window.
  dialog,

  /// A sheet from the bottom edge, on a phone.
  sheet,

  /// A panel beside a tablet's task list (#1266).
  panel,
}

/// The date picked in place.
enum _DatePanel {
  /// The due date's calendar.
  due,

  /// The reminder's calendar and time.
  reminder,

  /// The custom repeat editor.
  repeat,
}
