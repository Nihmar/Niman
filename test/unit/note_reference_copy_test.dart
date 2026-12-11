// #1451: the wikilink a note is copied as. The shortest-target rule is the
// suggester's (#704); what is held here is that the copy asks it, and what
// it writes when there is none.
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/ui/note_reference_copy.dart';

import '../fakes/fake_wikilink_suggester.dart';

void main() {
  test('the wikilink is the target the suggester gives the path', () async {
    final suggester = FakeWikilinkSuggester();

    expect(
      await noteWikilink('Work/Meeting.md', suggester: suggester),
      '[[Meeting]]',
    );
  });

  test('without a suggester, the path in the library without .md, which '
      'no other note shares', () async {
    expect(
      await noteWikilink('Work/Meeting.md', suggester: null),
      '[[Work/Meeting]]',
    );
    expect(
      await noteWikilink('Home/Meeting.md', suggester: null),
      isNot(await noteWikilink('Work/Meeting.md', suggester: null)),
    );
    expect(await noteWikilink('Top.MD', suggester: null), '[[Top]]');
  });
}
