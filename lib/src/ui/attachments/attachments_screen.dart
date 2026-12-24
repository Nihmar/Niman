import 'dart:async';

import 'package:flutter/material.dart';
import 'package:niman/src/attachments/attachment_filter.dart';
import 'package:niman/src/attachments/library_attachments.dart';
import 'package:niman/src/core/settings/library_settings.dart';
import 'package:niman/src/ui/attachments/attachment_words.dart';
import 'package:niman/src/ui/attachments/attachments_actions.dart';
import 'package:niman/src/ui/attachments/attachments_bar.dart';
import 'package:niman/src/ui/attachments/attachments_body.dart';
import 'package:niman/src/ui/attachments/attachments_chips.dart';
import 'package:niman/src/ui/attachments/attachments_controller.dart';
import 'package:niman/src/ui/attachments/attachments_duplicates_body.dart';
import 'package:niman/src/ui/attachments/attachments_host.dart';
import 'package:niman/src/ui/attachments/attachments_selection.dart';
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
    final files = _files = AttachmentsController(library, widget.host.session)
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
        onOrder: _arranged(files) ? (order) => files.order = order : null,
        view: _view,
        onView: _arranged(files) ? _setView : null,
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
          onOrder: _arranged(files) ? (order) => files.order = order : null,
        ),
        AttachmentsViewButton(
          view: _view,
          onView: _arranged(files) ? _setView : null,
        ),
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
    unused: files.unused,
    duplicates: files.duplicates,
    inWindow: widget.embedded,
  );

  /// How many files are listed and what they take; its line is there before
  /// they are counted.
  Widget _summary(AttachmentsController files) {
    final theme = Theme.of(context);
    final total = files.total;
    final found = files.duplicates.report;
    return Text(
      switch (files.filter) {
        AttachmentFilter.duplicates =>
          found == null || found.groups.isEmpty
              ? ''
              : AppStrings.attachmentsDuplicatesSummary(
                  found.groups.length,
                  attachmentSize(found.gain),
                ),
        _ when total == null => '',
        AttachmentFilter.unused => AppStrings.attachmentsUnusedSummary(
          total.files,
          attachmentSize(total.bytes),
        ),
        _ => AppStrings.attachmentsSummary(
          total.files,
          attachmentSize(total.bytes),
        ),
      },
      key: const Key('attachments-summary'),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: theme.textTheme.bodySmall?.copyWith(
        color: theme.colorScheme.onSurfaceVariant,
      ),
    );
  }

  Widget _body(AttachmentsController files) =>
      files.filter == AttachmentFilter.duplicates
      ? AttachmentsDuplicatesBody(
          duplicates: files.duplicates,
          actions: _actions,
          scroll: _scroll,
        )
      : AttachmentsBody(
          list: files,
          view: _view,
          actions: _actions,
          scroll: _scroll,
        );

  /// Whether the files are in an order and a view of the user's: the groups of
  /// duplicates have their own.
  static bool _arranged(AttachmentsController files) =>
      files.filter != AttachmentFilter.duplicates;
}
