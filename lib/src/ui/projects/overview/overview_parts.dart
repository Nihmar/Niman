/// The parts of a project's Overview (#1593), each drawn from what
/// `readProjectOverview` found.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:niman/src/frontmatter/typed_note.dart';
import 'package:niman/src/projects/project_overview.dart';
import 'package:niman/src/ui/projects/project_icons.dart';
import 'package:niman/src/ui/projects/project_note_picker.dart';
import 'package:niman/src/ui/strings.dart';

/// A part of the Overview: a card with its title.
final class OverviewCard extends StatelessWidget {
  /// The card called [title] around [child].
  const new({required this.title, required this.child, super.key});

  /// What it shows.
  final String title;

  /// The part.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card.outlined(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 6),
              child: Semantics(
                header: true,
                child: Text(title, style: theme.textTheme.titleSmall),
              ),
            ),
            child,
          ],
        ),
      ),
    );
  }
}

/// A row of a part: what it is, and its number at the end.
final class _Row extends StatelessWidget {
  const new({
    required this.name,
    required this.count,
    this.leading,
    this.about,
    this.beside,
    this.onTap,
    super.key,
  });

  final String name;
  final String count;
  final Widget? leading;
  final String? about;
  final Widget? beside;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
        child: Row(
          children: [
            if (leading case final leading?) ...[
              leading,
              const SizedBox(width: 10),
            ],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(name, maxLines: 1, overflow: TextOverflow.ellipsis),
                  if (about case final about? when about.isNotEmpty)
                    Text(
                      about,
                      style: muted,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                ],
              ),
            ),
            if (beside case final beside?) ...[
              const SizedBox(width: 12),
              Expanded(child: beside),
            ],
            const SizedBox(width: 12),
            ConstrainedBox(
              constraints: const BoxConstraints(minWidth: 40),
              child: Text(count, style: muted, textAlign: TextAlign.end),
            ),
          ],
        ),
      ),
    );
  }
}

/// The words of the book, against its goal when it has one.
final class OverviewProgress extends StatelessWidget {
  /// The progress of [overview].
  const new({required this.overview, super.key});

  /// What was read.
  final ProjectOverview overview;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final words = overview.words;
    final goal = overview.goal;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                goal == null
                    ? AppStrings.wordCount(words)
                    : AppStrings.projectWordsOf(words, goal),
                key: const Key('overview-words'),
                style: theme.textTheme.titleMedium,
              ),
            ),
            if (goal != null) Text('${words * 100 ~/ goal}%'),
          ],
        ),
        if (goal != null) ...[
          const SizedBox(height: 8),
          LinearProgressIndicator(
            value: (words / goal).clamp(0, 1),
            minHeight: 8,
            borderRadius: BorderRadius.circular(4),
          ),
        ],
      ],
    );
  }
}

/// The scene edited last: a press opens it.
final class OverviewLast extends StatelessWidget {
  /// The last scene of [overview], opened with [onOpen].
  const new({required this.overview, required this.onOpen, super.key});

  /// What was read.
  final ProjectOverview overview;

  /// Opens a note.
  final ValueChanged<String> onOpen;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final last = overview.last!;
    return InkWell(
      key: const Key('overview-last'),
      onTap: () => onOpen(last.note.path),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 4, 12, 4),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(last.note.name, style: theme.textTheme.titleMedium),
                  if (last.place case final place?)
                    Text(
                      '${place.chapter} · ${place.number}',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  if (last.line.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: Text(
                        last.line,
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Icon(
              Icons.arrow_forward_outlined,
              color: theme.colorScheme.primary,
            ),
          ],
        ),
      ),
    );
  }
}

/// The chapters with their words, each against the longest.
final class OverviewChapters extends StatelessWidget {
  /// The chapters of [overview]; [onOpen] opens the Manuscript.
  const new({required this.overview, required this.onOpen, super.key});

  /// What was read.
  final ProjectOverview overview;

  /// Opens the Manuscript.
  final VoidCallback? onOpen;

  @override
  Widget build(BuildContext context) {
    final longest = overview.chapters.fold(
      1,
      (most, chapter) => chapter.words > most ? chapter.words : most,
    );
    return Column(
      children: [
        for (final (at, chapter) in overview.chapters.indexed)
          _Row(
            key: Key('overview-chapter-$at'),
            name: '${at + 1}. ${chapter.name}',
            count: '${chapter.words}',
            beside: LinearProgressIndicator(
              value: chapter.words / longest,
              minHeight: 6,
              borderRadius: BorderRadius.circular(3),
            ),
            onTap: onOpen,
          ),
      ],
    );
  }
}

