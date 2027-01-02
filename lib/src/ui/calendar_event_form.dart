/// The Add event form (#730): a day's own event, written from here.
///
/// A start time and an optional end, the text with the tokens both files
/// already use a tap away, a reminder by lead time, and the line exactly
/// as it will be written — the writer's own answer, so the preview can
/// never promise something the file would not hold. It is inline in the
/// dock's journal pane, a panel beside its button in a window's page and a
/// sheet on a phone: a dialog does not go over a calendar (#712).
///
/// A Day row (#1191) moves the event to another day — an added event is
/// written there, an edited one leaves its line for that day's. What moves
/// depends on what is edited (#1225): one occurrence goes there on its own,
/// a series from this occurrence on starts there, and a whole series moves
/// its first day.
///
/// A Repeat row and an Ends row (#1191) make the event a rule: `rec:` and,
/// when it ends, `until:`. The days the rule skips (`except:`) are not on
/// the form, and travel through it untouched.
library;

import 'package:flutter/material.dart';
import 'package:niman/src/calendar/calendar_occurrence_edits.dart';
import 'package:niman/src/calendar/calendar_recurrence.dart';
import 'package:niman/src/calendar/calendar_writer.dart';
import 'package:niman/src/core/recurrence/recurrence_bounds.dart';
import 'package:niman/src/core/recurrence/recurrence_rule.dart';
import 'package:niman/src/core/recurrence/recurrence_unit.dart';
import 'package:niman/src/ui/app_switch.dart';
import 'package:niman/src/ui/calendar_event_day.dart';
import 'package:niman/src/ui/calendar_event_preview.dart';
import 'package:niman/src/ui/calendar_event_repeat.dart';
import 'package:niman/src/ui/calendar_event_times.dart';
import 'package:niman/src/ui/event_repeat_presets.dart';
import 'package:niman/src/ui/form_pair.dart';
import 'package:niman/src/ui/menu_choice_button.dart';
import 'package:niman/src/ui/pointer_density.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:niman/src/ui/todo_date_panel.dart';

/// The lead times the reminder offers, in minutes before the event.
const List<int> calendarReminderLeads = [5, 10, 15, 30, 60];

/// What the Add event form is drawn on.
enum CalendarFormPlace {
  /// A card among the day's, in the dock.
  card,

  /// A panel over a window's page, which is its surface.
  panel,

  /// A phone's sheet, which is its surface.
  sheet,
}

/// The form: fill it and Add writes the event ([draft] given, it edits
/// one instead).
final class CalendarEventForm extends StatefulWidget {
  /// Creates the form for [day].
  ///
  /// [knownTokens] are the `+`/`@`/`#` tokens the two files already use;
  /// [preview] answers the line the writer would write for a draft;
  /// [draft] prefills an edit; [scope] says which occurrences of a repeating
  /// event it edits — for this one only, the event becomes a plain one and
  /// its Repeat and Ends rows are off.
  const new({
    required this.day,
    required this.knownTokens,
    required this.preview,
    required this.onCancel,
    required this.onSave,
    this.draft,
    this.scope,
    this.place = CalendarFormPlace.card,
    super.key,
  });

  /// The day the event is written onto: for an occurrence, its own day.
  final DateTime day;

  /// The tokens both files already use, sigil included.
  final Set<String> knownTokens;

  /// The day's line as [draft] would leave it.
  final String Function(CalendarEventDraft draft) preview;

  /// Leaves without writing.
  final VoidCallback onCancel;

  /// Writes the event.
  final void Function(CalendarEventDraft draft) onSave;

  /// The event being edited, or null when one is added.
  final CalendarEventDraft? draft;

  /// The occurrences an edit covers, or null for an event added or one that
  /// does not repeat.
  final CalendarOccurrenceScope? scope;

  /// What the form is drawn on.
  final CalendarFormPlace place;

  @override
  State<CalendarEventForm> createState() => _CalendarEventFormState();
}

final class _CalendarEventFormState extends State<CalendarEventForm> {
  /// How many suggested tokens the form offers.
  static const int _suggestions = 6;

