/// The building blocks of the settings list.
///
/// Every setting is one shape (issue #172): its **label** with the
/// **description** under it, and the **control** beside them, in a column
/// capped at [settingsRowMaxWidth]. The cap is what keeps the control by its
/// label: at the far edge of a wide window it was lost, which is why #172
/// had put it under the text. The phone and the desktop share the shape — a
/// setting reads the same on both — and there is one row widget per kind of
/// control, not one per platform:
///
/// * [SettingsSwitchRow]: a switch, flipped in place;
/// * [SettingsValueRow]: the current value, opening the dialog that changes
///   it — or, with no value, a way to another screen;
/// * [SettingsActionRow]: something that happens now (export the log);
/// * [SettingsRowFrame]: the shape itself, and a fact with nothing to
///   change (the library's path).
///
/// The dialogs the value rows open are in `settings_dialogs.dart`.
library;

import 'package:flutter/material.dart';
import 'package:niman/src/ui/action_sheet.dart';
import 'package:niman/src/ui/app_switch.dart';
import 'package:niman/src/ui/pointer_density.dart';
import 'package:niman/src/ui/settings_dialogs.dart';
import 'package:niman/src/ui/settings_row_text.dart';
import 'package:niman/src/ui/strings.dart';

export 'package:niman/src/ui/settings_dialogs.dart';

/// How wide a settings row's text and control may run: a readable line,
/// the same measure the note column keeps (#171).
const double settingsRowMaxWidth = 620;

/// Where a section's rows are kept, said beside its heading.
enum SettingsScope {
  /// On this device only: `LibraryConfig.deviceKeys`, and the app's own.
  device,

  /// With the library, so on every device that opens it.
  library;

  String get _caption => switch (this) {
    SettingsScope.device => AppStrings.settingsScopeDevice,
    SettingsScope.library => AppStrings.settingsScopeLibrary,
  };

  IconData get _icon => switch (this) {
    SettingsScope.device => Icons.devices_outlined,
    SettingsScope.library => Icons.folder_outlined,
  };
}

/// A settings section heading.
final class SettingsSection extends StatelessWidget {
  /// Creates the heading shown above a group of settings rows.
  const new(this.title, {this.scope, super.key});

  /// The group's name.
  final String title;

  /// Where the group's rows are kept, when the page mixes them.
  final SettingsScope? scope;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    final scope = this.scope;
    final heading = Text(
      title,
      style: theme.textTheme.labelLarge?.copyWith(
        color: theme.colorScheme.primary,
      ),
    );
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 6),
      child: scope == null
          ? heading
          // The caption goes to a line of its own where both do not fit.
          : Wrap(
              spacing: 10,
              runSpacing: 2,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                heading,
                Text.rich(
                  TextSpan(
                    children: [
                      WidgetSpan(
                        alignment: PlaceholderAlignment.middle,
                        child: Icon(scope._icon, size: 14, color: muted),
                      ),
                      const WidgetSpan(child: SizedBox(width: 4)),
                      TextSpan(text: scope._caption),
                    ],
                  ),
                  style: theme.textTheme.bodySmall?.copyWith(color: muted),
                ),
              ],
            ),
    );
  }
}

/// A line over a page's rows, about all of them.
final class SettingsIntro extends StatelessWidget {
  /// The line reading [text].
  const new(this.text, {super.key});

  /// What the line says.
  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      child: Text(
        text,
        style: theme.textTheme.bodySmall?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }
}

/// The shape every settings row shares: [title] with [description] under it,
/// and what the row does beside them, in a column capped at
/// [settingsRowMaxWidth].
///
/// [value] and [trailing] (a chevron) sit on the title's line, the value
/// under the text when the line is too short for both ([SettingsRowText]).
/// [end] (a switch) sits beside the title and the description together, and
/// [control] (a slider) under them. [onTap] makes the whole row a target.
///
/// A row that cannot be used now says why: [disabledNote] greys it, drops
/// the tap and takes [description]'s place. One that only waits for work the
/// page already shows ([waiting]) is greyed and keeps its text: nothing on the
/// page moves when that work begins or ends. There is no other way to grey a
/// row.
final class SettingsRowFrame extends StatelessWidget {
  /// Creates the row for [title].
  const new({
    required this.title,
    this.description,
    this.warning,
    this.value,
    this.trailing,
    this.end,
    this.control,
    this.onTap,
    this.disabledNote,
    this.waiting = false,
    this.destructive = false,
    super.key,
  });

  /// The setting's name.
  final String title;

  /// Whether [title] reads in the error colour.
  final bool destructive;

  /// What the setting does, or — for a fact — what it is.
  final String? description;

  /// What is wrong with the setting as it stands, under [description]
  /// behind a warning icon.
  final String? warning;

