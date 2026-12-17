import 'dart:io';
import 'dart:typed_data';

import 'package:niman/src/epub/edit/zip_entry_read.dart';
import 'package:niman/src/epub/edit/zip_layout.dart';
import 'package:niman/src/epub/edit/zip_unsupported.dart';
import 'package:niman/src/epub/epub_archive.dart';
import 'package:niman/src/epub/epub_text_bytes.dart';
import 'package:xml/xml.dart';

/// A book's obfuscated fonts are scrambled with a key made from its package
/// identifier: a package document that names another identifier would leave
/// them unreadable. Throws [ZipEntryNotReplaceable] when [replacements]
/// holds a package document whose identifier is not the one the book's has.
///
/// Reads the book's container and package document at [path]; synchronous.
void guardFontKey(String path, Map<String, Uint8List> replacements) {
  final file = File(path).openSync();
  try {
    final layout = ZipLayout.read(file);
    XmlDocument read(String name) {
      final entry = layout.named(name);
      if (entry == null) {
        throw ZipUnsupported(ZipProblem.damaged, '"$name" is not in the book');
      }
      final bytes = readZipEntry(file, layout, entry, limit: epubMaxTextBytes);
      return XmlDocument.parse(decodeEpubText(bytes));
    }

    final rootfile = read('META-INF/container.xml').descendantElements
        .where((e) => e.localName == 'rootfile')
        .firstOrNull;
    final opfPath = rootfile?.getAttribute('full-path');
    final given = opfPath == null ? null : replacements[opfPath];
    if (opfPath == null || given == null) return;
    final now = XmlDocument.parse(decodeEpubText(given));
    if (_identifier(read(opfPath)) != _identifier(now)) {
      throw ZipEntryNotReplaceable(
        opfPath,
        'the book has obfuscated fonts, and its identifier is their key',
      );
    }
  } on XmlException catch (error) {
    throw ZipUnsupported(ZipProblem.damaged, 'not XML: ${error.message}');
  } finally {
    file.closeSync();
  }
}

String? _identifier(XmlDocument package) {
  final unique = package.rootElement.getAttribute('unique-identifier');
  final identifiers = [
    for (final element in package.descendantElements)
      if (element.localName == 'identifier') element,
  ];
  for (final element in identifiers) {
    if (unique == null || element.getAttribute('id') == unique) {
      return element.innerText.trim();
    }
  }
  return null;
}