  late final TextEditingController _text = TextEditingController(
    text: widget.draft?.text ?? '',
  );
  final FocusNode _textFocus = FocusNode();

  /// An added event starts at the next whole hour; an edited one keeps
  /// its own time, an untimed event its none.
  late int? _start = widget.draft == null
      ? _nextHour(DateTime.now())
      : widget.draft!.startMinutes;
  late int? _end = widget.draft?.endMinutes;
  late bool _remind = widget.draft?.reminderMinutes != null;
  late int _lead = _leadOf(widget.draft);

  /// The rule and its end; what the rule skips is kept as it came.
  late RecurrenceRule? _rule = _only ? null : widget.draft?.recurrence?.rule;
  late DateTime? _until = _only ? null : widget.draft?.recurrence?.bounds.until;
  late final Set<DateTime> _except = {
    ...?widget.draft?.recurrence?.bounds.except,
  };
  bool _customOpen = false;

  /// The day the event is written on, and whether its calendar is open.
  late DateTime _day = widget.day;
  bool _dayOpen = false;

  /// Whether this edits one occurrence only, which then stands alone.
  bool get _only => widget.scope == CalendarOccurrenceScope.thisOne;

  @override
  void dispose() {
    _text.dispose();
    _textFocus.dispose();
    super.dispose();
  }

  /// The next whole hour: what an added event starts at until it is
  /// changed.
  static int _nextHour(DateTime now) => ((now.hour + 1) % 24) * 60;

  /// The lead time an edited event's reminder was set with — its own, even
  /// when it is not one of the offered ones — or the default.
  static int _leadOf(CalendarEventDraft? draft) {
    final start = draft?.startMinutes;
    final reminder = draft?.reminderMinutes;
    if (start == null || reminder == null) return 15;
    return start - reminder;
  }

  /// The lead the reminder is written with (#1226): the chosen one, or —
  /// when the start is too early for it — the longest offered one that still
  /// lands on the event's own day, since a calendar line's `rem:` is a clock
  /// time on that day; null with no start, or at midnight, where no lead
  /// fits. The menu shows this one, so what it says is what is written.
  int? get _fittingLead {
    final start = _start;
    if (start == null || start <= 0) return null;
    if (_lead <= start) return _lead;
    final fits = [
      for (final lead in calendarReminderLeads)
        if (lead <= start) lead,
    ];
    return fits.isEmpty ? start : fits.last;
  }

  /// What the form holds, as the writer takes it: null with nothing to
  /// write at all.
  CalendarEventDraft? _draft() {
    final text = _text.text.trim();
    // A time with nothing to say is not an event: the text is what the
    // line is for.
    if (text.isEmpty) return null;
    final start = _start;
    final lead = _fittingLead;
    final reminder = _remind && start != null && lead != null
        ? start - lead
        : null;
    return CalendarEventDraft(
      text: text,
      startMinutes: start,
      endMinutes: _end,
      reminderMinutes: reminder,
      day: _day,
      recurrence: _rule == null
          ? null
          : CalendarRecurrence(
              rule: _rule!,
              bounds: RecurrenceBounds(until: _until, except: _except),
            ),
    );
  }

  /// Moves the event to [day]. What the rule and its end were worked out
  /// from the old day has to follow (#1219): an end before the new first day
  /// would write an event that never shows, so it goes (the Ends row says
  /// so); a preset tied to the day, weekly on its weekday or monthly on its
  /// Nth weekday, becomes the same preset of the new day; a rule the user
  /// built stays.
  void _moveDay(DateTime day) {
    setState(() {
      final rule = _rule;
      if (rule != null) {
        _rule = eventRuleOnDay(rule, from: _day, to: day);
      }
      final until = _until;
      if (until != null && until.isBefore(day)) _until = null;
      _day = day;
      _dayOpen = false;
    });
  }

  void _setRule(RecurrenceRule? rule) {
    setState(() {
      _rule = rule;
      if (rule == null) {
        _until = null;
        _customOpen = false;
      }
    });
  }

