/// Which of a note's Mermaid diagrams a fence is: the number a saved
/// diagram's file is named by.
///
/// It counts what the read view draws as a diagram (`ReadLeaf.drawsDiagram`),
/// read as the view reads it — the scanner's blocks, each as `ReadParser`
/// makes it — and not by a line pattern of its own, which took an indented
/// code block's fence for a fence and an empty fence for a diagram.
library;

import 'package:niman/src/markdown/block.dart';
import 'package:niman/src/markdown/block_parser.dart';
import 'package:niman/src/markdown/block_scanner.dart';
import 'package:niman/src/markdown/read_parser.dart';
import 'package:niman/src/markdown/source_buffer.dart';

/// Which of [buffer]'s diagrams — 1 for the first — opens on line [open]
/// (0-based); null when none opens there.
///
/// Only the lines up to [open] are scanned, and of the blocks before it
/// only those that can hold a diagram are read: a `mermaid` fence, and a
/// quote or an item with a fence line in it — a fence inside a longer fence
/// is the longer one's text, and a fence in a quote is drawn.
int? mermaidNumberAt(SourceBuffer buffer, int open) {
  if (open < 0 || open >= buffer.lineCount) return null;
  final scanner = BlockScanner(buffer, firstLines: open + 1);
  // No definitions: a fence is the same whatever a link points at.
  final scope = DocumentScope.ofLines(buffer, buffer.revision, const <int>[]);
  final parser = ReadParser();
  var number = 0;
  var line = 0;
  while (line <= open) {
    final block = scanner.blockAt(line);
    if (block == null) break;
    line = block.endLine;
    if (!_canHoldDiagram(block, buffer)) continue;
    var found = false;
    parser.read(block, buffer, scope: scope).forEachLeaf((leaf) {
      if (!leaf.drawsDiagram || leaf.node.line > open) return;
      number++;
      if (leaf.node.line == open) found = true;
    });
    if (found) return number;
  }
  return null;
}

/// Whether [block] may hold a diagram, off its first line and its lines.
bool _canHoldDiagram(Block block, SourceBuffer buffer) {
  if (block.kind == BlockKind.fencedCode) {
    return block.fenceInfo?.toLowerCase() == 'mermaid';
  }
  if (block.kind != BlockKind.quote && block.kind != BlockKind.listItem) {
    return false;
  }
  for (var at = block.startLine; at < block.endLine; at++) {
    final text = buffer.lineAt(at);
    if (text.contains('```') || text.contains('~~~')) return true;
  }
  return false;
}
