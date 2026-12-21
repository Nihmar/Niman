// The Journal stays the place while the note on screen is an entry it opened:
// one rule, in the navigation's own state.
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/core/settings/features.dart';
import 'package:niman/src/core/settings/navigation_layout.dart';
import 'package:niman/src/ui/shell_navigation.dart';
import 'package:niman/src/ui/shell_navigation_state.dart';

void main() {
  late ShellNavigationState nav;
  late int told;

  setUp(() {
    nav = ShellNavigationState(features: () => const Features());
    told = 0;
    nav.tabListenable.addListener(() => told++);
    nav.visit(ShellTab.journal);
    told = 0;
  });

  tearDown(() => nav.dispose());

  test('an entry opened in the Journal is shown on it, and says so', () {
    nav.openedNote('Journal/a.md', inJournal: true);
    expect(nav.tab, ShellTab.journal);
    expect(nav.journalEntry, 'Journal/a.md');
    expect(nav.journalEntryOpen, isTrue);
    expect(told, 1, reason: 'what listens to the place hears it');
  });

  test('the entries it opened, and only those, keep the Journal', () {
    nav
      ..openedNote('Journal/a.md', inJournal: true)
      ..openedNote('Journal/b.md', inJournal: true)
      ..shownNote('Journal/a.md');
    expect(nav.journalEntry, 'Journal/a.md');
    expect(nav.tab, ShellTab.journal);

    nav.shownNote('notes/other.md');
    expect(nav.tab, ShellTab.files);
    expect(nav.journalEntry, isNull);
  });

  test('another note opened ends it for Files', () {
    nav
      ..openedNote('Journal/a.md', inJournal: true)
      ..openedNote('Journal/a.md', inJournal: false);
    expect(nav.tab, ShellTab.files);
    expect(nav.journalEntryOpen, isFalse);
  });

  test('no note left on screen shows the Journal its page', () {
    nav
      ..openedNote('Journal/a.md', inJournal: true)
      ..shownNote(null);
    expect(nav.tab, ShellTab.journal);
    expect(nav.journalEntryOpen, isFalse);
  });

  test("closing the entry's tab shows the page, whatever tab is next", () {
    nav
      ..openedNote('Journal/a.md', inJournal: true)
      ..shownNote('notes/other.md', closed: true);
    expect(nav.tab, ShellTab.journal);
    expect(nav.journalEntryOpen, isFalse);
  });

  test('the entries opened on this stay are held while one shows', () {
    nav
      ..openedNote('Journal/a.md', inJournal: true)
      ..openedNote('Journal/b.md', inJournal: true);
    expect(nav.holdsEntry('Journal/a.md'), isTrue);
    expect(nav.holdsEntry('Journal/c.md'), isFalse);
    nav.showJournalPage();
    expect(nav.holdsEntry('Journal/a.md'), isFalse);
  });

  test('the page can be asked for, and an entry opened again', () {
    nav
      ..openedNote('Journal/a.md', inJournal: true)
      ..showJournalPage();
    expect(nav.journalEntryOpen, isFalse);
    expect(nav.tab, ShellTab.journal);
    told = 0;
    nav.showJournalPage();
    expect(told, 0, reason: 'already there');

    nav.openedNote('Journal/a.md', inJournal: true);
    expect(nav.journalEntryOpen, isTrue);
  });

  test('another place ends it, and forgets the entries', () {
    nav
      ..openedNote('Journal/a.md', inJournal: true)
      ..tab = ShellTab.todo;
    expect(nav.journalEntryOpen, isFalse);

    nav
      ..tab = ShellTab.journal
      ..openedNote('Journal/b.md', inJournal: true)
      ..shownNote('Journal/a.md');
    expect(nav.tab, ShellTab.files, reason: 'a was not opened on this stay');
  });

  test('nothing changes while the Journal shows its page', () {
    nav.shownNote('notes/other.md');
    expect(nav.tab, ShellTab.journal);
    nav.openedNote('notes/other.md', inJournal: false);
    expect(nav.tab, ShellTab.journal);
    expect(told, 0);
  });

  group('the search column', () {
    test('remembers the place it covers, and the rail marks it', () {
      nav
        ..tab = ShellTab.todo
        ..tab = ShellTab.search;
      expect(nav.searchFrom, ShellTab.todo);
      // Search has no item in the default rail.
      expect(nav.railPlace(ShellTab.search), ShellTab.todo);
      expect(nav.railPlace(ShellTab.files), ShellTab.files);
    });

    test('a rail that has the search item marks the search', () {
      nav
        ..place(const NavigationLayout(order: ['files', 'search', 'settings']))
        ..tab = ShellTab.search;
      expect(nav.railPlace(ShellTab.search), ShellTab.search);
    });

    test('the quick note and settings stand for the notes', () {
      nav
        ..tab = ShellTab.quickNote
        ..tab = ShellTab.search;
      expect(nav.searchFrom, ShellTab.files);
    });

    test('a note opened from it is not covered again by the place', () {
      nav
        ..tab = ShellTab.todo
        ..tab = ShellTab.search;
      told = 0;
      nav.openedNote('notes/found.md', inJournal: false);
      expect(nav.searchFrom, ShellTab.files);
      expect(told, 1, reason: 'the rail marks the notes');
      // The decks have no page over the notes.
      nav
        ..tab = ShellTab.study
        ..tab = ShellTab.search
        ..openedNote('notes/found.md', inJournal: false);
      expect(nav.searchFrom, ShellTab.study);
    });

    test("over an entry of the Journal's, leaves the entry on screen", () {
      nav
        ..tab = ShellTab.journal
        ..openedNote('Journal/a.md', inJournal: true)
        ..tab = ShellTab.search;
      expect(nav.searchFrom, ShellTab.files);
    });

    test('opened again from the search itself, keeps the place', () {
      nav
        ..tab = ShellTab.study
        ..tab = ShellTab.search
        ..tab = ShellTab.search;
      expect(nav.searchFrom, ShellTab.study);
    });
  });

  // A place opened beside the notes keeps its page in the second pane
  // whatever the place on screen is: one rule, here.
  group('a place beside the notes', () {
    setUp(() {
      nav.visit(ShellTab.files);
      told = 0;
    });

    ShellTab? page(int pane, {bool split = true}) =>
        nav.pageIn(pane, split: split);

    test('shows its page in the second pane and moves nothing else', () {
      nav.openBeside(ShellTab.todo);
      expect(nav.tab, ShellTab.files, reason: 'the rail keeps its mark');
      expect(nav.contentTab, isNull);
      expect(page(1), ShellTab.todo);
      expect(page(0), isNull, reason: 'the first pane keeps its notes');
      expect(nav.pages, contains(ShellTab.todo));
      expect(nav.visited, contains(ShellTab.todo));
      expect(told, 1, reason: 'what listens to the place hears it');
    });

    test('stays while the place on screen changes', () {
      nav
        ..openBeside(ShellTab.todo)
        ..visit(ShellTab.search)
        ..visit(ShellTab.files);
      expect(page(1), ShellTab.todo);
      expect(nav.pageOn(ShellTab.todo, split: true), isTrue);
    });

    test('pressed on the rail it becomes the place and stays in its pane', () {
      // The focused pane is the first one, where a place would be pinned.
      nav
        ..openBeside(ShellTab.todo)
        ..pin(ShellTab.todo, 0);
      expect(nav.tab, ShellTab.todo);
      expect(nav.contentTab, ShellTab.todo);
      expect(nav.contentPane, ShellNavigationState.besidePane);
      expect(page(1), ShellTab.todo);
      expect(page(0), isNull);
      expect(
        nav.paneOfPage(ShellTab.todo, split: true),
        ShellNavigationState.besidePane,
        reason: 'one page, in one pane',
      );
    });

    test('opened beside while it is the place, moves from the first pane', () {
      nav.pin(ShellTab.todo, 0);
      expect(page(0), ShellTab.todo);
      nav.openBeside(ShellTab.todo);
      expect(nav.tab, ShellTab.todo);
      expect(page(0), isNull);
      expect(page(1), ShellTab.todo);
    });

    test('another place pinned in the first pane stands beside it', () {
      nav
        ..openBeside(ShellTab.todo)
        ..pin(ShellTab.home, 0);
      expect(page(0), ShellTab.home);
      expect(page(1), ShellTab.todo);
      expect(nav.beside, ShellTab.todo);
    });

    test('another place pinned in the second pane takes its place there', () {
      nav
        ..openBeside(ShellTab.todo)
        ..pin(ShellTab.home, ShellNavigationState.besidePane);
      expect(nav.beside, ShellTab.home);
      expect(page(1), ShellTab.home);
      expect(page(0), isNull);
    });

    test('a second place beside replaces the first', () {
      nav
        ..openBeside(ShellTab.todo)
        ..openBeside(ShellTab.shelf);
      expect(nav.beside, ShellTab.shelf);
      expect(page(1), ShellTab.shelf);
    });

    test('a place with another page in that pane takes the pane from it', () {
      nav
        ..pin(ShellTab.home, ShellNavigationState.besidePane)
        ..openBeside(ShellTab.todo);
      expect(nav.contentTab, isNull);
      expect(nav.tab, ShellTab.files, reason: 'Home gave the place up');
      expect(page(1), ShellTab.todo);
    });

    test('closed, gives the pane back and keeps the place on screen', () {
      nav
        ..openBeside(ShellTab.todo)
        ..closeBeside();
      expect(nav.beside, isNull);
      expect(page(1), isNull);
      expect(nav.pages, isNot(contains(ShellTab.todo)));
      expect(nav.tab, ShellTab.files);
    });

    test('closed while it is the place, the tree keeps the rail', () {
      nav
        ..openBeside(ShellTab.todo)
        ..pin(ShellTab.todo, 0)
        ..closeBeside();
      expect(nav.beside, isNull);
      expect(nav.contentTab, isNull);
      expect(nav.tab, ShellTab.files);
    });

    test('a note that takes the second pane takes it from the page', () {
      nav
        ..openBeside(ShellTab.todo)
        ..workspaceMoved(null);
      expect(nav.besideShown, isTrue, reason: 'nothing came into the pane');
      nav.workspaceMoved('a.md');
      expect(nav.besideShown, isFalse);
      expect(page(1), isNull);
      expect(nav.beside, ShellTab.todo, reason: 'its chip stays');
      nav.showBeside();
      expect(page(1), ShellTab.todo);
      nav.workspaceMoved('a.md');
      expect(nav.besideShown, isTrue, reason: 'the same note is no new one');
    });

    test('a note that takes the pane from the place on screen ends it', () {
      nav
        ..openBeside(ShellTab.todo)
        ..pin(ShellTab.todo, 0)
        ..workspaceMoved('a.md');
      expect(nav.tab, ShellTab.files);
      expect(page(1), isNull);
    });

    test('the notes of the first pane moving leave it alone', () {
      nav
        ..openBeside(ShellTab.todo)
        ..workspaceMoved(null)
        ..workspaceMoved(null);
      expect(nav.besideShown, isTrue);
    });

    test('is covered only while its page shows, in a split window', () {
      expect(nav.coveredPane(split: true), isNull);
      nav.openBeside(ShellTab.todo);
      expect(nav.coveredPane(split: true), ShellNavigationState.besidePane);
      expect(nav.coveredPane(split: false), isNull);
      nav.yieldBeside();
      expect(nav.coveredPane(split: true), isNull);
    });

    test('without a split it is not drawn, and nothing is lost', () {
      nav.openBeside(ShellTab.todo);
      expect(page(1, split: false), isNull);
      expect(nav.paneOfPage(ShellTab.todo, split: false), 0);
      expect(page(1), ShellTab.todo, reason: 'it is back with the split');
    });

    test('the Journal beside shows with its entries open in the notes', () {
      nav
        ..openBeside(ShellTab.journal)
        ..openedNote('Journal/a.md', inJournal: false);
      expect(nav.journalEntryOpen, isFalse);
      expect(page(1), ShellTab.journal);
      expect(nav.pageOn(ShellTab.journal, split: true), isTrue);
    });

    test('the Journal beside and the place keeps its page beside an entry', () {
      nav
        ..openBeside(ShellTab.journal)
        ..pin(ShellTab.journal, 0)
        ..openedNote('Journal/a.md', inJournal: true);
      expect(nav.journalEntryOpen, isTrue);
      expect(page(1), ShellTab.journal);
    });

    test('a place with no page cannot be opened beside', () {
      expect(() => nav.openBeside(ShellTab.search), throwsAssertionError);
    });
  });
}
