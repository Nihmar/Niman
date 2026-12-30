/// Source mode's colours, from the engine the read view draws with.
///
/// The source view used to colour a note with a tokenizer of its own — a
/// line-state machine inherited from the legacy editor — while the read view
/// parsed the same note with the block scanner and the Markdown package. Two
/// readings of one text can disagree, and did: an emphasis the preview drew
/// was plain in the editor, a quoted list was a quote there and a list here.
/// This is the one reading, put on the source view's lines:
///
/// * **the block** a line is in comes from the [BlockScanner] — kept current
///   by the edits, O(change) — and says what the line's structure is: a
///   fence, a heading, a quote's marks, a list item's marker;
/// * **the inline constructs** come from the read view's own reading of that
///   block ([ReadParser]: the tree, our inline parser), each node put back
///   on its line through its leaf's map to the note, its markers apart from
///   its text — what `live` mode hides ([LiveInlines]).
///
/// A parse is kept by the block's *content*, not its position: a keystroke
/// parses the block it landed in, and every other block on screen — moved
/// down a line or not — is the parse it was.
///
/// What comes out is the tokenizer's vocabulary, [Token]s of a [TokenKind],
/// disjoint and sorted, so everything that reads a line's tokens — the
/// painter, the Ctrl+click, the spelling's skip ranges, the fold arrows —
/// reads these the same way. Nesting flattens to the innermost construct.
library;

import 'dart:collection';
import 'dart:math' as math;

import 'package:meta/meta.dart';
import 'package:niman/src/core/memory_reclaim.dart';
import 'package:niman/src/core/reclaimable.dart';
import 'package:niman/src/core/run_apart.dart';
import 'package:niman/src/editor/highlighting.dart';
import 'package:niman/src/editor/outline.dart';
import 'package:niman/src/markdown/background_scan.dart';
import 'package:niman/src/markdown/block.dart';
import 'package:niman/src/markdown/block_node.dart';
import 'package:niman/src/markdown/block_parser.dart';
import 'package:niman/src/markdown/block_scanner.dart';
import 'package:niman/src/markdown/line_tokens.dart';
import 'package:niman/src/markdown/live_inlines.dart';
import 'package:niman/src/markdown/note_reference_cache.dart';
import 'package:niman/src/markdown/note_references.dart';
import 'package:niman/src/markdown/quote_marks.dart';
import 'package:niman/src/markdown/read_block.dart';
import 'package:niman/src/markdown/read_parser.dart';
import 'package:niman/src/markdown/scope_entry.dart';
import 'package:niman/src/markdown/source_buffer.dart';
import 'package:niman/src/markdown/source_edit.dart';

/// A note's lines, coloured by the engine's reading of them.
final class SourceStyler implements Reclaimable {
  /// Reads [buffer] here, now: all of its blocks, or its first [firstLines]
  /// lines' when given, the rest owed — read as far as a line asks
  /// ([blockOf]), and carried on by [advance] — as after an edit that
  /// changed the rest of the note. Its link definitions are read whole
  /// either way.
  new(this.buffer, {int? firstLines})
    : _scanner = BlockScanner(buffer, firstLines: firstLines) {
    final holdings = _holdingsOf(
      buffer,
      0,
      buffer.lineCount,
      runningBody: false,
    );
    _definers.addAll(holdings.lines);
    _opensBody.addAll(holdings.running);
    _readEntries(0, _definers);
    _definitionLinesRescanned = 0;
    _scope = DocumentScope.of(buffer, buffer.revision, _entries);
    MemoryReclaim.track(this);
  }

  new _adopt(
    this.buffer,
    this._scanner,
    this._scope,
    List<int> definers,
    List<bool> opensBody,
    List<ScopeEntry> entries,
  ) {
    _definers.addAll(definers);
    _opensBody.addAll(opensBody);
    for (final entry in entries) {
      _farthestEntry = math.max(_farthestEntry, entry.span);
    }
    _entries.addAll(entries);
    MemoryReclaim.track(this);
  }

