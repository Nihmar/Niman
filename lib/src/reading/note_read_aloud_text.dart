/// What a voice reads of a note (#1476): its paragraphs, found without a read
/// view to ask, so a note is read aloud from the editor as well.
///
/// The same blocks the read view draws are read the same way, so a sentence
/// the voice speaks is marked where the view has it. A note is read in
/// parts, a few hundred lines each, which keeps a novel-length note from
/// being typeset whole before its first sentence is said.
library;

import 'package:niman/src/epub/read_aloud_text.dart';
import 'package:niman/src/markdown/background_scan.dart';
import 'package:niman/src/markdown/block.dart';
import 'package:niman/src/markdown/read_parser.dart';
import 'package:niman/src/markdown/source_buffer.dart';

/// A note's blocks, read for a voice.
final class NoteReadAloudText {
  new _(this._buffer, this._scan, this.partLines)
    : _parser = ReadParser()..scope = _scan.scope;

  /// A note over [buffer]: scanned here when short, off the UI isolate when
  /// long.
  static Future<NoteReadAloudText> of(SourceBuffer buffer) async {
    final scan = buffer.lineCount <= syncScanLines
        ? DocumentScan.of(buffer)
        : await scanInBackground(buffer);
    return NoteReadAloudText._(buffer, scan, _parts(scan.blocks));
  }

  /// The longest note scanned on the UI isolate.
  static const int syncScanLines = 4000;

  /// About how many lines a part of the note holds.
  static const int partSize = 400;

  /// The line each part starts at, the first at 0: a note shorter than a part
  /// is one.
  final List<int> partLines;

  final SourceBuffer _buffer;
  final DocumentScan _scan;
  final ReadParser _parser;

  /// The lines of the note.
  int get lineCount => _buffer.lineCount;

  /// What the voice reads of the blocks that start from line [start] up to
  /// line [end].
  List<ReadAloudParagraph> paragraphs(int start, int end) {
    final blocks = _scan.blocks;
    var low = 0;
    var high = blocks.length;
    while (low < high) {
      final mid = (low + high) ~/ 2;
      if (blocks[mid].startLine < start) {
        low = mid + 1;
      } else {
        high = mid;
      }
    }
    return readAloudParagraphs([
      for (var i = low; i < blocks.length && blocks[i].startLine < end; i++)
        (line: blocks[i].startLine, block: _parser.of(blocks[i], _buffer)),
    ]);
  }

  static List<int> _parts(List<Block> blocks) {
    final starts = <int>[0];
    for (final block in blocks) {
      if (block.startLine - starts.last >= partSize) {
        starts.add(block.startLine);
      }
    }
    return starts;
  }
}
