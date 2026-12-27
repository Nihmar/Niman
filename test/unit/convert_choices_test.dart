// What the Convert dialog offers for each set of sources (#1548): the
// formats, how the notes come out, where they go, and what a change of one
// answer does to the others.
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/convert/convert_choices.dart';
import 'package:niman/src/convert/convert_options.dart';
import 'package:niman/src/convert/convert_sources.dart';
import 'package:niman/src/convert/convert_spec.dart';
import 'package:niman/src/export/export_tree_pdf.dart' show onePdfMaxNotes;

const String _root = '/lib';

ConvertSources _library(List<ConvertPick> picks, {int? counted}) {
  final sources = ConvertSources.fromLibrary(picks, root: _root);
  return counted == null ? sources : sources.withFolderNotes(counted);
}

ConvertChoices _start(
  ConvertSources sources, {
  bool pdf = true,
  bool pageIsBook = false,
}) => ConvertChoices.start(sources, pdfAvailable: pdf, pageIsBook: pageIsBook);

void main() {
  group('the sources', () {
    test('are sorted by what each file is', () {
      final sources = _library([
        (path: 'a.md', isDir: false),
        (path: 'Books/b.epub', isDir: false),
        (path: 'Pages/p.HTML', isDir: false),
        (path: 'Pictures/c.png', isDir: false),
        (path: 'Docs', isDir: true),
      ]);
      expect(sources.notes.map((s) => s.path), ['a.md']);
      expect(sources.folders.map((s) => s.path), ['Docs']);
      expect(sources.books.single.path, endsWith('b.epub'));
      expect(sources.pages.single.path, endsWith('p.HTML'));
      expect(sources.leftOut, ['c.png']);
      expect(sources.counting, isTrue);
      expect(sources.withFolderNotes(5).noteCount, 6);
    });

    test("a pick inside a picked folder is that folder's already", () {
      final sources = _library([
        (path: 'Docs/a.md', isDir: false),
        (path: 'Docs/Deep', isDir: true),
        (path: 'Docs', isDir: true),
        (path: 'Docs', isDir: true),
        (path: 'Other/b.md', isDir: false),
      ]);
      expect(sources.folders.map((s) => s.path), ['Docs']);
      expect(sources.notes.map((s) => s.path), ['Other/b.md']);
    });

    test('the library swallows every other pick', () {
      final sources = _library([
        (path: '', isDir: true),
        (path: 'Docs', isDir: true),
        (path: 'x.md', isDir: false),
      ]);
      expect(sources.isLibrary, isTrue);
      expect(sources.folders.map((s) => s.path), ['']);
      expect(sources.notes, isEmpty);
    });

    test('files from outside: books and pages, the rest left out', () {
      final sources = ConvertSources.fromFiles(const [
        '/lib/Books/a.epub',
        '/elsewhere/b.epub',
        '/elsewhere/p.htm',
        '/elsewhere/n.md',
        '/elsewhere/z.zip',
      ], root: _root);
      expect(sources.books.map((s) => s.inLibrary), [true, false]);
      expect(sources.pages.single.inLibrary, isFalse);
      expect(sources.leftOut, ['n.md', 'z.zip']);
      expect(sources.counting, isFalse);
      expect(sources.allInLibrary, isFalse);
    });

    test('a share keeps the name it came with', () {
      final sources = ConvertSources.fromFiles(const [
        '/cache/123-Dune.epub',
      ], name: 'Dune.epub');
      expect(sources.books.single.label, 'Dune.epub');
    });
  });

  group('one note', () {
    final sources = _library([(path: 'Trips/Lisbon.md', isDir: false)]);

    test('asks the format and where, never how', () {
      final choices = _start(sources);
      expect(choices.asksNoteFormat, isTrue);
      expect(choices.asksHow, isFalse);
      expect(choices.asksSplit, isFalse);
      expect(choices.noteFormats, [
        ConvertNoteFormat.html,
        ConvertNoteFormat.pdf,
        ConvertNoteFormat.epub,
        ConvertNoteFormat.markdown,
      ]);
      expect(choices.wheres, [ConvertWhere.outside, ConvertWhere.library]);
      expect(choices.where, ConvertWhere.outside);
      expect(choices.folder, 'Trips');
      expect(choices.noteFormat, ConvertNoteFormat.pdf);
    });

    test('is offered a PDF even with no print engine: it is drawn', () {
      final choices = _start(sources, pdf: false);
      expect(choices.noteFormats, contains(ConvertNoteFormat.pdf));
    });

    test('is one job, written where it is told', () {
      final specs = ConvertSpecs.of(
        _start(sources).withWhere(ConvertWhere.library).withFolder('Out'),
        root: _root,
        libraryName: 'Lib',
        selectionName: 'Selection',
      );
      final spec = specs.single as OneNoteSpec;
      expect(spec.path, 'Trips/Lisbon.md');
      expect(spec.format, ConvertNoteFormat.pdf);
      expect(spec.folder, 'Out');
    });
  });

  group('several notes', () {
    final sources = _library([
      (path: 'a.md', isDir: false),
      (path: 'Trips/b.md', isDir: false),
    ]);

    test('offer one file a note, and a zip; one for an EPUB and a PDF', () {
      var choices = _start(sources);
      expect(choices.asksHow, isTrue);
      expect(choices.hows, [ConvertHow.file, ConvertHow.book, ConvertHow.zip]);
      choices = choices.withNoteFormat(ConvertNoteFormat.html);
      expect(choices.hows, [ConvertHow.file, ConvertHow.zip]);
      choices = choices.withNoteFormat(ConvertNoteFormat.epub);
      expect(choices.hows, [ConvertHow.file, ConvertHow.book, ConvertHow.zip]);
    });

    test('a book gives way when the format is no longer an EPUB', () {
      final choices = _start(sources)
          .withNoteFormat(ConvertNoteFormat.epub)
          .withHow(ConvertHow.book)
          .withNoteFormat(ConvertNoteFormat.html);
      expect(choices.how, ConvertHow.file);
    });

    test('a PDF of them all only up to as many as it holds (#1457)', () {
      ConvertChoices of(int count) => _start(
        _library([
          for (var i = 0; i < count; i++) (path: '$i.md', isDir: false),
        ]),
      ).withHow(ConvertHow.book);
      expect(of(onePdfMaxNotes).how, ConvertHow.book);
      expect(of(onePdfMaxNotes + 1).how, ConvertHow.file);
      expect(
        of(onePdfMaxNotes + 1).withNoteFormat(ConvertNoteFormat.epub).hows,
        contains(ConvertHow.book),
      );
    });

    test('beside the originals only for separate files', () {
      var choices = _start(sources);
      expect(choices.wheres, contains(ConvertWhere.beside));
      choices = choices.withWhere(ConvertWhere.beside);
      expect(choices.where, ConvertWhere.beside);
      choices = choices.withHow(ConvertHow.zip);
      expect(choices.wheres, isNot(contains(ConvertWhere.beside)));
      expect(choices.where, ConvertWhere.outside);
    });

    test('Markdown is not offered beside the notes: it would be a copy', () {
      var choices = _start(sources).withWhere(ConvertWhere.beside);
      choices = choices.withNoteFormat(ConvertNoteFormat.markdown);
      expect(choices.wheres, [ConvertWhere.outside, ConvertWhere.library]);
      expect(choices.where, ConvertWhere.outside);
    });

    test('no PDF without a print engine', () {
      final choices = _start(sources, pdf: false);
      expect(choices.noteFormats, isNot(contains(ConvertNoteFormat.pdf)));
      expect(choices.noteFormat, ConvertNoteFormat.html);
      expect(
        choices.withNoteFormat(ConvertNoteFormat.pdf).noteFormat,
        ConvertNoteFormat.html,
      );
    });

    test('become one loose job, a zip, or a book', () {
      List<ConvertSpec> specs(ConvertChoices choices) => ConvertSpecs.of(
        choices,
        root: _root,
        libraryName: 'Lib',
        selectionName: 'Selection',
      );
      final loose = specs(_start(sources)).single as LooseNotesSpec;
      expect(loose.paths, ['a.md', 'Trips/b.md']);
      expect(loose.ownFolder, isFalse);
      expect(loose.notes, 2);
      final zip =
          specs(_start(sources).withHow(ConvertHow.zip)).single as TreeSpec;
      expect(zip.book, isFalse);
      expect(zip.format, ConvertNoteFormat.pdf);
      final book =
          specs(
                _start(sources)
                    .withNoteFormat(ConvertNoteFormat.epub)
                    .withHow(ConvertHow.book),
              ).single
              as TreeSpec;
      expect(book.book, isTrue);
      expect(book.format, ConvertNoteFormat.epub);
      final pdf =
          specs(_start(sources).withHow(ConvertHow.book)).single as TreeSpec;
      expect(pdf.book, isTrue);
      expect(pdf.format, ConvertNoteFormat.pdf);
    });
  });

  group('a folder and the library', () {
    test('wait for their count before they can be converted', () {
      final choices = _start(_library([(path: 'Trips', isDir: true)]));
      expect(choices.canConvert, isFalse);
      final counted = choices.withSources(
        _library([(path: 'Trips', isDir: true)], counted: 24),
      );
      expect(counted.canConvert, isTrue);
      expect(counted.asksHow, isTrue);
    });

    test('an empty folder cannot be converted', () {
      final sources = _library([(path: 'Empty', isDir: true)], counted: 0);
      expect(_start(sources).canConvert, isFalse);
    });

    test('a folder is walked whole and named after itself', () {
      final specs = ConvertSpecs.of(
        _start(_library([(path: 'A/Trips', isDir: true)], counted: 24)),
        root: _root,
        libraryName: 'Lib',
        selectionName: 'Selection',
      );
      final spec = specs.single as LooseNotesSpec;
      expect(spec.dir, 'A/Trips');
      expect(spec.paths, isNull);
      expect(spec.name, 'Trips');
      expect(spec.ownFolder, isTrue);
      expect(spec.notes, 24);
    });

    test('the library is named after the library', () {
      final choices = _start(_library([(path: '', isDir: true)], counted: 9));
      final spec =
          ConvertSpecs.of(
                choices.withHow(ConvertHow.zip),
                root: _root,
                libraryName: 'My notes',
                selectionName: 'Selection',
              ).single
              as TreeSpec;
      expect(spec.dir, '');
      expect(spec.paths, isNull);
      expect(spec.name, 'My notes');
    });

    test('a folder of one note is still a folder: it is asked how', () {
      final choices = _start(
        _library([(path: 'Trips', isDir: true)], counted: 1),
        pdf: false,
      );
      expect(choices.asksHow, isTrue);
      expect(choices.noteFormats, isNot(contains(ConvertNoteFormat.pdf)));
    });
  });

  group('a shared file whose copy is not named for what it is', () {
    test('is told by the name it came with', () {
      final sources = ConvertSources.fromFiles(
        const ['/cache/share_9f3a'],
        root: _root,
        name: 'Dune.epub',
      );
      expect(sources.books.single.label, 'Dune.epub');
      expect(sources.leftOut, isEmpty);
    });

    test('is told by what the caller found it to be, when no name says', () {
      final sources = ConvertSources.fromFiles(
        const ['/cache/share_9f3a'],
        root: _root,
        name: 'msf:1234',
        kind: ConvertKind.book,
      );
      expect(sources.books, hasLength(1));
      expect(sources.leftOut, isEmpty);
      // With nothing to say, it is left out, as before.
      final none = ConvertSources.fromFiles(const ['/cache/share_9f3a']);
      expect(none.leftOut, ['share_9f3a']);
    });
  });

  group('books', () {
    final one = ConvertSources.fromFiles(const [
      '/lib/Books/dune.epub',
    ], root: _root);
    final several = ConvertSources.fromFiles(const [
      '/lib/Books/a.epub',
      '/lib/Books/b.epub',
    ], root: _root);

    test('one book: how it is cut, and where in the library', () {
      final choices = _start(one);
      expect(choices.asksNoteFormat, isFalse);
      expect(choices.asksBookFormat, isFalse);
      expect(choices.asksSplit, isTrue);
      expect(choices.asksHow, isFalse);
      expect(choices.allToNotes, isTrue);
      expect(choices.wheres, [ConvertWhere.library, ConvertWhere.beside]);
      expect(choices.where, ConvertWhere.library);
      // Where the book was put, as the dialog it replaces started.
      expect(choices.folder, 'Books');
    });

    test('a book from outside has no original to be beside', () {
      final outside = ConvertSources.fromFiles(const [
        '/else/dune.epub',
      ], root: _root);
      expect(_start(outside).wheres, [ConvertWhere.library]);
    });

    test('several books: a note each, beside them or in a folder', () {
      final choices = _start(several).withWhere(ConvertWhere.beside);
      final specs = ConvertSpecs.of(
        choices.withSplit(ConvertSplit.oneNote),
        root: _root,
        libraryName: 'Lib',
        selectionName: 'Selection',
      );
      expect(specs, hasLength(2));
      final book = specs.first as BookSpec;
      expect(book.split, ConvertSplit.oneNote);
      expect(book.parent, 'Books');
    });
  });

  group('web pages', () {
    final one = ConvertSources.fromFiles(const ['/else/p.html']);
    final several = ConvertSources.fromFiles(const [
      '/else/p.html',
      '/else/q.html',
    ]);

    test('one page: a note, an EPUB or a PDF; nothing to cut', () {
      final choices = _start(one);
      expect(choices.pageFormats, [
        ConvertPageFormat.note,
        ConvertPageFormat.epub,
        ConvertPageFormat.pdf,
      ]);
      expect(choices.asksSplit, isFalse);
      expect(choices.wheres, [ConvertWhere.library]);
    });

    test('a page that is a book is cut only as notes', () {
      var choices = _start(one, pageIsBook: true);
      expect(choices.asksSplit, isTrue);
      choices = choices.withPageFormat(ConvertPageFormat.pdf);
      expect(choices.asksSplit, isFalse);
      expect(choices.wheres, [ConvertWhere.outside, ConvertWhere.library]);
    });

    test('a book page is converted as a book; several are pages', () {
      List<ConvertSpec> specs(ConvertSources sources) => ConvertSpecs.of(
        _start(sources, pageIsBook: true).withSplit(ConvertSplit.oneNote),
        root: _root,
        libraryName: 'Lib',
        selectionName: 'Selection',
      );
      expect((specs(one).single as PageNotesSpec).split, ConvertSplit.oneNote);
      expect(specs(several).whereType<PageNotesSpec>().map((s) => s.split), [
        null,
        null,
      ]);
    });

    test('several pages made files are asked one place, not one each', () {
      final choices = _start(several)
          .withPageFormat(ConvertPageFormat.pdf)
          .withWhere(ConvertWhere.outside);
      final specs = ConvertSpecs.of(
        choices,
        root: _root,
        libraryName: 'Lib',
        selectionName: 'Selection',
      );
      expect(specs.whereType<PageFileSpec>().map((s) => s.oneOfSeveral), [
        true,
        true,
      ]);
      expect(specs.first.files, 1);
    });

    test('several pages: no PDF without an engine', () {
      final choices = _start(several, pdf: false);
      expect(choices.pageFormats, [
        ConvertPageFormat.note,
        ConvertPageFormat.epub,
      ]);
    });
  });

  group('a mix', () {
    final sources = ConvertSources.fromLibrary(const [
      (path: 'a.md', isDir: false),
      (path: 'b.md', isDir: false),
      (path: 'Books/c.epub', isDir: false),
      (path: 'Docs/d.html', isDir: false),
      (path: 'Docs/e.png', isDir: false),
    ], root: _root);

    test('asks a format for each kind and how only for the books', () {
      final choices = _start(sources);
      expect(choices.kinds, 3);
      expect(choices.asksNoteFormat, isTrue);
      expect(choices.asksBookFormat, isTrue);
      expect(choices.asksPageFormat, isTrue);
      expect(choices.asksHow, isFalse);
      expect(choices.asksSplit, isTrue);
      expect(sources.leftOut, ['e.png']);
    });

    test('is one job a kind, the notes loose', () {
      final specs = ConvertSpecs.of(
        _start(sources),
        root: _root,
        libraryName: 'Lib',
        selectionName: 'Selection',
      );
      expect(specs.map((s) => s.runtimeType), [
        LooseNotesSpec,
        BookSpec,
        PageNotesSpec,
      ]);
    });

    test('goes outside only for the files that are not notes', () {
      final choices = _start(sources);
      expect(choices.allToNotes, isFalse);
      expect(choices.wheres, contains(ConvertWhere.outside));
      final all = choices.withNoteFormat(ConvertNoteFormat.markdown);
      expect(all.wheres, [ConvertWhere.outside, ConvertWhere.library]);
    });
  });
}