  /// Reads [buffer] in an isolate: the scan is O(note), 2 s on a 246 MB one.
  ///
  /// The isolate reads a copy taken by the call, so the answer is of the
  /// revision [buffer] had then; a caller whose buffer moved on since drops
  /// it ([revision] says which it is).
  ///
  /// A note read this way is one long enough for its references to be kept
  /// block by block ([references]), and the isolate reads them too: the
  /// note's first save then hands the index what the edits changed rather
  /// than the whole note's worth of reading.
  static Future<SourceStyler> inBackground(SourceBuffer buffer) async {
    final revision = buffer.revision;
    final (
      scanner,
      scope,
      definers,
      opensBody,
      entries,
      references,
    ) = await runApart(() {
      final holdings = _holdingsOf(
        buffer,
        0,
        buffer.lineCount,
        runningBody: false,
      );
      final scanner = BlockScanner(buffer);
      final entries = [
        for (final line in holdings.lines) DocumentScope.entryAt(buffer, line),
      ];
      final scope = DocumentScope.of(buffer, revision, entries);
      return (
        scanner,
        scope,
        holdings.lines,
        holdings.running,
        entries,
        NoteReferenceCache.readAll(scanner.index.blocks, buffer, scope),
      );
    });
    final styler = SourceStyler._adopt(
      buffer,
      BlockScanner.rebound(scanner, buffer),
      scope.on(buffer, revision),
      definers,
      opensBody,
      entries,
    ).._revision = revision;
    styler._references.adopt(references);
    // The record of what the edits do to the list starts at the list read.
    styler._scanner.takeChanges(styler);
    return styler;
  }

  /// The note's references, block by block, while they are kept: for a
  /// note read in the background ([inBackground]), the long ones whose
  /// reindex they spare.
  final NoteReferenceCache _references = NoteReferenceCache();

  /// The cache behind [references], for the tests that count its reads.
  @visibleForTesting
  NoteReferenceCache get referenceCache => _references;

  /// The parser the references read their blocks with: the colours' own
  /// keeps a count a test reads, of the blocks drawn.
  final ReadParser _referenceParser = ReadParser();

  /// The note's tags and links as of the buffer's revision, for its save
  /// to hand the index — or null when they are not kept (a short note,
  /// whose reindex reads them in no time), or the scan behind them is not
  /// current ([settled]).
  ///
  /// O(blocks) to gather, and the blocks the edits changed since the last
  /// call are read: a save of the 247 MB stress note reads the few blocks
  /// written into, where the reindex read the note (5.1 s, item 8 of
  /// `docs/records/huge-notes.md`).
  NoteReferences? references() {
    if (!_references.kept || revision != buffer.revision || !settled) {
      return null;
    }
    _references.follow(_scanner.takeChanges(this));
    return _references.references(
      _scanner.index.blocks,
      buffer,
      _referenceParser,
      () => _scope,
    );
  }

  /// The text being coloured.
  final SourceBuffer buffer;

  final BlockScanner _scanner;
  late DocumentScope _scope;
  final ReadParser _reader = ReadParser();

  /// How many blocks have been read, for the test that proves a keystroke
  /// reads the block it landed in rather than the screen.
  int get parses => _reader.parseCount;

  /// How many blocks have had their text joined to find their parse, for
  /// the test that proves a frame made after an Enter re-joins none of the
  /// blocks it read on the frame before (#362): a hit in [_byStart] is what
  /// spares the join and the hash of the whole block per line.
  int get blockTextReads => _blockTextReads;
  int _blockTextReads = 0;

  /// The buffer revision the blocks are of.
  int get revision => _revision ?? buffer.revision;
  int? _revision;

  /// Parses by block content, the least recently used dropped past
  /// [_parseCacheSize]: the parse a block has wherever it moved to.
  final LinkedHashMap<String, _Parsed> _parses =
      LinkedHashMap<String, _Parsed>();