  /// Opens the custom editor under the Repeat row, or closes it. An event
  /// with no rule yet starts at every day, so the editor shows what is set.
  void _toggleCustom() {
    if (!_customOpen && _rule == null) {
      _rule = RecurrenceRule(unit: RecurrenceUnit.day);
    }
    setState(() => _customOpen = !_customOpen);
  }

  /// Inserts [token] at the end of the text, spaced, and keeps the caret
  /// there so typing continues after it.
  void _insertToken(String token) {
    final head = _text.text;
    final spaced = head.isEmpty || head.endsWith(' ') ? head : '$head ';
    final text = '$spaced$token ';
    _text.value = TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
    setState(() {});
    _textFocus.requestFocus();
  }

  /// The suggested tokens: the pool the two files carry, without the ones
  /// already written in the field.
  List<String> _suggestionsFor() {
    final written = parseTokens(_text.text);
    final rest = [
      for (final token in widget.knownTokens)
        if (!written.contains(token)) token,
    ]..sort();
    return rest.take(_suggestions).toList();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final pointer = pointerDense(theme);
    final draft = _draft();
    final suggestions = _suggestionsFor();
    final save = FilledButton(
      key: const Key('calendar-event-save'),
      onPressed: draft == null ? null : _save,
      child: Text(
        widget.draft == null ? AppStrings.calendarAdd : AppStrings.todoSave,
      ),
    );
    final sheet = widget.place == CalendarFormPlace.sheet;
    final card = widget.place == CalendarFormPlace.card;
    return Material(
      key: const Key('calendar-event-form'),
      color: card ? scheme.surfaceContainerHighest : Colors.transparent,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: switch (widget.place) {
          CalendarFormPlace.sheet => const EdgeInsets.fromLTRB(4, 0, 4, 4),
          CalendarFormPlace.panel => EdgeInsets.zero,
          CalendarFormPlace.card => const EdgeInsets.fromLTRB(12, 10, 12, 6),
        },
        child: Column(
          // Wrapped, not filled: on a phone the form rides in a bottom
          // sheet, whose loose height it would otherwise take in full and
          // push its own head under the status bar.
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    widget.draft == null
                        ? AppStrings.calendarNewEvent
                        : AppStrings.todoEditAction,
                    style: switch (widget.place) {
                      CalendarFormPlace.sheet => theme.textTheme.titleLarge,
                      CalendarFormPlace.panel =>
                        theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      CalendarFormPlace.card => theme.textTheme.titleSmall,
                    },
                  ),
                ),
                if (sheet) save,
              ],
            ),
            const SizedBox(height: 12),
            // First, for it is the one thing an event cannot do without.
            TextField(
              key: const Key('calendar-event-text'),
              controller: _text,
              focusNode: _textFocus,
              // A phone's keyboard would cover the rest of the form.
              autofocus: widget.place == CalendarFormPlace.panel,
              textInputAction: TextInputAction.done,
              onChanged: (_) => setState(() {}),
              onSubmitted: (_) => _save(),
              decoration: InputDecoration(
                border: const OutlineInputBorder(),
                labelText: AppStrings.captureTitleField,
              ),
            ),
            FormPair(
              firstFlex: 4,
              secondFlex: 5,
              first: CalendarEventDay(
                day: _day,
                onToggle: () => setState(() => _dayOpen = !_dayOpen),
                onPicked: _moveDay,
              ),
              belowFirst: !_dayOpen
                  ? null
                  : TodoDatePanel(
                      key: const Key('calendar-event-day-panel'),
                      initial: _day,
                      onPicked: _moveDay,
                    ),
              second: Padding(
                padding: EdgeInsets.only(top: pointer ? 0 : 6),
                child: CalendarEventTimes(
                  start: _start,
                  end: _end,
                  onStart: (start) => setState(() {
                    _start = start;
                    if (start == null) _remind = false;
                  }),
                  onEnd: (end) => setState(() => _end = end),
                ),
              ),
            ),
            SizedBox(height: pointer ? 12 : 6),
            Wrap(
              spacing: 6,
              runSpacing: pointer ? 6 : 0,
              children: [
                for (final token in suggestions)
                  ActionChip(
                    key: Key('calendar-event-suggest-$token'),
                    label: Text(token),
                    onPressed: () => _insertToken(token),
                  ),
                ActionChip(
                  label: Text(AppStrings.todoAddProject),
                  onPressed: () => _insertToken('+'),
                ),
                ActionChip(
                  label: Text(AppStrings.todoAddContext),
                  onPressed: () => _insertToken('@'),
                ),
                ActionChip(
                  label: Text(AppStrings.todoAddHashtag),
                  onPressed: () => _insertToken('#'),
                ),
              ],
            ),
            CalendarEventRepeat(
              day: _day,
              rule: _rule,
              until: _until,
              enabled: !_only,
              customOpen: _customOpen,
              onRule: _setRule,
              onUntil: (until) => setState(() => _until = until),
              onToggleCustom: _toggleCustom,
            ),
            if (pointer)
              _remindField()
            else
              Row(
                children: [
                  Icon(
                    Icons.alarm_outlined,
                    size: 20,
                    color: scheme.onSurfaceVariant,
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Text(
                      AppStrings.calendarRemindMe,
                      style: theme.textTheme.labelLarge,
                    ),
                  ),
                  if (_remind && _fittingLead != null)
                    MenuChoiceButton<int>(
                      key: const Key('calendar-event-lead'),
                      value: _fittingLead!,
                      options: [
                        for (final lead in _leads(_fittingLead!))
                          (lead, AppStrings.calendarRemindBefore(lead)),
                      ],
                      onChanged: (lead) => setState(() => _lead = lead),
                    ),
                  AppSwitch(
                    key: const Key('calendar-event-remind'),
                    value: _remind && _fittingLead != null,
                    onChanged: _fittingLead == null
                        ? null
                        : (value) => setState(() => _remind = value),
                  ),
                ],
              ),
            if (draft != null &&
                (draft.text.isNotEmpty || draft.startMinutes != null)) ...[
              SizedBox(height: pointer ? 12 : 4),
              Text(
                AppStrings.calendarLinePreview,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                  letterSpacing: 0.6,
                ),
              ),
              const SizedBox(height: 4),
              CalendarEventPreview(
                line: widget.preview(draft),
                body: calendarEventAsText(draft),
              ),
            ],
            if (pointer) const SizedBox(height: 12),
            if (!sheet)
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    key: const Key('calendar-event-cancel'),
                    onPressed: widget.onCancel,
                    child: Text(AppStrings.actionCancel),
                  ),
                  SizedBox(width: pointer ? 8 : 4),
                  save,
                ],
              ),
          ],
        ),
      ),
    );
  }

  /// The reminder as one field, where a pointer picks it from a menu: none,
  /// or how long before.
  Widget _remindField() {
    final fitting = _fittingLead;
    return FormPair(
      first: MenuChoiceButton<int?>(
        key: const Key('calendar-event-lead'),
        value: _remind ? fitting : null,
        decoration: formFieldFrame(label: AppStrings.calendarRemindMe),
        options: [
          (null, AppStrings.todoNoReminder),
          if (fitting != null)
            for (final lead in _leads(fitting))
              (lead, AppStrings.calendarRemindBefore(lead)),
        ],
        onChanged: (lead) => setState(() {
          _remind = lead != null;
          if (lead != null) _lead = lead;
        }),
      ),
      second: const SizedBox.shrink(),
    );
  }

  /// The leads offered: the event's own too, when it is not one of the usual
  /// ones ([fitting]), for editing must not quietly move a reminder that was
  /// set elsewhere. A lead that would land on the day before is not offered.
  Set<int> _leads(int fitting) => {
    ...calendarReminderLeads.where((lead) => lead <= _start!),
    fitting,
  };

  void _save() {
    final draft = _draft();
    if (draft == null) return;
    widget.onSave(draft);
  }
}

/// The `+`/`@`/`#` tokens in [text], sigil included — what the form leaves
/// out of the suggestions.
Set<String> parseTokens(String text) => {
  for (final match in RegExp(r'(?:^|\s)([+@#]\S+)').allMatches(text))
    ?match.group(1),
};