/// The projects that are part of it, each with its words (#1602).
final class OverviewProjects extends StatelessWidget {
  /// The parts of [overview], whose notes are opened with [onOpen].
  const new({required this.overview, required this.onOpen, super.key});

  /// What was read.
  final ProjectOverview overview;

  /// Opens a note.
  final ValueChanged<String> onOpen;

  @override
  Widget build(BuildContext context) {
    final longest = overview.parts.fold(
      1,
      (most, part) => part.words > most ? part.words : most,
    );
    return Column(
      children: [
        for (final (:project, :words, :goal) in overview.parts)
          _Row(
            key: Key('overview-part-${project.folder}'),
            leading: const Icon(Icons.account_tree_outlined, size: 20),
            name: project.name,
            about: goal == null ? null : AppStrings.projectWordsOf(words, goal),
            count: goal == null ? '$words' : '${words * 100 ~/ goal}%',
            beside: LinearProgressIndicator(
              value: goal == null
                  ? words / longest
                  : (words / goal).clamp(0, 1),
              minHeight: 6,
              borderRadius: BorderRadius.circular(3),
            ),
            onTap: () => onOpen(project.notePath),
          ),
      ],
    );
  }
}

/// How many scenes have each status.
final class OverviewStatuses extends StatelessWidget {
  /// The statuses of [overview].
  const new({required this.overview, super.key});

  /// What was read.
  final ProjectOverview overview;

  @override
  Widget build(BuildContext context) {
    final all = overview.statuses.fold(0, (sum, status) => sum + status.count);
    return Column(
      children: [
        for (final (:value, :count) in overview.statuses)
          _Row(
            key: Key('overview-status-$value'),
            name: value.isEmpty ? '—' : value,
            count: '$count',
            beside: LinearProgressIndicator(
              value: all == 0 ? 0 : count / all,
              minHeight: 6,
              borderRadius: BorderRadius.circular(3),
            ),
          ),
      ],
    );
  }
}

/// The characters with their number of scenes: the ones in most of them, and
/// a way to the rest.
final class OverviewCharacters extends StatelessWidget {
  /// The characters of [overview], opened with [onOpen].
  const new({required this.overview, required this.onOpen, super.key});

  /// What was read.
  final ProjectOverview overview;

  /// Opens a note.
  final ValueChanged<String> onOpen;

  static const int _most = 8;

  @override
  Widget build(BuildContext context) {
    final all = overview.characters;
    return Column(
      children: [
        for (final (:note, :scenes) in all.take(_most))
          _Row(
            key: Key('overview-character-${note.path}'),
            leading: const Icon(Icons.person_outline, size: 20),
            name: note.name,
            count: '$scenes',
            onTap: () => onOpen(note.path),
          ),
        if (all.length > _most)
          _Row(
            key: const Key('overview-characters-more'),
            leading: const Icon(Icons.more_horiz, size: 20),
            name: AppStrings.novelCharacters,
            count: '+${all.length - _most}',
            onTap: () => _open(context, AppStrings.novelCharacters, [
              for (final (:note, scenes: _) in all) note,
            ], onOpen),
          ),
      ],
    );
  }
}

/// What is left to sort out: each line opens what it counts.
final class OverviewChecks extends StatelessWidget {
  /// The checks of [overview], whose notes are opened with [onOpen].
  const new({required this.overview, required this.onOpen, super.key});

  /// What was read.
  final ProjectOverview overview;

  /// Opens a note.
  final ValueChanged<String> onOpen;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Column(
      children: [
        for (final (:name, :says, :notes) in overview.checks)
          _Row(
            key: Key('overview-check-$name'),
            leading: Icon(
              projectNoteIcon(notes.first.type, notes.first.path),
              size: 20,
              color: scheme.tertiary,
            ),
            name: says,
            about: notes.take(3).map((note) => note.name).join(', '),
            count: '${notes.length}',
            onTap: () => _open(context, says, notes, onOpen),
          ),
      ],
    );
  }
}

/// Opens the one note of [notes], or asks which.
void _open(
  BuildContext context,
  String title,
  List<TypedNote> notes,
  ValueChanged<String> onOpen,
) {
  if (notes.length == 1) return onOpen(notes.single.path);
  unawaited(
    showProjectNotePicker(context, title: title, notes: notes).then((pick) {
      if (pick?.note case final note?) onOpen(note.path);
    }),
  );
}