  /// Lets go of the parses kept by content: the ones a block that moved is
  /// found by. A miss reads the block again, which is all a miss ever costs
  /// ([_parsedOf]); the parses of the lines on screen ([_byStart]) stay, so
  /// the next frame draws as the last did.
  @override
  void reclaim() => _parses.clear();

  /// Parses by block start line, for the current revision only: the lookup a
  /// frame does per line, without joining the block's text to find it.
  final Map<int, _Parsed> _byStart = <int, _Parsed>{};

  /// The lines that may hold a link or footnote definition, cite a footnote or
  /// run its body on, in order: what an edit is checked against, and all that
  /// is read again when it touches one.
  ///
  /// The citations are here as much as the definitions: their order is the
  /// footnotes' numbering and the order of the section a note ends with, and
  /// a `[^1]` typed mid-sentence left a scope that said otherwise. The
  /// continuation lines are here as much as the definition's own: a footnote
  /// is read across lines (#361). Only a line a footnote definition runs on
  /// to is one — an indented code, verse or list line continues nothing
  /// ([DocumentScope.continuesFootnote]), and holding all of them made every
  /// keystroke in an indented note rescan the note (#496).
  final List<int> _definers = <int>[];

  /// Whether each line of [_definers] leaves a footnote's body running on to
  /// the line under it: a definition that opens one, or a line it runs on
  /// to. What the next line's own membership is read from, in O(log n).
  final List<bool> _opensBody = <bool>[];

  /// What each line of [_definers] adds to the note's definitions, read once:
  /// an edit reads the lines it changed again, and the scope is combined
  /// from these, not from the lines (#1372).
  final List<ScopeEntry> _entries = <ScopeEntry>[];

  /// The most lines after its own any entry looked at: how far above an edit
  /// an entry may be that the edit changes.
  int _farthestEntry = 0;

  /// Reads the entries of [lines] and puts them at [at] of [_entries] in
  /// place of [count] of what was there. The reads are counted.
  void _readEntries(int at, List<int> lines, {int count = 0}) {
    final fresh = [
      for (final line in lines) DocumentScope.entryAt(buffer, line),
    ];
    _definitionLinesRescanned += fresh.length;
    for (final entry in fresh) {
      _farthestEntry = math.max(_farthestEntry, entry.span);
    }
    _entries.replaceRange(at, at + count, fresh);
  }

  /// How many definition lines the edits have read again here, for the test
  /// that proves a keystroke in indented code rescans none (#496).
  int get definitionLinesRescanned => _definitionLinesRescanned;
  int _definitionLinesRescanned = 0;

  static const int _parseCacheSize = 4096;

  /// A block whose lines take more than this many characters of the note
  /// is not inline-parsed: its lines get their structure and nothing more.
  /// A block is read whole whenever it changes, and a pasted table of this
  /// size is one block: a keystroke in it would read more than a frame
  /// affords.
  static const int _inlineLimit = 64 * 1024;

  /// The note's footnotes, in the order they are cited: the section the
  /// read view ends the note with, and `live` too.
  List<Footnote> get footnotes => _scope.footnotes;

  /// The note's link and footnote definitions, for what a footnote's body
  /// cites.
  DocumentScope get scope => _scope;

  /// Whether [block] is nothing but definitions — link references or
  /// footnotes — which the read view does not draw where they stand: a
  /// block of a footnote definition, whatever its kind but blank — blank
  /// lines are the note's spacing — or a paragraph whose parse gave nothing
  /// back. False for a block too long to parse, which is drawn as it is.
  bool definesOnly(Block block) {
    if (block.footnote != 0) return block.kind != BlockKind.blank;
    if (block.kind != BlockKind.paragraph) return false;
    final parsed = _parsedOf(block);
    if (parsed == null) return false;
    final read = parsed.read;
    final node = read.node;
    return node is LeafNode && (read.leaf(node).inline?.isEmpty ?? true);
  }

