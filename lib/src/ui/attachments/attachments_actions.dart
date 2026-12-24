import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:niman/src/attachments/attachment.dart';
import 'package:niman/src/attachments/attachment_filter.dart';
import 'package:niman/src/attachments/duplicates/duplicate_group.dart';
import 'package:niman/src/ui/attachments/attachment_menu.dart';
import 'package:niman/src/ui/attachments/attachment_uses.dart';
import 'package:niman/src/ui/attachments/attachments_duplicates.dart';
import 'package:niman/src/ui/attachments/attachments_host.dart';
import 'package:niman/src/ui/attachments/attachments_merge.dart';
import 'package:niman/src/ui/attachments/attachments_selection.dart';
import 'package:niman/src/ui/attachments/attachments_unused_removal.dart';
import 'package:niman/src/ui/file_tree_context.dart';
import 'package:niman/src/ui/name_dialog.dart';
import 'package:niman/src/ui/note_reference_copy.dart';
import 'package:niman/src/ui/strings.dart';

/// A group being made one file, and how many of the notes were gone through.
typedef Merging = ({DuplicateGroup group, int done, int of});

/// What the attachment manager does to its files (#1580), one or those
/// selected: the tree's own actions, asked for and told of in the manager.
final class AttachmentsActions {
  /// The actions on the files of [selection]'s list, in the manager at
  /// [context] while it is [mounted].
  new({
    required this.host,
    required this.selection,
    required this.context,
    required this.mounted,
  });

  /// The shell.
  final AttachmentsHost host;

  /// The files selected.
  final AttachmentsSelection selection;

  /// Where the questions and the notices show.
  final BuildContext Function() context;

  /// Whether the manager is still up.
  final bool Function() mounted;

  final ValueNotifier<bool> _busy = ValueNotifier<bool>(false);
  final ValueNotifier<Merging?> _merging = ValueNotifier<Merging?>(null);
  final ValueNotifier<bool> _checking = ValueNotifier<bool>(false);
  bool _disposed = false;

  /// Whether an action is running: another one waits for it to end.
  ValueListenable<bool> get busy => _busy;

  /// Whether the unused files are being looked at again before they go.
  ValueListenable<bool> get checking => _checking;

  /// The group being made one file, and how many notes were gone through;
  /// null when none is.
  ValueListenable<Merging?> get merging => _merging;

  bool get _there => !_disposed && mounted();

  /// A press on [file]: opens it, or, in a selection or with a modifier held,
  /// selects it.
  void pressed(Attachment file) {
    final keys = HardwareKeyboard.instance;
    if (keys.isShiftPressed) {
      selection.extendTo(file.path);
    } else if (keys.isControlPressed ||
        keys.isMetaPressed ||
        selection.selecting) {
      selection.toggle(file.path);
    } else {
      host.open(file.path);
    }
  }

  /// A long press on [file]: its menu, or one more file in a selection.
  void held(Attachment file, {required Rect? anchor}) {
    if (selection.selecting) return selection.start(file.path);
    openMenu(file, anchor: anchor);
  }

  /// Opens the menu of [file], at [anchor]; in a selection it is of all the
  /// files selected when [file] is one.
  void openMenu(Attachment file, {required Rect? anchor}) =>
      unawaited(_openMenu(file, anchor));

  Future<void> _openMenu(Attachment file, Rect? anchor) async {
    if (_busy.value || !_there) return;
    final several = selection.contains(file.path);
    final action = await showAttachmentMenu(
      context(),
      file: file,
      selected: several ? selection.marks.length : null,
      named: selection.list.mentionOf(file.path)?.path,
      anchor: anchor,
    );
    if (action == null || !_there) return;
    if (several) return await runSelected(action);
    switch (action) {
      case AttachmentAction.open:
        host.open(file.path);
      case AttachmentAction.uses:
        if (selection.list.mentionOf(file.path)?.path case final text?) {
          openText(text);
        } else {
          showUses(file, anchor: anchor);
        }
      case AttachmentAction.copyLink:
        await copyNoteWikilink(
          file.path,
          suggester: await host.session.wikilinkSuggester,
        );
      case AttachmentAction.reveal:
        final row = await host.session.ops?.find(file.path);
        if (row == null || !_there) return;
        await host.rows.openOutside(
          context(),
          row,
          TreeContextAction.openInFileManager,
        );
      case AttachmentAction.select:
        selection.start(file.path);
      case AttachmentAction.rename:
        await _run(() => _rename(file));
      case AttachmentAction.move:
        await _run(() => host.rows.move(context(), file.path));
      case AttachmentAction.delete:
        await _run(() async {
          if (_unused case final removal?) {
            await removal.run(
              context(),
              [file.path],
              // Knowing it only if the list says it: a name found just now is
              // told of first.
              checked: {
                if (selection.list.mentionOf(file.path) != null) file.path,
              },
            );
            selection.list.readAgain();
          } else {
            await host.rows.delete(context(), file.path);
          }
        });
    }
  }