  /// The current value.
  final Widget? value;

  /// At the end of the title's line.
  final Widget? trailing;

  /// Beside the title and the description.
  final Widget? end;

  /// What changes the setting, under the text.
  final Widget? control;

  /// A tap anywhere on the row.
  final VoidCallback? onTap;

  /// Why the row cannot be used now; null for a row that can.
  final String? disabledNote;

  /// Whether the row waits for work the page shows elsewhere.
  final bool waiting;

  /// Over and under the text; [end] is a target of its own size and takes
  /// that room too, so a switch makes no row taller.
  static const EdgeInsets _textPadding = EdgeInsets.symmetric(vertical: 10);

  @override
  Widget build(BuildContext context) {
    final enabled = disabledNote == null && !waiting;
    final value = this.value;
    final trailing = this.trailing;
    final end = this.end;
    final control = this.control;
    // The reason is what the greyed row is read for: it stays legible.
    Widget greyed(Widget child) =>
        enabled ? child : Opacity(opacity: 0.45, child: child);
    final theme = Theme.of(context);
    // A list's sizes under a thumb; a pointer's rows are closer and smaller.
    final titleStyle = pointerDense(theme)
        ? theme.textTheme.titleSmall
        : theme.textTheme.bodyLarge;
    final text = Padding(
      padding: _textPadding,
      child: SettingsRowText(
        title: greyed(
          Text(
            title,
            style: destructive
                ? titleStyle?.copyWith(color: theme.colorScheme.error)
                : titleStyle,
          ),
        ),
        note: _note(theme),
        value: value == null ? null : greyed(value),
        trailing: trailing == null ? null : greyed(trailing),
      ),
    );
    Widget row = Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Align(
        alignment: AlignmentDirectional.centerStart,
        heightFactor: 1,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: settingsRowMaxWidth),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (end == null)
                text
              else
                Row(
                  children: [
                    Expanded(child: text),
                    const SizedBox(width: 16),
                    greyed(end),
                  ],
                ),
              if (control != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: greyed(control),
                ),
            ],
          ),
        ),
      ),
    );
    row = ConstrainedBox(
      constraints: const BoxConstraints(minHeight: kMinInteractiveDimension),
      child: row,
    );
    if (onTap != null) {
      row = InkWell(onTap: enabled ? onTap : null, child: row);
    }
    return MergeSemantics(child: row);
  }

  /// The description, or the reason in its place, and the warning.
  Widget? _note(ThemeData theme) {
    final description = disabledNote ?? this.description;
    final warning = this.warning;
    if (description == null && warning == null) return null;
    final descriptionStyle = pointerDense(theme)
        ? theme.textTheme.bodySmall
        : theme.textTheme.bodyMedium;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (description != null)
          Text(
            description,
            style: descriptionStyle?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        if (warning != null)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Row(
              children: [
                Icon(
                  Icons.warning_amber_outlined,
                  size: 16,
                  color: theme.colorScheme.error,
                ),
                const SizedBox(width: 6),
                Expanded(child: Text(warning, style: descriptionStyle)),
              ],
            ),
          ),
      ],
    );
  }
}

/// What ends a row's title line, in a box of one size: a spinner taking the
/// chevron's place moves nothing.
final class _RowEnd extends StatelessWidget {
  const new chevron() : busy = false;

  const new busy() : busy = true;

  final bool busy;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: 24,
    child: busy
        ? const Padding(
            padding: EdgeInsets.all(2),
            child: CircularProgressIndicator(strokeWidth: 2),
          )
        : Icon(
            Icons.chevron_right,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
  );
}

/// A setting that is on or off: the switch sits beside the text, as on
/// Features, and a tap anywhere on the row flips it.
final class SettingsSwitchRow extends StatelessWidget {
  /// Creates the row for [title], currently [value].
  const new({
    required this.title,
    required this.value,
    required this.onChanged,
    this.description,
    this.disabledNote,
    super.key,
  });

  /// The setting's name.
  final String title;

  /// What turning it on does.
  final String? description;

  /// Whether it is on.
  final bool value;

  /// Flips it.
  final ValueChanged<bool> onChanged;

  /// Why it cannot be flipped now: see [SettingsRowFrame.disabledNote].
  final String? disabledNote;

  @override
  Widget build(BuildContext context) {
    return SettingsRowFrame(
      title: title,
      description: description,
      disabledNote: disabledNote,
      onTap: () => onChanged(!value),
      end: AppSwitch(
        value: value,
        onChanged: disabledNote == null ? onChanged : null,
      ),
    );
  }
}