  /// The lines `[start, end)` of the run of definitions [block] is in, or
  /// null when it is no definition ([definesOnly]): the blocks of
  /// definitions next to it, no blank line between. A footnote definition
  /// ends where a link reference starts, as the parser reads them, and the
  /// caret in one of a run written together still shows the run.
  (int, int)? definitionRunOf(Block block) {
    if (!definesOnly(block)) return null;
    var start = block.startLine;
    var end = block.endLine;
    for (
      var before = blockOf(start - 1);
      before != null && before.endLine == start && definesOnly(before);
      before = blockOf(start - 1)
    ) {
      start = before.startLine;
    }
    for (
      var after = blockOf(end);
      after != null && after.startLine == end && definesOnly(after);
      after = blockOf(end)
    ) {
      end = after.endLine;
    }
    return (start, end);
  }

  /// The line footnote [label]'s definition is on, or null when no line
  /// defines it: where a tap on the footnote puts the caret.
  int? definitionLineOf(String label) {
    final opening = '[^$label]:';
    for (final line in _definers) {
      if (line >= buffer.lineCount) continue;
      if (buffer.lineAt(line).trimLeft().startsWith(opening)) return line;
    }
    return null;
  }

  /// Follows [edit], already made to [buffer].
  void edited(SourceEdit edit) {
    _revision = null;
    _scanner.edited(edit);
    _byStart.clear();
    if (_touchesDefinitions(edit)) {
      final scope = DocumentScope.of(buffer, buffer.revision, _entries);
      if (!_sameDefinitions(scope, _scope)) {
        _parses.clear();
        if (_references.kept) {
          // By block index, so on the list as it is now.
          _references
            ..follow(_scanner.takeChanges(this))
            ..definitionsChanged();
        }
      }
      _scope = scope;
    }
  }

  /// The note's headings, read off the scan this styler already keeps.
  ///
  /// What the note view publishes as its outline, from the blocks the
  /// colouring is drawn by rather than from a second walk of the text: see
  /// [outlineOfBlocks]. O(blocks), so it is the note's heading count and
  /// never its length.
  ///
  /// Null while the scan still owes part of the note ([settled]): the outline
  /// is the whole note's, and finishing the scan for it would put back on one
  /// frame the work an edit that changed the rest of the note was spared. The
  /// note view keeps the outline it has, and asks again.
  List<OutlineEntry>? get headings =>
      _scanner.settled ? outlineOfBlocks(_scanner.index, buffer.lineAt) : null;

  /// The first ATX heading of a level of [maxLevel] or above that starts at or
  /// after [line] — where the section of a lower heading ends — or null when
  /// there is none or the scan cannot say ([settled] is false, or the buffer
  /// moved on): the caller reads the blocks on then.
  ///
  /// Read off the chunks' kind column: the blocks between cost no object and
  /// the lines none at all (#1396).
  ({Block? block})? headingFrom(int line, int maxLevel) {
    if (revision != buffer.revision || !_scanner.settled) return null;
    return (
      block: _scanner.firstFrom(
        line,
        BlockKind.heading,
        (block) => block.isAtxHeading && block.headingLevel <= maxLevel,
      ),
    );
  }

  /// The last ATX heading that starts at or before [line] and is of a level
  /// below [belowLevel], or null: the section a line is in, and its parents
  /// (#1396). The line's own block is asked for first, so the scan is read up
  /// to it.
  Block? headingBefore(int line, int belowLevel) {
    if (line < 0) return null;
    _scanner.blockAt(line);
    return _scanner.lastUpTo(
      line,
      BlockKind.heading,
      (block) => block.isAtxHeading && block.headingLevel < belowLevel,
    );
  }

  /// The stretches of lines whose blocks the scan replaced since [reader]
  /// last asked, as `[start, end)` — or null when that is not known: the first
  /// ask, a scan still owed, or an edit all over the note (#1396).
  ///
  /// What a reader that keeps a range per block — the folds — must look at
  /// again after an edit, beyond the lines the edit wrote: a fence opened
  /// above changes every block below it.
  List<(int, int)>? changedLines(Object reader) =>
      _scanner.changedLines(reader);

