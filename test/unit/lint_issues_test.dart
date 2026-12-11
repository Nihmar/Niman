// The Markdown check (#1464): what the tidy would change in a note, as places
// that can be fixed one at a time.
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/editor/markdown_format.dart';
import 'package:niman/src/lint/lint_issues.dart';
import 'package:niman/src/lint/lint_rule.dart';

void main() {
  final rules = LintRule.defaults;

  List<LintIssue> check(String text) => lintIssues(text, rules);

  String fixAll(String text) => formatMarkdown(text, rules: rules);

  test('a tidy note has no issues', () {
    expect(check('# Title\n\n- one\n- two\n'), isEmpty);
    expect(check(''), isEmpty);
  });

  test('a place is where the tidy writes lines differently', () {
    const text = '# Title\n\n- one\n\n- two\n\nend   \n';
    final issues = check(text);
    expect(issues.map((i) => i.line), [3, 6]);
    expect(issues.first.removed, ['']);
    expect(issues.first.added, isEmpty);
    expect(issues.last.removed, ['end   ']);
    expect(issues.last.added, ['end']);
  });

  test('a place the tidy only adds to is the line it goes before', () {
    final issues = check('para\n# Heading\n');
    expect(issues.single.line, 1);
    expect(issues.single.removed, isEmpty);
    expect(issues.single.added, ['']);
  });

  test('fixing one place leaves the others as they are', () {
    const text = '# Title\n\n- one\n\n- two\n\nend   \n';
    final issues = check(text);
    final fixed = fixedIssue(text, issues.first, tidied: fixAll(text));
    expect(fixed, '# Title\n\n- one\n- two\n\nend   \n');
    expect(check(fixed).single.removed, ['end   ']);
  });

  test('fixing every place, one after another, is the whole tidy', () {
    const text = '#Title\n\n\n- one\n\n- [X]  two\n\n\nwrapped\nline   \n';
    var current = text;
    for (var step = 0; step < 20; step++) {
      final issues = check(current);
      if (issues.isEmpty) break;
      current = fixedIssue(current, issues.first, tidied: fixAll(current));
    }
    expect(current, fixAll(text));
    expect(check(current), isEmpty);
  });

  test('a note with no final line break has one issue, on its last line', () {
    final issues = check('# Title');
    expect(issues, hasLength(1));
    expect(issues.single.line, 0);
    expect(
      fixedIssue('# Title', issues.single, tidied: fixAll('# Title')),
      '# Title\n',
    );
  });

  test('a change the diff splits in two is one issue', () {
    const text = '#Title\n\n\n- one\n\n- [X]  two\n\n\nwrapped\nline   \n';
    final first = check(text).first;
    final fixed = fixedIssue(text, first, tidied: fixAll(text));
    expect(fixed, isNot(contains('[x] two\n- [x] two')));
    expect('- [x] two'.allMatches(fixed).length, 1);
  });

  test('only the rules given are checked', () {
    const text = '- one\n\n- two\n';
    expect(lintIssues(text, {LintRule.tightLists}), isNotEmpty);
    expect(
      lintIssues('- [X] a\n', {LintRule.tightLists}),
      isEmpty,
      reason: 'the task marker rule is off',
    );
  });
}
