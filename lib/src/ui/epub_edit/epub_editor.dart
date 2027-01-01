/// The editor of one chapter of a book (#1535): the live editor, dressed in
/// the books' look, over the chapter's Markdown. The chapter's locked blocks
/// show and cannot be changed; the words changed are marked; the contents,
/// the previous and the next chapter move to another chapter.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:niman/src/editor/editor_shortcuts.dart';
import 'package:niman/src/editor/find_bar.dart';
import 'package:niman/src/editor/note_column.dart';
import 'package:niman/src/editor/toolbar.dart';
import 'package:niman/src/editor/toolbar_item.dart';
import 'package:niman/src/epub/edit/chapter_lock.dart';
import 'package:niman/src/epub/editing/chapter_editing.dart';
import 'package:niman/src/epub/editing/epub_edit_session.dart';
import 'package:niman/src/epub/epub_document.dart';
import 'package:niman/src/epub/epub_look.dart';
import 'package:niman/src/markdown/edit/source_find.dart';
import 'package:niman/src/markdown/render/markdown_theme.dart';
import 'package:niman/src/markdown/surface.dart';
import 'package:niman/src/spellcheck/editor_spell_check.dart';
import 'package:niman/src/ui/action_sheet.dart';
import 'package:niman/src/ui/epub_edit/epub_edit_actions.dart';
import 'package:niman/src/ui/epub_edit/epub_edit_bar.dart';
import 'package:niman/src/ui/epub_edit/epub_edit_decorations.dart';
import 'package:niman/src/ui/epub_edit/epub_edit_leave.dart';
import 'package:niman/src/ui/epub_edit/epub_edit_notice.dart';
import 'package:niman/src/ui/epub_edit/epub_edit_words.dart';
import 'package:niman/src/ui/epub_edit/epub_unplaced_sheet.dart';
import 'package:niman/src/ui/epub_theme.dart';
import 'package:niman/src/ui/note_find_keys.dart';
import 'package:niman/src/ui/reader_contents/reader_contents.dart';
import 'package:niman/src/ui/reader_contents/reader_contents_pane.dart';
import 'package:niman/src/ui/strings.dart';

/// Where the editor opens: a chapter, and a place in it — of its text as it
/// is `edited`, or as the book has it.
typedef EpubEditStart = ({
  String file,
  int line,
  int column,
  String? notice,
  bool edited,
});

/// Opens the replace in the whole book on `query`; `onClosed` takes the
/// keyboard back.
typedef EpubReplaceOpener = void Function(
  BuildContext context, {
  String query,
  VoidCallback? onClosed,
});

/// The editor of the chapters of [session].
final class EpubEditor extends StatefulWidget {
  /// Edits the book [document], opening on [start]; [onLeave] is told where
  /// the reader goes back to: a chapter and its line as the book has it.
  const new({
    required this.session,
    required this.document,
    required this.contents,
    required this.start,
    required this.onLeave,
    required this.onSave,
    required this.onDiscard,
    required this.onReplace,
    this.column = NoteColumn.off,
    this.look = const EpubLook(),
    this.spellCheck,
    super.key,
  });

  /// The edits of the book.
  final EpubEditSession session;

  /// The book as the reader has it: its contents and its language.
  final EpubDocument document;

  /// The book's contents, as the reader lists them.
  final List<ReaderContentsEntry> contents;

  /// Where to open: a line of the chapter as the book has it.
  final EpubEditStart start;

  /// Leaves the editor for the reader.
  final void Function(String file, int line) onLeave;

  /// Opens the review before saving, from the editor's context.
  final void Function(BuildContext context) onSave;

  /// Throws every change away, once the writer has said so; false when the
  /// draft is not this editor's to throw away.
  final Future<bool> Function() onDiscard;

  /// Opens the replace in the whole book.
  final EpubReplaceOpener onReplace;

  /// The note column the text is set in.
  final NoteColumn column;

  /// The look the book is read in.
  final EpubLook look;

  /// The app's spelling.
  final EditorSpellCheck? spellCheck;

  @override
  State<EpubEditor> createState() => EpubEditorState();
}

/// The editor's state, so a test can ask which chapter it is on.
final class EpubEditorState extends State<EpubEditor> {
  final EpubEditNotice _notice = EpubEditNotice();
  final FocusNode _focus = FocusNode(debugLabel: 'epub editor');
  final ValueNotifier<Set<ToolbarItem>> _active = ValueNotifier({});
  late final SourceFindController _find = SourceFindController(
    surface: () => _editing?.surface,
    onClose: _focus.requestFocus,
  );
  late final EpubEditActions _actions = EpubEditActions(
    surface: () => _editing?.surface,
    refocus: _focus.requestFocus,
    context: () => context,
  );
  late final EditorFormatKeys _keys = EditorFormatKeys(
    actions: () => _actions.actions,
    active: () => _focus.hasFocus,
  );