  /// Whether every line's block is current. An edit that changes the rest of
  /// the note — a `$$` opened, a fence — scans a budget of lines past itself
  /// and leaves the rest to [advance] (`BlockScanner.edited`).
  bool get settled => _scanner.settled;

  /// Carries the scan on for a budget of lines; the lines drawn never wait
  /// for it, because [tokensOf] catches the scan up to the line it colours.
  void advance() => _scanner.advance();

  /// The note's blocks, as the scan behind the colours has them, or null
  /// when the scan is of a revision the buffer has moved on from, or still
  /// owes part of the note ([settled]).
  ///
  /// The same answer the colours are drawn from, for a caller that wants the
  /// blocks themselves. O(blocks): [BlockScanner.index] copies its list.
  ///
  /// Null while the scan still owes the note, the rule [headings] and
  /// [handOver] hold: the reader is a tap on a task box
  /// (`SourceTaskBoxes.toggleAt`), which asks for the blocks to
  /// decide whether ticking the box carries down its branch, and settling
  /// here would put the rest of the note — the work an edit that changed what
  /// follows was spared — on the tap's frame. The tap falls back to ticking
  /// the one box, and the cascade applies on a later tap, once the scan has
  /// caught up.
  ///
  /// A null [_revision] is the *current* one, as [revision] reads it: a
  /// styler built here has read the buffer as it is, and [edited] follows
  /// every edit into the scan. Testing `_revision` for null answered "not
  /// scanned" for exactly those, so every note small enough to be read here —
  /// and every note after its first keystroke — had no blocks to give.
  List<Block>? get blocks => revision == buffer.revision && _scanner.settled
      ? _scanner.index.blocks
      : null;

  /// The fence lines of the note's fenced divs (#729), in order, as far as
  /// the scan has read them: all of them once [settled], and while it still
  /// owes part of the note the ones that end before the first line it owes —
  /// the list past that line is hints. Null while the scan is of an earlier
  /// revision. O(chunks) for a note with none.
  ///
  /// So far, not null: a long note opens on a scan of its top (#1132), and a
  /// `columns` block there is drawn side by side in its first frame rather
  /// than stacked until the rest of the note is read.
  Iterable<Block>? get divBlocks => _readSoFar(_scanner.divBlocks);

  /// The note's quote blocks that hold a `:::` line (#729, #1048), in order,
  /// as far as [divBlocks] answers.
  Iterable<Block>? get fenceQuoteBlocks =>
      _readSoFar(_scanner.fenceQuoteBlocks);

  /// [blocks] as far as the scan has made them current, or null when it is
  /// of an earlier revision.
  Iterable<Block>? _readSoFar(Iterable<Block> blocks) {
    if (revision != buffer.revision) return null;
    final frontier = _scanner.frontier;
    if (frontier == null) return blocks;
    // A block that ends at the first owed line may be one the scan cut.
    return blocks.takeWhile((block) => block.endLine < frontier);
  }

  /// How many lines the scan behind the colours has read, for the test that
  /// holds a tap on a task box to the work the tap may do: one that settled
  /// the scan read the rest of the note, and the count says so.
  int get scannedLines => _scanner.scannedLineTotal;

  /// The note's blocks and definitions as of the buffer's revision, for a
  /// reader that would otherwise scan the note for them — or null when this
  /// styler does not have them whole: a scan of a revision the buffer has
  /// moved on from, or one an edit left owed ([settled]), which finishing
  /// here would put the rest of the note on the caller's frame.
  ///
  /// O(blocks): the list is copied, never the note read.
  ///
  /// Each hand-over carries what the edits did to the block list since the
  /// one before ([DocumentScan.changes]), so a reader that keeps something
  /// per block — the read pane's heights — updates what it has. Asking is
  /// therefore taking: the next hand-over counts from this one.
  DocumentScan? handOver() {
    if (revision != buffer.revision || !settled) return null;
    final since = _handedOver;
    final token = _handedOver = Object();
    return DocumentScan(
      blocks: _scanner.index.blocks,
      scope: _scope.on(buffer, buffer.revision),
      revision: buffer.revision,
      changes: (
        since: since,
        token: token,
        stretches: _scanner.takeChanges().stretches,
      ),
    );
  }

