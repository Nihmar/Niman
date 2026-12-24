import 'dart:async';

import 'package:flutter/material.dart';
import 'package:niman/src/attachments/library_attachments.dart';
import 'package:niman/src/core/settings/library_settings.dart';
import 'package:niman/src/ui/attachments/attachment_words.dart';
import 'package:niman/src/ui/attachments/attachments_actions.dart';
import 'package:niman/src/ui/attachments/attachments_bar.dart';
import 'package:niman/src/ui/attachments/attachments_chips.dart';
import 'package:niman/src/ui/attachments/attachments_controller.dart';
import 'package:niman/src/ui/attachments/attachments_host.dart';
import 'package:niman/src/ui/attachments/attachments_selection.dart';
import 'package:niman/src/ui/attachments/attachments_selection_area.dart';
import 'package:niman/src/ui/attachments/attachments_selection_bar.dart';
import 'package:niman/src/ui/attachments/attachments_sliver.dart';
import 'package:niman/src/ui/strings.dart';

/// The attachment manager (#1580): every file of the library that is not a
/// note, as a list or a grid, with what it takes and the notes that use it.
///
/// The files come from the index a page at a time; nothing walks the disk.
final class AttachmentsScreen extends StatefulWidget {
  /// The manager over [host]'s library.
  const new({required this.host, this.embedded = false, super.key});

  /// The shell.
  final AttachmentsHost host;

  /// Whether it is in a floating window, whose header has the title.
  final bool embedded;

  @override
  State<AttachmentsScreen> createState() => _AttachmentsScreenState();
}

final class _AttachmentsScreenState extends State<AttachmentsScreen> {
  static const Duration _typing = Duration(milliseconds: 200);

  final TextEditingController _name = TextEditingController();
  final ScrollController _scroll = ScrollController();
  Timer? _typed;
  bool _naming = false;
  TreeView _view = TreeView.list;
  int _tops = 0;

  AttachmentsController? _files;
  late AttachmentsSelection _selection;
  late AttachmentsActions _actions;

  @override
  void initState() {
    super.initState();
    unawaited(_readView());
    final library = widget.host.session.librarySettings.attachments;
    if (library != null) _open(library);
  }

  void _open(LibraryAttachments library) {
    final files = _files = AttachmentsController(library)
      ..addListener(_changed);
    _selection = AttachmentsSelection(files);
    _actions = AttachmentsActions(
      host: widget.host,
      selection: _selection,
      context: () => context,
      mounted: () => mounted,
    );
  }

  Future<void> _readView() async {
    final view = await widget.host.session.librarySettings.attachmentsView;
    if (mounted) setState(() => _view = view);
  }

  @override
  void dispose() {
    _typed?.cancel();
    _name.dispose();
    _scroll.dispose();
    if (_files case final files?) {
      _actions.dispose();
      _selection.dispose();
      files
        ..removeListener(_changed)
        ..dispose();
    }
    super.dispose();
  }

  // Another filter, name or order: its files are read from the first.
  void _changed() {
    final files = _files;
    if (files == null || files.firstPages == _tops) return;
    _tops = files.firstPages;
    if (_scroll.hasClients) _scroll.jumpTo(0);
  }

  void _setView(TreeView view) {
    if (view == _view) return;
    setState(() => _view = view);
    unawaited(widget.host.session.librarySettings.setAttachmentsView(view));
  }

  void _setName(String text) {
    _typed?.cancel();
    if (text.isEmpty) {
      _files?.text = '';
      return;
    }
    _typed = Timer(_typing, () => _files?.text = text);
  }

  @override
  Widget build(BuildContext context) {
    final files = _files;
    // The library went while the manager was coming up.
    if (files == null) return const SizedBox.shrink();
    return ListenableBuilder(
      listenable: files,
      builder: (context, _) =>
          widget.embedded ? _window(files) : _page(context, files),
    );
  }

  Widget _window(AttachmentsController files) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      AttachmentsBar(
        name: AttachmentsNameField(text: _name, onChanged: _setName),
        order: files.order,
        onOrder: (order) => files.order = order,
        view: _view,
        onView: _setView,
      ),
      Row(
        children: [
          Expanded(child: _chips(files)),
          Padding(
            padding: const EdgeInsetsDirectional.only(end: 16),
            child: _summary(files),
          ),
        ],
      ),
      const Divider(height: 1),
      Expanded(child: _body(files)),
    ],
  );

  Widget _page(BuildContext context, AttachmentsController files) => Scaffold(
    appBar: AppBar(
      title: _naming
          ? AttachmentsNameField(
              text: _name,
              onChanged: _setName,
              onClose: () => setState(() => _naming = false),
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [Text(AppStrings.attachmentsTitle), _summary(files)],
            ),
      actions: [
        if (!_naming)
          IconButton(
            key: const Key('attachments-search'),
            tooltip: AppStrings.trashFilterHint,
            icon: const Icon(Icons.search),
            onPressed: () => setState(() => _naming = true),
          ),
        AttachmentsSortButton(
          order: files.order,
          onOrder: (order) => files.order = order,
        ),
        AttachmentsViewButton(view: _view, onView: _setView),
      ],
    ),
    body: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _chips(files),
        Expanded(child: _body(files)),
      ],
    ),
  );

  Widget _chips(AttachmentsController files) => AttachmentsChips(
    filter: files.filter,
    onFilter: (filter) => files.filter = filter,
  );

  /// How many files are listed and what they take; its line is there before
  /// they are counted.
  Widget _summary(AttachmentsController files) {
    final theme = Theme.of(context);
    final total = files.total;
    return Text(
      total == null
          ? ''
          : AppStrings.attachmentsSummary(
              total.files,
              attachmentSize(total.bytes),
            ),
      key: const Key('attachments-summary'),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: theme.textTheme.bodySmall?.copyWith(
        color: theme.colorScheme.onSurfaceVariant,
      ),
    );
  }

  Widget _body(AttachmentsController files) => AttachmentsSelectionArea(
    actions: _actions,
    child: files.files.isEmpty
        ? _nothing(files)
        : Scrollbar(
            controller: _scroll,
            child: CustomScrollView(
              key: const Key('attachments-list'),
              controller: _scroll,
              slivers: [
                AttachmentsSliver(
                  files: files.files,
                  view: _view,
                  actions: _actions,
                  onNearEnd: files.hasMore ? files.loadMore : null,
                ),
                if (files.hasFailed) SliverToBoxAdapter(child: _failure(files)),
                // The last file is not under the selection's bar.
                SliverToBoxAdapter(
                  child: SizedBox(
                    height: AttachmentsSelectionBar.heightFor(context) + 8,
                  ),
                ),
              ],
            ),
          ),
  );

  Widget _nothing(AttachmentsController files) {
    if (files.hasFailed) return Center(child: _failure(files));
    if (files.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    final theme = Theme.of(context);
    return Center(
      child: Text(
        files.text.trim().isEmpty
            ? AppStrings.attachmentsNone
            : AppStrings.trashNoMatches,
        key: const Key('attachments-empty'),
        style: theme.textTheme.bodyMedium?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }

  Widget _failure(AttachmentsController files) => Padding(
    padding: const EdgeInsets.all(24),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(AppStrings.shellActionFailed, textAlign: TextAlign.center),
        const SizedBox(height: 12),
        OutlinedButton(
          key: const Key('attachments-retry'),
          onPressed: files.retry,
          child: Text(AppStrings.actionRetry),
        ),
      ],
    ),
  );
}
