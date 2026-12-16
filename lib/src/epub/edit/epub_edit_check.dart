/// Whether a book may be edited, from its zip's directory and its
/// `META-INF/` alone: nothing of its text is read.
library;

import 'dart:io';

import 'package:niman/src/core/percent.dart';
import 'package:niman/src/epub/edit/epub_edit_refusal.dart';
import 'package:niman/src/epub/edit/zip_entry.dart';
import 'package:niman/src/epub/edit/zip_entry_read.dart';
import 'package:niman/src/epub/edit/zip_layout.dart';
import 'package:niman/src/epub/edit/zip_unsupported.dart';
import 'package:niman/src/epub/epub_text_bytes.dart';
import 'package:path/path.dart' as p;
import 'package:xml/xml.dart';

/// The two font obfuscations an `encryption.xml` may name: they scramble
/// the first bytes of a font file, not the book's text, and are no DRM.
const Set<String> epubFontObfuscations = {
  'http://www.idpf.org/2008/embedding',
  'http://ns.adobe.com/pdf/enc#RC',
};

/// The most an `encryption.xml` may weigh to be read.
const int _maxEncryptionBytes = 4 << 20;

/// What the check found out about a book.
final class EpubEditCheck {
  /// A book that may be edited; [obfuscated] are the files its
  /// `encryption.xml` lists, which are fonts.
  const new allowed(this.obfuscated) : refusal = null, detail = '';

  /// A book that may not, for [refusal]; [detail] is for the log.
  const new refused(this.refusal, this.detail) : obfuscated = const {};

  /// Why not, or null when the book may be edited.
  final EpubEditRefusal? refusal;

  /// What exactly, for the log.
  final String detail;

  /// The files the book's `encryption.xml` lists, as paths in the zip: the
  /// obfuscated fonts. They are the book's own and are never replaced.
  final Set<String> obfuscated;
}

/// Reads the directory of the book at [path] and its `META-INF/` files, and
/// says whether it may be edited. Synchronous: it belongs in an isolate.
EpubEditCheck checkEpubEdit(String path) {
  RandomAccessFile? file;
  try {
    file = File(path).openSync();
    return _check(file, ZipLayout.read(file));
  } on ZipUnsupported catch (error) {
    return EpubEditCheck.refused(
      error.problem == ZipProblem.notAZip
          ? EpubEditRefusal.notABook
          : EpubEditRefusal.unsupportedZip,
      error.detail,
    );
  } on FileSystemException catch (error) {
    return EpubEditCheck.refused(EpubEditRefusal.unreadable, error.message);
  } finally {
    file?.closeSync();
  }
}

/// [checkEpubEdit]'s verdict alone: null when the book may be edited. It is
/// cheap enough to ask of every book on screen, and a function of the path
/// only, so `Isolate.run(() => epubEditRefusalOf(path))` runs it.
EpubEditRefusal? epubEditRefusalOf(String path) => checkEpubEdit(path).refusal;

EpubEditCheck _check(RandomAccessFile file, ZipLayout layout) {
  ZipEntry? encryption;
  for (final entry in layout.entries) {
    switch (entry.name.toLowerCase()) {
      case 'meta-inf/signatures.xml':
        return const EpubEditCheck.refused(
          EpubEditRefusal.signed,
          'META-INF/signatures.xml',
        );
      case 'meta-inf/rights.xml' || 'meta-inf/license.lcpl':
        return EpubEditCheck.refused(EpubEditRefusal.protected, entry.name);
      case 'meta-inf/encryption.xml':
        encryption = entry;
    }
  }
  if (encryption == null) return const EpubEditCheck.allowed({});
  final XmlDocument document;
  try {
    final bytes = readZipEntry(
      file,
      layout,
      encryption,
      limit: _maxEncryptionBytes,
    );
    document = XmlDocument.parse(decodeEpubText(bytes));
  } on ZipUnsupported catch (error) {
    return EpubEditCheck.refused(
      EpubEditRefusal.protected,
      'encryption.xml cannot be read: ${error.detail}',
    );
  } on XmlException catch (error) {
    return EpubEditCheck.refused(
      EpubEditRefusal.protected,
      'encryption.xml does not parse: ${error.message}',
    );
  }
  return _encryption(document);
}

EpubEditCheck _encryption(XmlDocument document) {
  final listed = <String>{};
  for (final element in document.descendantElements) {
    switch (element.localName) {
      case 'EncryptedKey':
        return const EpubEditCheck.refused(
          EpubEditRefusal.protected,
          'encryption.xml holds a key',
        );
      case 'EncryptionMethod':
        final algorithm = element.getAttribute('Algorithm');
        if (!epubFontObfuscations.contains(algorithm)) {
          return EpubEditCheck.refused(
            EpubEditRefusal.protected,
            'encrypted with $algorithm',
          );
        }
      case 'EncryptedData':
        if (!element.descendantElements.any(
          (e) => e.localName == 'EncryptionMethod',
        )) {
          return const EpubEditCheck.refused(
            EpubEditRefusal.protected,
            'encryption.xml does not say how a file is encrypted',
          );
        }
      case 'CipherReference':
        if (element.getAttribute('URI') case final uri?) {
          listed.add(p.posix.normalize(percentDecoded(uri)));
        }
    }
  }
  return EpubEditCheck.allowed(listed);
}