  /// The mark of the last hand-over, or null before the first.
  Object? _handedOver;

  /// The block holding [line], scanned up to it when the scan still owes it.
  Block? blockOf(int line) => _scanner.blockAt(line);

  /// The pictures on line [line] — each `![[embed]]` and `![alt](src)` — in
  /// the line's own coordinates, read off the reading its colours come from.
  List<LinePicture> picturesOf(int line) {
    final block = _scanner.blockAt(line);
    if (block == null) return const <LinePicture>[];
    final parsed = _parsedOf(block);
    if (parsed == null) return const <LinePicture>[];
    return parsed.inlines.picturesOn(line - block.startLine);
  }

  /// The target the link covering local offset [start] of [line] resolved
  /// to — the destination the parse gave it, so a reference link
  /// (`[text][label]`, whose own source spells no `](href)`) is followed
  /// from the editor as the read view follows it — or null when no link
  /// covers [start].
  String? linkHrefAt(int line, int start) {
    final block = _scanner.blockAt(line);
    if (block == null) return null;
    final parsed = _parsedOf(block);
    if (parsed == null) return null;
    for (final link in parsed.inlines.linksOn(line - block.startLine)) {
      if (start >= link.start && start <= link.end) return link.href;
    }
    return null;
  }

  /// The delimited constructs on line [line] that lie within it — emphasis,
  /// a link, a code span — in the line's columns, innermost last.
  List<LineSpan> spansOf(int line) {
    final block = _scanner.blockAt(line);
    if (block == null) return const <LineSpan>[];
    final parsed = _parsedOf(block);
    if (parsed == null) return const <LineSpan>[];
    return parsed.inlines.spansOn(line - block.startLine);
  }

  /// Line [line]'s tokens, disjoint and sorted.
  List<Token> tokensOf(int line) {
    final block = _scanner.blockAt(line);
    if (block == null) return const <Token>[];
    final text = buffer.lineAt(line);
    final tokens = <InlinePiece>[];
    switch (block.kind) {
      case BlockKind.fencedCode:
        return LineTokens.fence(block, line, text);
      case BlockKind.indentedCode:
        return <Token>[Token(TokenKind.codeBlock, 0, text.length)];
      case BlockKind.math:
        return <Token>[Token(TokenKind.mathBlock, 0, text.length)];
      case BlockKind.frontmatter:
        return <Token>[Token(TokenKind.frontmatter, 0, text.length)];
      case BlockKind.thematicBreak:
        return <Token>[Token(TokenKind.horizontalRule, 0, text.length)];
      case BlockKind.blank:
      case BlockKind.html:
        return const <Token>[];
      case BlockKind.div:
        // A column's fence is coloured as a code fence's; an unknown
        // div's is the text it is.
        if (block.divRole!.laysOut) return LineTokens.div(text);
      case BlockKind.heading:
      case BlockKind.paragraph:
      case BlockKind.listItem:
      case BlockKind.quote:
      case BlockKind.table:
        break;
    }
    final prefix = BlockParser.quotePrefixLength(
      text,
      block.quoteDepth,
      BlockParser.itemPrefixLength(block, text),
    );
    final parsed = _parsedOf(block);
    // A quote's marks are the tree's; a block too long to parse has no tree,
    // and its lines are matched as they look.
    final quoteMarks = block.kind == BlockKind.quote
        ? parsed?.quoteMarks
        : null;
    final structural = quoteMarks != null
        ? quoteMarks.on(line - block.startLine, text, tokens)
        : LineTokens.structure(block, line, text, prefix, tokens);
    if (block.kind == BlockKind.listItem && line == block.startLine) {
      LineTokens.fenceOpening(text, structural, tokens);
    }
    if (parsed != null) {
      tokens.addAll(parsed.inlines.piecesOn(line - block.startLine));
    }
    return LineTokens.flatten(tokens, structural);
  }