  /// The book's contents, and where they show over or beside the text.
  late final ReaderContents _contents = ReaderContents(
    onPick: _goToEntry,
    onLeave: _focus.requestFocus,
  );
  late String _file = widget.start.file;

  /// The chapter being read to be opened: until it is, and when it cannot
  /// be, the editor is on [_file].
  late String _opening = _file;
  ChapterEditing? _editing;
  bool _failed = false;

  /// The chapter being edited, once opened.
  ChapterEditing? get editing => _editing;

  /// The chapter's path in the book.
  String get file => _file;

  @override
  void initState() {
    super.initState();
    widget.session
      ..onRefused = _refused
      ..where = _where
      ..goTo = _goTo;
    if (widget.start.notice case final words?) _notice.say(words);
    widget.session.addListener(_changed);
    _keys.attach();
    _contents.load(widget.contents);
    final start = widget.start;
    unawaited(
      _open(start.file, start.line, start.column, edited: start.edited),
    );
  }

  @override
  void didUpdateWidget(EpubEditor oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.contents, widget.contents)) {
      _contents.load(widget.contents, at: _entryHere());
    }
  }

  @override
  void dispose() {
    _keys.detach();
    widget.session
      ..removeListener(_changed)
      ..onRefused = null
      ..where = null
      ..goTo = null;
    _contents.dispose();
    _find.dispose();
    _notice.dispose();
    _focus.dispose();
    _active.dispose();
    super.dispose();
  }

  void _changed() {
    if (mounted) setState(() {});
  }

  void _refused(ChapterLock lock) {
    final locked = _editing?.chapter.lock != null;
    _notice.refused(
      lock.reason.name,
      locked ? epubChapterLockWords(lock) : epubLockWords(lock),
    );
  }

  /// Opens the chapter [file] at [line] of it as the book has it, or of the
  /// text as it is [edited].
  Future<void> _open(
    String file,
    int line,
    int column, {
    bool edited = false,
  }) async {
    setState(() {
      _opening = file;
      _failed = false;
    });
    try {
      final opened = await widget.session.open(file);
      if (!mounted || _opening != file) return;
      setState(() {
        _file = file;
        _editing = opened;
      });
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted || _editing != opened) return;
        final buffer = opened.buffer;
        final at = (edited ? line : opened.lineOfReader(line)).clamp(
          0,
          buffer.lineCount - 1,
        );
        final offset = buffer.offsetAt(at, column);
        opened.surface
          ..placeCaret(offset)
          ..jumpToLine(at, offset: offset, centered: true);
        _contents.current.value = _entryHere();
      });
    } on ChapterOpenException catch (error) {
      if (!mounted || _opening != file) return;
      _notice.say(
        error.failure == ChapterOpenFailure.bookChanged
            ? AppStrings.epubEditBookChanged
            : AppStrings.epubEditLoadFailed,
      );
      if (_editing == null) setState(() => _failed = true);
    }
  }

  /// The chapter being edited and the line the caret is on, as the reader
  /// has them.
  ({String file, int line}) _where() {
    final editing = _editing;
    final line = editing == null
        ? 0
        : editing.readerLine(
            editing.buffer.lineOf(editing.surface.selection.extent),
          );
    return (file: _file, line: line);
  }

  /// Brings the caret to [line] of the chapter [file], as the edited text has
  /// it: the paragraph the review said cannot be written, or the first words
  /// replaced, of which [notice] tells.
  void _goTo(String file, int line, {String? notice}) {
    if (notice != null) _notice.say(notice);
    if (file != _file) {
      unawaited(_open(file, line, 0, edited: true));
      return;
    }
    final editing = _editing;
    if (editing == null) return;
    final at = line.clamp(0, editing.buffer.lineCount - 1);
    editing.surface.jumpToLine(at, centered: true);
  }

  void _leave() {
    final at = _where();
    widget.onLeave(at.file, at.line);
  }

  bool _moving = false;

  /// Goes to the previous or the next changed paragraph, in this chapter or
  /// the nearest chapter that has one.
  Future<void> _change({required bool forward}) async {
    if (_moving) return;
    _moving = true;
    try {
      final editing = _editing;
      final line = editing == null
          ? 0
          : editing.buffer.lineOf(editing.surface.selection.extent);
      final target = await widget.session.changeFrom(
        _file,
        line,
        forward: forward,
      );
      if (!mounted) return;
      if (target == null) {
        _notice.say(AppStrings.epubEditNoChangeToShow);
      } else {
        _goTo(target.file, target.line);
      }
    } finally {
      _moving = false;
    }
  }

  EpubChangeButtons get _changes => (
    onPrevious: () => unawaited(_change(forward: false)),
    onNext: () => unawaited(_change(forward: true)),
    enabled: widget.session.changedParagraphs > 0,
  );

  /// Leaves the editor: at once when nothing is changed, else after asking
  /// what becomes of the changes. Esc and the way back keep the draft and
  /// never ask.
  Future<void> _cancel() async {
    if (!widget.session.hasUnsavedChanges) {
      _leave();
      return;
    }
    final choice = await askEpubEditLeave(context);
    if (!mounted) return;
    switch (choice) {
      case EpubEditLeave.stay:
        _focus.requestFocus();
      case EpubEditLeave.keep:
        _leave();
      case EpubEditLeave.discard:
        final at = _where();
        final discarded = await widget.onDiscard();
        if (!mounted) return;
        if (discarded) {
          widget.onLeave(at.file, at.line);
        } else {
          _notice.say(AppStrings.epubEditElsewhere);
        }
    }
  }

  int get _index => widget.session.chapters.indexOf(_file);

  void _step(int by) {
    final at = _index + by;
    final chapters = widget.session.chapters;
    if (at < 0 || at >= chapters.length) return;
    unawaited(_open(chapters[at], 0, 0));
  }

  /// Goes to the entry [index] of the contents, in whatever chapter it is.
  void _goToEntry(int index) {
    final place = widget.document.locationAt(
      widget.document.contents[index].line,
      0,
    );
    if (place != null) unawaited(_open(place.chapter, place.line, 0));
  }

  /// The entry of the contents the caret is under; -1 before the first.
  int _entryHere() {
    final line = _chapterStart + _where().line;
    return widget.document.contents.lastIndexWhere(
      (entry) => entry.line <= line,
    );
  }

  int get _chapterStart =>
      widget.document.chapters
          .where((chapter) => chapter.file == _file)
          .map((chapter) => chapter.line)
          .firstOrNull ??
      0;

  Future<void> _more(Rect? anchor) async {
    final chapters = widget.session.chapters;
    final choice = await showActionSheet<String>(
      context,
      sheetKey: const Key('epub-edit-more-sheet'),
      anchor: anchor,
      items: (context) => [
        _entry(
          context,
          'contents',
          Icons.toc,
          AppStrings.outlineTooltip,
          enabled: widget.contents.isNotEmpty,
        ),
        _entry(
          context,
          'previous',
          Icons.chevron_left,
          AppStrings.epubEditPreviousChapter,
          enabled: _index > 0,
        ),
        _entry(
          context,
          'next',
          Icons.chevron_right,
          AppStrings.epubEditNextChapter,
          enabled: _index >= 0 && _index < chapters.length - 1,
        ),
        const Divider(height: 1, indent: 16, endIndent: 16),
        _entry(
          context,
          'break',
          Icons.keyboard_return,
          AppStrings.epubEditLineBreak,
        ),
        _entry(
          context,
          'paragraph',
          Icons.subdirectory_arrow_left,
          AppStrings.epubEditNewParagraph,
        ),
        const Divider(height: 1, indent: 16, endIndent: 16),
        _entry(
          context,
          'replace-book',
          Icons.find_replace,
          AppStrings.epubReplaceTitle,
        ),
      ],
    );
    if (!mounted) return;
    switch (choice) {
      case 'contents':
        unawaited(_contents.press(context));
      case 'previous':
        _step(-1);
      case 'next':
        _step(1);
      case 'break':
        _actions.lineBreak();
      case 'paragraph':
        _actions.newParagraph();
      case 'replace-book':
        widget.onReplace(
          context,
          query: _find.visible && !_find.regex ? _find.findInput.text : '',
          onClosed: _focus.requestFocus,
        );
    }
  }

  Widget _entry(
    BuildContext context,
    String id,
    IconData icon,
    String label, {
    bool enabled = true,
  }) => ListTile(
    key: Key('epub-edit-$id'),
    enabled: enabled,
    leading: Icon(icon),
    title: Text(label),
    onTap: enabled ? () => Navigator.of(context).pop(id) : null,
  );

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    final handled = NoteFindKeys(
      find: _find,
      openFind: ({replace = false}) => _find.open(replace: replace),
    ).onKey(node, event);
    if (handled == KeyEventResult.handled) return handled;
    if (event is KeyDownEvent &&
        event.logicalKey == LogicalKeyboardKey.escape &&
        !_find.visible) {
      _leave();
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  Widget _toolbar(bool compact, {required bool roomy}) {
    final editing = _editing;
    return ListenableBuilder(
      listenable: Listenable.merge([_active, ?editing?.history.availability]),
      builder: (context, _) => EditorToolbar(
        dense: !compact,
        buttons: epubEditButtons(
          actions: _actions,
          history: editing?.history,
          active: _active.value,
          onFind: () => _find.open(),
          onMore: (anchor) => unawaited(_more(anchor)),
          changes: roomy ? null : _changes,
        ),
      ),
    );
  }

  Widget _banner(String text, {Widget? action}) {
    final scheme = Theme.of(context).colorScheme;
    return Material(
      color: scheme.surfaceContainerHigh,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        child: Row(
          children: [
            Expanded(
              child: Text(text, style: Theme.of(context).textTheme.bodySmall),
            ),
            ?action,
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final editing = _editing;
    final session = widget.session;
    return ReaderContentsScope(
      contents: _contents,
      theme: ReaderContentsScope.themeOf(context),
      child: LayoutBuilder(
        builder: (context, box) {
          final compact = box.maxWidth < 600;
          return Padding(
            padding: EdgeInsets.only(
              bottom: MediaQuery.viewInsetsOf(context).bottom,
            ),
            child: ColoredBox(
              color: Theme.of(context).colorScheme.surface,
              child: Focus(
                canRequestFocus: false,
                skipTraversal: true,
                onKeyEvent: _onKey,
                child: Column(
                  children: [
                    EpubEditBar(
                      compact: compact,
                      changed: session.changedParagraphs,
                      onRead: _leave,
                      onCancel: () => unawaited(_cancel()),
                      onSave: session.changedParagraphs > 0
                          ? () => widget.onSave(context)
                          : null,
                      changes: _changes,
                      toolbar: compact
                          ? null
                          : ({required roomy}) => _toolbar(false, roomy: roomy),
                    ),
                    EpubEditNoticeLine(notice: _notice),
                    if (editing?.chapter.lock case final lock?)
                      _banner(epubChapterLockWords(lock)),
                    if (editing != null && editing.unplaced.isNotEmpty)
                      _banner(
                        AppStrings.epubEditUnplacedBanner(
                          editing.unplaced.length,
                        ),
                        action: TextButton(
                          key: const Key('epub-edit-unplaced-show'),
                          onPressed: () => unawaited(
                            showEpubUnplaced(context, session, _file),
                          ),
                          child: Text(AppStrings.epubEditShow),
                        ),
                      ),
                    ListenableBuilder(
                      listenable: _find,
                      builder: (context, _) => FindBar(
                        controller: _find,
                        column: widget.column,
                        keyPrefix: 'epub-edit',
                      ),
                    ),
                    Expanded(child: ReaderContentsHost(child: _text(editing))),
                    if (compact) _toolbar(true, roomy: false),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _text(ChapterEditing? editing) {
    if (editing == null) {
      return Center(
        child: _failed
            ? Text(AppStrings.epubEditLoadFailed)
            : const CircularProgressIndicator(),
      );
    }
    final scaler = epubTextScalerOf(context, widget.look);
    final spell = widget.spellCheck?.forLanguage(widget.document.language);
    return Semantics(
      label: AppStrings.epubEditEditorLabel(_file.split('/').last),
      child: MediaQuery(
        data: MediaQuery.of(context).copyWith(textScaler: scaler),
        child: MarkdownSurface(
          key: ValueKey<String>(_file),
          buffer: editing.buffer,
          surface: editing.surface,
          mode: MarkdownSurfaceMode.live,
          theme: markdownThemeOf(context, scaler: scaler),
          column: widget.column,
          showLineNumbers: false,
          focusNode: _focus,
          autofocus: true,
          paragraphKeys: true,
          folding: false,
          spellCheck: spell,
          findMatches: _find,
          decorations: EpubEditDecorations(editing),
          activeItems: _active,
          embedResolver: (target) async => editing.chapter.pictures[target],
          onSelection: (_) => _contents.current.value = _entryHere(),
          onChanged: (edit) {
            _notice.wrote();
            _find.noteEdited(edit);
          },
        ),
      ),
    );
  }
}
