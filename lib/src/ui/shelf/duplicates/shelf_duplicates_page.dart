import 'dart:async';

import 'package:flutter/material.dart';
import 'package:niman/src/shelf/covers/cover_request.dart';
import 'package:niman/src/shelf/duplicates/book_duplicates.dart';
import 'package:niman/src/shelf/shelf_book.dart';
import 'package:niman/src/ui/shelf/catalog_breadcrumb.dart';
import 'package:niman/src/ui/shelf/duplicates/book_duplicates_card.dart';
import 'package:niman/src/ui/shelf/duplicates/keep_book_question.dart';
import 'package:niman/src/ui/shelf/duplicates/shelf_duplicates.dart';
import 'package:niman/src/ui/shelf/grid/shelf_origin_line.dart';
import 'package:niman/src/ui/shelf/shelf_back.dart';
import 'package:niman/src/ui/strings.dart';

/// The books the library has twice: a card for each group, and under them the
/// groups the user said are none.
///
/// As a book's page it is [pushed], a route with an app bar, or it stands in
/// the grid's place beside the Shelf's column, with a breadcrumb, and takes
/// the system's Back through [back].
final class ShelfDuplicatesPage extends StatefulWidget {
  /// The page of [duplicates]; [onBook] opens a book's page and [onClose] is
  /// Back. The covers are asked of [covers], and [origin] names a catalog.
  const new({
    required this.duplicates,
    required this.onBook,
    required this.onClose,
    required this.pushed,
    this.covers,
    this.origin,
    this.back,
    super.key,
  });

  /// The groups.
  final ShelfDuplicates duplicates;

  /// Opens a book's page.
  final ValueChanged<ShelfBook> onBook;

  /// Goes back.
  final VoidCallback onClose;

  /// Whether the page is a route of its own.
  final bool pushed;

  /// Where the covers are asked for.
  final BookCoverSource? covers;

  /// What is said of a catalog.
  final ShelfOriginLabel? origin;

  /// Where the page offers to take the system's Back, when it is not pushed.
  final ShelfBack? back;

  @override
  State<ShelfDuplicatesPage> createState() => _ShelfDuplicatesPageState();
}

final class _ShelfDuplicatesPageState extends State<ShelfDuplicatesPage> {
  @override
  void initState() {
    super.initState();
    widget.back?.taker = _take;
    widget.duplicates.look();
  }

  @override
  void dispose() {
    final back = widget.back;
    if (back != null && back.taker == _take) back.taker = null;
    super.dispose();
  }

  // A tab that is not the one shown stays mounted under a disabled
  // [TickerMode]: its page must not hold the Back of the one that is.
  bool get _shown => TickerMode.valuesOf(context).enabled;

  bool _take() {
    if (widget.pushed || !_shown) return false;
    widget.onClose();
    return true;
  }

  Future<void> _keep(BookDuplicates group) async {
    final duplicates = widget.duplicates;
    final sure = await askKeepBook(context, group, duplicates.keptOf(group));
    if (sure) await duplicates.keepOne(group);
  }

  Future<void> _setAside(BookDuplicates group) async {
    final duplicates = widget.duplicates;
    final messenger = ScaffoldMessenger.maybeOf(context);
    final key = await duplicates.setAside(group);
    if (messenger == null || !messenger.mounted) return;
    messenger.showSnackBar(
      SnackBar(
        persist: false,
        content: Text(
          key == null
              ? AppStrings.shellActionFailed
              : '${AppStrings.shelfNotDuplicates}: ${group.name}',
        ),
        action: key == null
            ? null
            : SnackBarAction(
                label: AppStrings.actionUndo,
                onPressed: () => unawaited(duplicates.takeBack(key)),
              ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final body = ListenableBuilder(
      listenable: widget.duplicates,
      builder: (context, _) => _body(context),
    );
    if (widget.pushed) {
      return Scaffold(
        appBar: AppBar(title: Text(AppStrings.attachmentsDuplicates)),
        body: SafeArea(top: false, child: body),
      );
    }
    return PopScope(
      canPop: !_shown,
      onPopInvokedWithResult: (didPop, _) {
        // The shell asks through [ShelfBack] first; this is for a route with
        // nobody else to ask.
        if (!didPop && widget.back == null) widget.onClose();
      },
      child: Column(
        children: [
          CatalogBreadcrumb(
            titles: [
              AppStrings.shelfInLibrary,
              AppStrings.attachmentsDuplicates,
            ],
            onBack: widget.onClose,
            onGoTo: (_) => widget.onClose(),
          ),
          Expanded(child: body),
        ],
      ),
    );
  }

  Widget _body(BuildContext context) {
    final duplicates = widget.duplicates;
    final found = duplicates.found;
    if (found == null) {
      return Center(
        child: duplicates.hasFailed
            ? Text(AppStrings.shellActionFailed)
            : const CircularProgressIndicator(),
      );
    }
    final (:groups, :aside, :waiting) = found;
    final notes = [
      if (groups.isEmpty) (AppStrings.shelfDuplicatesNone, 'none'),
      if (waiting > 0) (AppStrings.shelfDuplicatesWaiting(waiting), 'waiting'),
      if (groups.isNotEmpty && !duplicates.isTrashOn)
        (AppStrings.shelfTrashOff, 'trash-off'),
    ];
    final theme = Theme.of(context);
    return ListView.builder(
      key: const Key('shelf-duplicates'),
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      itemCount: groups.length + 2,
      itemBuilder: (context, i) {
        if (i == 0) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final (text, name) in notes)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text(
                    text,
                    key: Key('shelf-duplicates-$name'),
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
            ],
          );
        }
        if (i == groups.length + 1) {
          return aside.isEmpty ? const SizedBox.shrink() : _aside(aside);
        }
        final group = groups[i - 1];
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: BookDuplicatesCard(
            key: ValueKey(group.books.first.path),
            group: group,
            kept: duplicates.keptOf(group),
            onPick: (path) => duplicates.pick(group, path),
            onKeep: duplicates.canKeep ? () => unawaited(_keep(group)) : null,
            onNotDuplicates: () => unawaited(_setAside(group)),
            isKeeping: duplicates.isKeeping(group),
            onBook: widget.onBook,
            covers: widget.covers,
            origin: widget.origin,
          ),
        );
      },
    );
  }

  Widget _aside(List<BooksSetAside> aside) => ExpansionTile(
    key: const Key('shelf-duplicates-aside'),
    title: Text('${AppStrings.shelfNotDuplicates} · ${aside.length}'),
    children: [
      for (final (:key, :books) in aside)
        ListTile(
          title: Text(books.first.name),
          subtitle: Text([for (final book in books) book.path].join('\n')),
          trailing: IconButton(
            key: Key('shelf-duplicates-again-${books.first.path}'),
            tooltip: AppStrings.shelfDuplicatesAgain,
            icon: const Icon(Icons.undo),
            onPressed: () => unawaited(widget.duplicates.takeBack(key)),
          ),
        ),
    ],
  );
}