  // -------------------------------------------------------------------- inline

  /// The parse of [block], or null for one too long to parse.
  _Parsed? _parsedOf(Block block) {
    // What the cached parse was made of, not the object it was made from:
    // a block read back from a chunk that carries a shift is a fresh
    // `Block` every time (`BlockList.operator []`), so `identical` never
    // hit below an edit that changed the line count — every visible line
    // re-joined its whole block and hashed it, per frame (#362, #316).
    // Within one revision a block's text is its kind, its depths and its
    // lines, and the map is cleared by every edit.
    final cached = _byStart[block.startLine];
    if (cached != null &&
        cached.block.endLine == block.endLine &&
        cached.block.sameShape(block)) {
      return cached;
    }
    // Too long by the size of its lines in the note — two lookups — and not
    // by its text joined, which is the cost a limit is there to avoid: a
    // block that is over it was joined on every call, for none of them to
    // keep (#1326).
    if (buffer.offsetOfLine(block.endLine) -
            buffer.offsetOfLine(block.startLine) >
        _inlineLimit) {
      return null;
    }
    _blockTextReads++;
    final raw = BlockParser.blockText(
      block,
      buffer,
    ); // The items' indents too: what the reading makes of a block in a list
    // depends on them (`BlockParser.linePrefix`); and whether a table goes
    // on with one above, whose head it then has none of.
    final key =
        '${block.kind.index}:${block.quoteDepth}:'
        '${BlockParser.itemKeyOf(block)}:'
        '${block.entering?.table ?? false}|$raw';
    var parsed = _parses.remove(key);
    if (parsed == null || parsed.block.kind != block.kind) {
      final read = _reader.read(block, buffer, scope: _scope);
      parsed = _Parsed(block, read, LiveInlines.of(read, block.startLine));
    } else if (!identical(parsed.block, block)) {
      parsed = _Parsed(block, parsed.read, parsed.inlines);
    }
    _parses[key] = parsed;
    if (_parses.length > _parseCacheSize) _parses.remove(_parses.keys.first);
    _byStart[block.startLine] = parsed;
    return parsed;
  }

  // --------------------------------------------------------------- definitions

  /// The definition candidate lines of `[from, to)` in [buffer], in order:
  /// a definition, a footnote citation, or a line a footnote's body runs on
  /// to. The result says, per line, whether it leaves a footnote's body
  /// running (see [_opensBody]), and that state at [to]; `runningBody` is
  /// that state before [from].
  static _Holdings _holdingsOf(
    SourceBuffer buffer,
    int from,
    int to, {
    required bool runningBody,
  }) {
    final lines = <int>[];
    final running = <bool>[];
    var body = runningBody;
    for (var line = from; line < to; line++) {
      final text = buffer.lineAt(line);
      final opens = DocumentScope.opensDefinition(text);
      final opensFootnote = opens && DocumentScope.definesFootnote(text);
      final continues = body && DocumentScope.continuesFootnote(text);
      if (opens || continues) {
        lines.add(line);
        running.add(opensFootnote || continues);
      }
      body = opensFootnote || continues;
    }
    return (lines: lines, running: running, end: body);
  }

  /// Whether the definer at [line] leaves a footnote's body running, or
  /// false when [line] is no definer.
  bool _opensBodyAt(int line) {
    final at = _lowerBound(_definers, line);
    return at < _definers.length && _definers[at] == line && _opensBody[at];
  }

  /// The first index of [lines] whose value is at least [value].
  static int _lowerBound(List<int> lines, int value) {
    var low = 0;
    var high = lines.length;
    while (low < high) {
      final middle = (low + high) >> 1;
      if (lines[middle] < value) {
        low = middle + 1;
      } else {
        high = middle;
      }
    }
    return low;
  }

