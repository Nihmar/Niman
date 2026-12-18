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
}