/// A setting with a current value, tapped to change it.
///
/// [value] reads at the end of the title's line, before the chevron, or
/// under the text when it does not fit there; the tap opens the dialog that
/// changes it. A null [value] makes it a way to another screen: the chevron
/// alone. A [choice] says that the tap opens a list of values: where a
/// pointer is the value reads as the drop-down it is, with no chevron.
final class SettingsValueRow extends StatelessWidget {
  /// Creates a row for [title] currently reading [value].
  const new({
    required this.title,
    required this.onTap,
    this.value,
    this.subtitle,
    this.badge,
    this.warning,
    this.disabledNote,
    this.waiting = false,
    this.choice = false,
    super.key,
  });

  /// The setting's name.
  final String title;

  /// Whether the tap opens `showSettingsChoice`, rather than a dialog or a
  /// screen.
  final bool choice;

  /// The current value; null for a way to another screen.
  final String? value;

  /// What the setting does, under the title.
  final String? subtitle;

  /// A quiet word after the value: a folder the library does not have yet
  /// says it is still to create (issue #104). Nothing is wrong with it, so
  /// it wears no icon.
  final String? badge;

  /// What is wrong with the value: see [SettingsRowFrame.warning].
  final String? warning;

  /// Why it cannot be changed now: see [SettingsRowFrame.disabledNote].
  final String? disabledNote;

  /// See [SettingsRowFrame.waiting].
  final bool waiting;

  /// Opens whatever changes the setting.
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final value = this.value;
    // The value's place on screen, for a pointer's drop-down to open under
    // (#712), whichever part of the row was clicked.
    BuildContext? shown;
    final dropDown = choice && pointerDense(Theme.of(context));
    void tap() {
      final at = shown == null || !shown!.mounted ? null : menuAnchorOf(shown!);
      anchorSettingsChoice(
        at == null ? null : Rect.fromLTWH(at.left, at.bottom, at.width, 0),
      );
      onTap();
    }

    return SettingsRowFrame(
      title: title,
      description: subtitle,
      warning: warning,
      disabledNote: disabledNote,
      waiting: waiting,
      onTap: value == null ? onTap : tap,
      trailing: dropDown ? null : const _RowEnd.chevron(),
      value: value == null
          ? null
          : Builder(
              builder: (context) {
                shown = context;
                final read = _RowValue(value: value, badge: badge);
                return dropDown ? _DropDown(child: read) : read;
              },
            ),
    );
  }
}

/// The frame of a value picked from a list: a drop-down's.
final class _DropDown extends StatelessWidget {
  const new({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      constraints: const BoxConstraints(minWidth: 120, minHeight: 30),
      padding: const EdgeInsetsDirectional.only(start: 10, end: 4),
      decoration: BoxDecoration(
        border: Border.all(color: scheme.outlineVariant),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Flexible(child: child),
          const SizedBox(width: 4),
          Icon(Icons.arrow_drop_down, color: scheme.onSurfaceVariant),
        ],
      ),
    );
  }
}

/// A row's current value and the word after it, read as the value of the
/// row's one semantics node rather than as part of its name.
final class _RowValue extends StatelessWidget {
  const new({required this.value, this.badge});

  final String value;
  final String? badge;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    final badge = this.badge;
    final text = Text(
      value,
      style: theme.textTheme.bodyMedium?.copyWith(color: muted),
    );
    return Semantics(
      value: badge == null ? value : '$value, $badge',
      excludeSemantics: true,
      child: badge == null
          ? text
          : Wrap(
              spacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                text,
                Text(
                  badge,
                  style: theme.textTheme.labelMedium?.copyWith(color: muted),
                ),
              ],
            ),
    );
  }
}

/// Something that happens now — export the log, check for updates — with
/// what it last did as its description.
final class SettingsActionRow extends StatelessWidget {
  /// Creates the row for [title], run by [onTap].
  const new({
    required this.title,
    required this.onTap,
    this.description,
    this.busy = false,
    this.disabledNote,
    this.waiting = false,
    this.destructive = false,
    super.key,
  });

  /// What the action does.
  final String title;

  /// More about it, or its last outcome.
  final String? description;

  /// Whether it is running now: a spinner, and no second tap.
  final bool busy;

  /// Why it cannot run now: see [SettingsRowFrame.disabledNote].
  final String? disabledNote;

  /// See [SettingsRowFrame.waiting].
  final bool waiting;

  /// Whether it undoes something that is hard to get back (disconnecting
  /// a library from its server): the title reads in the error colour.
  final bool destructive;

  /// Runs it.
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SettingsRowFrame(
      title: title,
      description: description,
      disabledNote: disabledNote,
      waiting: waiting,
      destructive: destructive,
      onTap: busy ? null : onTap,
      trailing: busy ? const _RowEnd.busy() : const _RowEnd.chevron(),
    );
  }
}
