import 'package:flutter/foundation.dart';
import 'package:niman/src/epub/contents/contents_chapter.dart';
import 'package:niman/src/epub/contents/contents_entry.dart';
import 'package:niman/src/epub/contents/contents_lists.dart';
import 'package:niman/src/epub/contents/contents_order.dart';
import 'package:niman/src/epub/contents/contents_rebase.dart';
import 'package:niman/src/epub/contents/contents_tree.dart';
import 'package:niman/src/epub/contents/epub_contents_list.dart';
import 'package:niman/src/ui/epub_edit/contents/contents_command.dart';

/// A contents list being edited: its entries as they are now, the one the
/// keys are on, the title being typed, and what can be taken back.
final class ContentsDraft extends ChangeNotifier {
  /// Edits the list of [_book].
  new(this._book)
    : _entries = _book.entries,
      _next = _book.entries.length,
      _selected = _book.entries.firstOrNull?.id;

  EpubContentsList _book;
  List<ContentsEntry> _entries;
  int _next;
  int? _selected;
  int? _renaming;
  String? _typed;
  final List<List<ContentsEntry>> _undo = [];

  /// The list as the book has it.
  EpubContentsList get book => _book;

  /// The entries, as they are now.
  List<ContentsEntry> get entries => _entries;

  /// The place of the entry the keys are on; -1 for none.
  int get selected => _entries.indexWhere((entry) => entry.id == _selected);

  /// The number of the entry whose title is being typed; null for none.
  int? get renaming => _renaming;

  /// Whether something can be taken back.
  bool get canUndo => _undo.isNotEmpty;

  /// Whether the list is not the book's any more, a title being typed too.
  bool get isChanged =>
      _pendingTitle != null || !listEquals(_entries, _book.entries);

  /// The title typed, where it is another one; null when there is none to
  /// keep.
  String? get _pendingTitle {
    final typed = _typed;
    if (_renaming == null || typed == null) return null;
    final title = contentsTitle(typed.replaceAll(_notText, ''));
    final entry = _entries.firstWhere((entry) => entry.id == _renaming);
    return title.isEmpty || title == entry.title ? null : title;
  }

  /// Puts the keys on the entry at [index].
  void select(int index) {
    if (_entries.isEmpty) return;
    final id = _entries[index.clamp(0, _entries.length - 1)].id;
    if (id == _selected && _renaming == null) return;
    endRename();
    _selected = id;
    notifyListeners();
  }

  /// Whether [command] can be done to the entry at [index].
  bool can(ContentsCommand command, int index) => switch (command) {
    ContentsCommand.rename || ContentsCommand.remove => true,
    ContentsCommand.moveUp => stepUp(_entries, index) != null,
    ContentsCommand.moveDown => stepDown(_entries, index) != null,
    ContentsCommand.outdent => canOutdent(_entries, index),
    ContentsCommand.indent => canIndent(_entries, index),
  };

  /// Does [command] to the entry at [index], when it can be done.
  void run(ContentsCommand command, int index) {
    endRename();
    if (!can(command, index)) return;
    final id = _entries[index].id;
    switch (command) {
      case ContentsCommand.rename:
        _selected = _renaming = id;
        _typed = null;
        notifyListeners();
      case ContentsCommand.moveUp:
        _set(moved(_entries, index, stepUp(_entries, index)!), select: id);
      case ContentsCommand.moveDown:
        _set(moved(_entries, index, stepDown(_entries, index)!), select: id);
      case ContentsCommand.outdent:
        _set(outdented(_entries, index), select: id);
      case ContentsCommand.indent:
        _set(indented(_entries, index), select: id);
      case ContentsCommand.remove:
        final rest = removed(_entries, index);
        final next = rest.isEmpty
            ? null
            : rest[index.clamp(0, rest.length - 1)].id;
        _set(rest, select: next);
    }
  }

  /// Puts the entry at [from], with what is nested in it, before the one now
  /// at [to].
  void move(int from, int to) {
    endRename();
    _set(moved(_entries, from, to), select: _entries[from].id);
  }

  /// What is typed for the title being changed.
  void typed(String text) {
    final was = isChanged;
    _typed = text;
    if (isChanged != was) notifyListeners();
  }

  /// Keeps the title typed: an empty one is as none.
  void endRename() {
    final id = _renaming;
    if (id == null) return;
    final title = _pendingTitle;
    _renaming = _typed = null;
    if (title == null) return notifyListeners();
    final index = _entries.indexWhere((entry) => entry.id == id);
    _set(renamed(_entries, index, title), select: _selected);
  }

  /// Leaves the title as it was.
  void cancelRename() {
    if (_renaming == null) return;
    _renaming = _typed = null;
    notifyListeners();
  }

  /// Puts an entry at each of [spots], where they are read; [chapters] is
  /// what is known of the book's. The first is then the one the keys are on,
  /// and its title to be typed when [rename].
  void add(
    List<ContentsSpot> spots,
    Map<String, ContentsChapter> chapters, {
    bool rename = false,
  }) {
    if (spots.isEmpty) return;
    endRename();
    final id = _next;
    _next += spots.length;
    _set(
      ContentsOrder(_book.spine, chapters).withSpots(_entries, spots, id: id),
      select: id,
    );
    if (rename) run(ContentsCommand.rename, selected);
  }

  /// Takes the last change back.
  void undo() {
    if (_renaming != null) return cancelRename();
    if (_undo.isEmpty) return;
    final at = selected;
    _entries = _undo.removeLast();
    if (_entries.isNotEmpty && selected < 0) {
      _selected = _entries[at.clamp(0, _entries.length - 1)].id;
    }
    notifyListeners();
  }

  /// Goes on from [fresh], what the book says now, with what was done here;
  /// [now] is the list as it is here.
  void rebase(EpubContentsList fresh, List<ContentsEntry> now) {
    final (:entries, :book, :next) = rebasedContents(
      was: _book,
      now: now,
      fresh: fresh,
      id: _next,
    );
    _book = book;
    _entries = entries;
    _next = next;
    _undo.clear();
    if (selected < 0) _selected = entries.firstOrNull?.id;
    notifyListeners();
  }

  void _set(List<ContentsEntry> entries, {required int? select}) {
    if (!listEquals(entries, _entries)) {
      _undo.add(_entries);
      _entries = entries;
    }
    _selected = select;
    notifyListeners();
  }
}

/// The characters no XML file can have.
final RegExp _notText = RegExp(
  '[\u0000-\u0008\u000B\u000C\u000E-\u001F\uFFFE\uFFFF]',
);
