// A book taken from a catalog goes in a folder of its author's name, under
// the download folder, called by its title, in the format's extension (#1521).
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/opds/download/book_destination.dart';
import 'package:niman/src/opds/opds_format.dart';

import '../fakes/opds_samples.dart';

void main() {
  final url = Uri.parse('https://books.example.org/get/1');

  BookDestination of(
    String title,
    List<String> authors, {
    OpdsFormat format = OpdsFormat.epub,
    String folder = 'Libri',
    String unknown = 'Autore sconosciuto',
  }) => BookDestination.of(
    downloadFolder: folder,
    entry: sampleEntry(title: title, authors: authors),
    acquisition: sampleAcquisition(url, format: format),
    unknownAuthor: unknown,
  );

  test('is the author, then the title, with the format’s extension', () {
    final destination = of('Senilità', ['Italo Svevo']);
    expect(destination.folder, 'Libri/Italo Svevo');
    expect(destination.fileName, 'Senilità.epub');
  });

  test('takes the format of the file: pdf and the comic archives', () {
    expect(
      of('Dune', ['F. Herbert'], format: OpdsFormat.pdf).fileName,
      'Dune.pdf',
    );
    expect(
      of('Orion 1', ['X'], format: OpdsFormat.cbz).fileName,
      'Orion 1.cbz',
    );
    expect(
      of('Orion 2', ['X'], format: OpdsFormat.cbr).fileName,
      'Orion 2.cbr',
    );
  });

  test('is in the first author’s folder when there are several', () {
    expect(
      of('Good Omens', ['Terry Pratchett', 'Neil Gaiman']).folder,
      'Libri/Terry Pratchett',
    );
  });

  test('keeps the author as the catalog writes it', () {
    expect(of('x', ['Svevo, Italo']).folder, 'Libri/Svevo, Italo');
  });

  test('is in the unknown author’s folder when the entry has none', () {
    expect(of('x', const []).folder, 'Libri/Autore sconosciuto');
    expect(of('x', ['', '  ']).folder, 'Libri/Autore sconosciuto');
    expect(of('x', ['???']).folder, 'Libri/Autore sconosciuto');
  });

  test('skips an author that has no name a folder could have', () {
    expect(of('x', ['..', 'Jane Austen']).folder, 'Libri/Jane Austen');
  });

  test('makes awkward names names a file system holds', () {
    // Characters Windows and Android refuse, a trailing dot, a device name.
    expect(of('Who?', ['A/B: "C"']).folder, 'Libri/AB C');
    expect(of('What: a <book>?', ['x']).fileName, 'What a book.epub');
    expect(
      of('Dr. Strange.', ['J. R. R. Tolkien.']).folder,
      'Libri/J. R. R. Tolkien',
    );
    expect(of('Dr. Strange.', ['x']).fileName, 'Dr. Strange.epub');
    expect(of('x', ['CON']).folder, 'Libri/_CON');
    expect(of('AUX', ['x']).fileName, '_AUX.epub');
    expect(of('   ', ['x']).fileName, 'Book.epub');
  });

  test('never lets an author or a title go up or out of its folder', () {
    final destination = of('../../etc/passwd', [r'../Evil\Name']);
    final segments = [...destination.folder.split('/'), destination.fileName];
    expect(segments, hasLength(3));
    expect(segments, isNot(contains('..')));
    expect(segments.every((s) => !s.contains(RegExp(r'[\\/:]'))), isTrue);
  });

  test('cuts a name too long for a file system', () {
    final destination = of('T' * 400, ['A' * 400]);
    expect(destination.fileName.length, lessThanOrEqualTo(255));
    expect(destination.folder.split('/').last.length, lessThanOrEqualTo(255));
  });

  test('puts the author at the top when the download folder is the root', () {
    expect(of('x', ['Jane Austen'], folder: '').folder, 'Jane Austen');
  });

  test('a download folder of several folders is kept', () {
    expect(
      of('x', ['Jane Austen'], folder: 'Media/Libri').folder,
      'Media/Libri/Jane Austen',
    );
  });

  test('a fallback that is no name is still a name', () {
    expect(of('x', const [], unknown: '???').folder, 'Libri/Unknown author');
  });
}
