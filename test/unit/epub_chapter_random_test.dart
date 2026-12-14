// Random sequences of edits to generated chapters (#1534): whatever is
// edited reads back as it was edited, is well-formed, keeps what was not
// touched byte for byte, and loses no id.
//
// A few hundred sequences run in the suite. NIMAN_EDIT_SEQUENCES and
// NIMAN_EDIT_SEED run others: tens of thousands, other seeds.
import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/epub/edit/chapter_failure.dart';
import 'package:niman/src/epub/edit/chapter_lock.dart';

import '../fakes/epub_chapter_edit.dart';
import '../fakes/epub_chapter_gen.dart';
import '../fakes/epub_chapter_random.dart';

void main() {
  final sequences =
      int.tryParse(Platform.environment['NIMAN_EDIT_SEQUENCES'] ?? '') ?? 120;
  final seed = int.tryParse(Platform.environment['NIMAN_EDIT_SEED'] ?? '') ?? 7;

  for (final style in ChapterStyle.values) {
    test('${style.name}: $sequences random sequences read back as edited', () {
      final failures = <String>[];
      var written = 0;
      for (var n = 0; n < sequences; n++) {
        final rnd = Random(seed * 1000003 + style.index * 7919 + n);
        final source = chapterOf(generateChapter(rnd, style));
        expect(source.lock, isNull);
        final edit = randomEdits(rnd, source);
        try {
          final result = writeChecked(
            source,
            edit.markdown,
            movedIds: {
              for (final m in RegExp('id="([^"]+)"').allMatches(source.xhtml))
                m[1]!,
            },
            lostIds: {
              for (final m in RegExp(
                'id="((?:fn|n)[0-9]+)"',
              ).allMatches(source.xhtml))
                m[1]!,
            },
          );
          if (result.changes.isNotEmpty) written++;
          final tags = _tagsKept(source.xhtml, result.xhtml, edit.log);
          if (tags != null) failures.add('#$n ${edit.log}: $tags');
        } on ChapterWriteFailure catch (e) {
          // The one refusal an edit may meet: a block taken out from between
          // two runs of bare text would run them into one paragraph.
          if (e.detail.contains('run the text before and after')) continue;
          // And the ones that keep an element valid: nothing is written
          // between the parts of a figure, a definition list, and nothing
          // of a definition list is taken out alone.
          if (e.reason == ChapterFailureReason.noPlace) continue;
          if (e.reason == ChapterFailureReason.readOnly &&
              e.lock?.reason == ChapterLockReason.term) {
            continue;
          }
          failures.add('#$n ${edit.log}: $e');
        } on TestFailure catch (e) {
          failures.add('#$n ${edit.log}: ${e.message}');
        } on Object catch (e, stack) {
          failures.add('#$n ${edit.log}: $e\n$stack');
        }
      }
      expect(failures, isEmpty, reason: failures.take(5).join('\n---\n'));
      // The sequences must have written something.
      expect(written, greaterThan(sequences ~/ 2));
    });
  }
}

final RegExp _inlineOpen = RegExp(
  r'<(?:em|strong|i|b|span|a\s+href|sup)\b[^>]*>',
);

/// What a join or a split of paragraphs, when nothing else was edited,
/// left of the inline tags of the book: a join keeps every one, a split at
/// least every one; null when it kept them.
String? _tagsKept(String before, String after, List<String> log) {
  if (log.isEmpty) return null;
  final joins = log.where((l) => l.startsWith('join')).length;
  final splits = log.where((l) => l.startsWith('split')).length;
  if (joins + splits != log.length) return null;
  List<String> tags(String xhtml) =>
      _inlineOpen.allMatches(xhtml).map((m) => m[0]!).toList()..sort();
  final was = tags(before);
  final now = tags(after);
  if (splits == 0 && was.join() != now.join()) {
    return 'a join lost tags: ${was.length} before, ${now.length} after';
  }
  final left = [...now];
  for (final tag in was) {
    if (!left.remove(tag)) return 'a split lost the tag $tag';
  }
  return null;
}