  /// How a file of the *Unused* list goes; null in the others.
  AttachmentsUnusedRemoval? get _unused {
    final files = selection.list.unused.files;
    return files == null || selection.list.filter != AttachmentFilter.unused
        ? null
        : AttachmentsUnusedRemoval(
            library: selection.list.library,
            files: files,
            marked: host.marked,
            refuse: say,
            onChecking: (on) {
              if (!_disposed) _checking.value = on;
            },
          );
  }

  /// Moves or deletes the files selected; the selection ends once they went.
  Future<void> runSelected(AttachmentAction action) => _run(() async {
    final paths = selection.marks.toList();
    if (paths.isEmpty) return;
    final done = switch (action) {
      AttachmentAction.move => await host.marked.move(context(), paths),
      AttachmentAction.delete => switch (_unused) {
        final removal? => await removal.run(
          context(),
          paths,
          checked: paths.where(selection.wasChecked).toSet(),
        ),
        null => await host.marked.delete(context(), paths),
      },
      _ => false,
    };
    if (_disposed) return;
    if (done) selection.end();
    // What was kept may be one to check first now.
    if (selection.list.filter == AttachmentFilter.unused) {
      selection.list.readAgain();
    }
  });

  /// Keeps one of [group], the one picked in [duplicates], in the place of the
  /// others (#1582).
  Future<void> keepOne(
    DuplicateGroup group,
    AttachmentsDuplicates duplicates,
  ) => _run(() async {
    _merging.value = (group: group, done: 0, of: 0);
    try {
      await AttachmentsMerge(
        rows: host.rows,
        unused: selection.list.unused.files,
      ).run(
        context(),
        group,
        duplicates.keptOf(group),
        onProgress: (done, of) {
          if (!_disposed) _merging.value = (group: group, done: done, of: of);
        },
      );
    } finally {
      if (!_disposed) _merging.value = null;
    }
  });

  /// Lists the notes that use [file], each to be opened.
  void showUses(Attachment file, {required Rect? anchor}) => unawaited(
    showAttachmentUses(
      context(),
      file: file,
      attachments: selection.list.library,
      anchor: anchor,
    ).then((note) {
      if (note != null && _there) host.open(note);
    }),
  );

  Future<void> _rename(Attachment file) async {
    final name = await showNameDialog(
      context(),
      title: AppStrings.actionRename,
      initial: file.name,
    );
    if (name == null || name == file.name || !_there) return;
    final problem = await host.rows.renameTo(file.path, name);
    if (problem != null) say(problem);
  }

  Future<void> _run(Future<void> Function() action) async {
    if (_busy.value || !_there) return;
    _busy.value = true;
    try {
      await action();
    } finally {
      if (!_disposed) _busy.value = false;
    }
  }

  /// Opens the note, or the other text, at [path].
  void openText(String path) => host.open(path);

  /// Says [text] in the manager.
  void say(String text, {SnackBarAction? action}) {
    if (!_there) return;
    ScaffoldMessenger.maybeOf(context())?.showSnackBar(
      SnackBar(
        // An action would keep it up until it is dismissed by hand.
        persist: false,
        content: Text(text),
        action: action,
      ),
    );
  }

  /// Ends the actions.
  void dispose() {
    _disposed = true;
    _busy.dispose();
    _merging.dispose();
    _checking.dispose();
  }
}