  /// Whether [edit] removed or wrote a line that can be a definition, cite a
  /// footnote or run a footnote's body, with [_definers] and [_opensBody]
  /// moved to the lines after it.
  bool _touchesDefinitions(SourceEdit edit) {
    final first = edit.firstLine;
    final delta = edit.lineDelta;
    final untouchedOld = edit.firstUntouchedLine;
    final untouchedNew = first + edit.insertedLines;

    final low = _lowerBound(_definers, first);
    final oldBody = untouchedOld > 0 && _opensBodyAt(untouchedOld - 1);
    final holdings = _holdingsOf(
      buffer,
      first,
      untouchedNew,
      runningBody: first > 0 && _opensBodyAt(first - 1),
    );

    // The lines after the edit keep what they held only when the footnote
    // body the edit starts from is still running at the surviving line; when
    // it is not, the indented run under the edit changed what it holds, and
    // is read to its end — as a run a body is running on to holds all of it,
    // and as one no body runs on to holds only what cites a footnote or
    // defines one on its own (the line an ended body leaves behind may
    // still be a citation).
    var stop = untouchedNew;
    if (holdings.end != oldBody) {
      while (stop < buffer.lineCount &&
          DocumentScope.continuesFootnote(buffer.lineAt(stop))) {
        stop++;
      }
      final run = _holdingsOf(
        buffer,
        untouchedNew,
        stop,
        runningBody: holdings.end,
      );
      holdings.lines.addAll(run.lines);
      holdings.running.addAll(run.running);
    }
    final keepFrom = _lowerBound(_definers, stop - delta);
    final touched = keepFrom > low || holdings.lines.isNotEmpty;
    if (delta != 0) {
      for (var at = keepFrom; at < _definers.length; at++) {
        _definers[at] += delta;
      }
    }
    _definers.replaceRange(low, keepFrom, holdings.lines);
    _opensBody.replaceRange(low, keepFrom, holdings.running);
    _readEntries(low, holdings.lines, count: keepFrom - low);
    // The lines above the edit that read the ones it changed — a definition's
    // destination and title, a footnote's body — read again too.
    var above = false;
    for (
      var at = _lowerBound(_definers, first - _farthestEntry);
      at < low;
      at++
    ) {
      if (_definers[at] + _entries[at].span < first) continue;
      final entry = DocumentScope.entryAt(buffer, _definers[at]);
      _definitionLinesRescanned++;
      if (entry.sameAs(_entries[at])) continue;
      _entries[at] = entry;
      _farthestEntry = math.max(_farthestEntry, entry.span);
      above = true;
    }
    return touched || above;
  }

  static bool _sameDefinitions(DocumentScope a, DocumentScope b) {
    if (a.references.length != b.references.length) return false;
    if (a.footnoteCounts.length != b.footnoteCounts.length) return false;
    for (final entry in a.references.entries) {
      final other = b.references[entry.key];
      if (other == null ||
          other.destination != entry.value.destination ||
          other.title != entry.value.title) {
        return false;
      }
    }
    for (final entry in a.footnoteCounts.entries) {
      if (b.footnoteCounts[entry.key] != entry.value) return false;
    }
    if (a.footnoteLabels.length != b.footnoteLabels.length) return false;
    for (var at = 0; at < a.footnoteLabels.length; at++) {
      if (a.footnoteLabels[at] != b.footnoteLabels[at]) return false;
    }
    return true;
  }
}

/// A run of a note's definition candidate lines: the lines, whether each
/// leaves a footnote's body running, and that state at the run's end.
typedef _Holdings = ({List<int> lines, List<bool> running, bool end});

/// A block's reading, and its constructs line by line, counted from the
/// block's first line: the same wherever the block moved to.
final class _Parsed {
  new(this.block, this.read, this.inlines);

  final Block block;
  final ReadBlock read;
  final LiveInlines inlines;

  /// The marks of the lines, when the block is a quote.
  late final QuoteMarks quoteMarks = QuoteMarks.of(
    read.node,
    read.block.startLine,
  );
}
