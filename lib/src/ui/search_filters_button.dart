import 'dart:async';

import 'package:flutter/material.dart';
import 'package:niman/src/frontmatter/parser.dart' show normalizeTag;
import 'package:niman/src/library/session.dart';
import 'package:niman/src/search/query/search_query.dart';
import 'package:niman/src/ui/folder_picker.dart';
import 'package:niman/src/ui/name_dialog.dart';
import 'package:niman/src/ui/note_picker.dart';
import 'package:niman/src/ui/pointer_menu.dart';
import 'package:niman/src/ui/search_help_dialog.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:path/path.dart' as p;

/// What the Filters menu can add to the query (#1502).
enum _Entry {
  tag,
  folder,
  modifiedSince,
  modifiedBefore,
  createdSince,
  createdBefore,
  hasLinks,
  hasTasks,
  type,
  linksTo,

  /// The grammar, where the `?` has no room of its own.
  help,
}

/// The Filters button: a menu that writes a filter into the query without the
/// syntax being typed, asking for its value the way the app asks for it
/// elsewhere (a name, a folder, a day, a note).
final class SearchFiltersButton extends StatelessWidget {
  /// Creates the menu over the library of [session]; [onAdd] is given the
  /// filter as it is typed.
  const new({
    required this.session,
    required this.onAdd,
    this.help = false,
    this.child,
    super.key,
  });

  /// The open library, for the folders and the notes to pick from.
  final LibrarySession session;

  /// Adds the text of a filter to the query.
  final ValueChanged<String> onAdd;

  /// Whether the menu ends with the help, for a bar that has no `?`.
  final bool help;

  /// What opens the menu in place of the button's icon: the phone's Filters
  /// chip.
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<_Entry>(
      key: const Key('search-filters'),
      tooltip: AppStrings.searchFiltersTooltip,
      icon: child == null ? const Icon(Icons.filter_list) : null,
      style: const ButtonStyle(visualDensity: VisualDensity.compact),
      child: child,
      onSelected: (entry) => _choose(context, entry),
      itemBuilder: (context) => [
        for (final entry in _Entry.values)
          if (entry != _Entry.help || help) ...[
            if (entry == _Entry.help) menuDivider(context),
            menuItem(
              context,
              key: Key('search-filter-${entry.name}'),
              value: entry,
              child: Text(_label(entry)),
            ),
          ],
      ],
    );
  }

  static String _label(_Entry entry) => switch (entry) {
    _Entry.tag => AppStrings.searchFilterTag,
    _Entry.folder => AppStrings.searchFilterFolder,
    _Entry.modifiedSince => AppStrings.searchFilterModifiedSince,
    _Entry.modifiedBefore => AppStrings.searchFilterModifiedBefore,
    _Entry.createdSince => AppStrings.searchFilterCreatedSince,
    _Entry.createdBefore => AppStrings.searchFilterCreatedBefore,
    _Entry.hasLinks => AppStrings.searchFilterHasLinks,
    _Entry.hasTasks => AppStrings.searchFilterHasTasks,
    _Entry.type => AppStrings.searchFilterType,
    _Entry.linksTo => AppStrings.searchFilterLinksTo,
    _Entry.help => AppStrings.searchHelpTitle,
  };

  /// Asks for the entry's value, then adds the filter. Each answer is a
  /// future begun before any wait, so the context is not read after one.
  void _choose(BuildContext context, _Entry entry) {
    final text = switch (entry) {
      _Entry.tag => _tag(context),
      _Entry.folder => _folder(context),
      _Entry.modifiedSince => _date(context, entry, 'modified:>='),
      _Entry.modifiedBefore => _date(context, entry, 'modified:<'),
      _Entry.createdSince => _date(context, entry, 'created:>='),
      _Entry.createdBefore => _date(context, entry, 'created:<'),
      _Entry.hasLinks => Future.value('has:link'),
      _Entry.hasTasks => Future.value('has:task'),
      _Entry.type => _type(context),
      _Entry.linksTo => _note(context),
      _Entry.help => showSearchHelp(context).then((_) => null),
    };
    unawaited(
      text.then((value) {
        if (value != null) onAdd(value);
      }),
    );
  }

  Future<String?> _tag(BuildContext context) async {
    final name = await showNameDialog(
      context,
      title: AppStrings.searchFilterTag,
      initial: '',
    );
    if (name == null) return null;
    final tag = normalizeTag(name.replaceAll(RegExp(r'\s+'), '-'));
    return tag.isEmpty ? null : '#$tag';
  }

  Future<String?> _type(BuildContext context) async {
    final name = await showNameDialog(
      context,
      title: AppStrings.searchFilterType,
      initial: '',
    );
    if (name == null || name.isEmpty) return null;
    return 'type:${QueryFilter.quote(name)}';
  }

  Future<String?> _folder(BuildContext context) async {
    final ops = session.ops;
    if (ops == null) return null;
    final folders = await session.tree.folders();
    if (!context.mounted) return null;
    final path = await showFolderPicker(
      context,
      title: AppStrings.searchFilterFolder,
      folders: folders,
      ops: ops,
    );
    return path == null || path.isEmpty
        ? null
        : 'in:${QueryFilter.quote(path)}';
  }

  Future<String?> _date(
    BuildContext context,
    _Entry entry,
    String prefix,
  ) async {
    final now = DateTime.now();
    final day = await showDatePicker(
      context: context,
      helpText: _label(entry),
      initialDate: now,
      firstDate: DateTime(1990),
      lastDate: DateTime(now.year + 5),
    );
    if (day == null) return null;
    String two(int n) => n.toString().padLeft(2, '0');
    return '$prefix${day.year}-${two(day.month)}-${two(day.day)}';
  }

  Future<String?> _note(BuildContext context) async {
    final path = await showNotePicker(
      context,
      controller: session,
      title: AppStrings.searchFilterLinksTo,
    );
    if (path == null) return null;
    return 'linksto:[[${p.basenameWithoutExtension(path)}]]';
  }
}
