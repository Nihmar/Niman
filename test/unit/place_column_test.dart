// Which column each place shows in the wide shell's left island: one table
// that the rail, the island, the toggle and the active-place rule all read.
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/ui/place_column.dart';
import 'package:niman/src/ui/shell_navigation.dart';

void main() {
  test('each place has its column, and Home has none', () {
    expect(placeColumnOf(ShellTab.home), isNull);
    expect(placeColumnOf(ShellTab.files), PlaceColumn.notes);
    expect(placeColumnOf(ShellTab.search), PlaceColumn.search);
    expect(placeColumnOf(ShellTab.study), PlaceColumn.study);
    expect(placeColumnOf(ShellTab.todo), PlaceColumn.todo);
    expect(placeColumnOf(ShellTab.shelf), PlaceColumn.books);
  });

  test(
    'the Journal and the Books are pages in a pane, as Home and Todo are',
    () {
      expect(placeColumnOf(ShellTab.journal), PlaceColumn.journal);
      for (final tab in [ShellTab.journal, ShellTab.shelf]) {
        expect(contentTabs, contains(tab));
        expect(opensItsColumn(tab), isFalse);
      }
    },
  );

  test(
    'the notes, the search, the decks and the projects are their column',
    () {
      expect([
        for (final tab in ShellTab.values)
          if (opensItsColumn(tab)) tab,
      ], unorderedEquals([ShellTab.files, ...sidebarViews]));
    },
  );

  test('every column of the table is one a place shows', () {
    final shown = {for (final tab in ShellTab.values) ?placeColumnOf(tab)};
    expect(shown, PlaceColumn.values.toSet());
  });
}
