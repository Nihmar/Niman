/// How a chapter's file was encoded, to write the same bytes back (#1534):
/// its byte order mark, UTF-16 order, or the single-byte encoding it
/// declares, with a character reference for what that encoding lacks.
library;

import 'dart:convert';
import 'dart:typed_data';

import 'package:niman/src/epub/epub_text_bytes.dart';
import 'package:niman/src/markdown/note_bytes.dart';

/// The encoding of one chapter's file.
final class ChapterEncoding {
  /// An encoding of [kind], opened by a byte order mark when [bom]; [c1] are
  /// the bytes `0x80`–`0x9F` a single-byte file already has.
  const new(this.kind, {this.bom = false, this.c1 = const {}});

  /// How [bytes] are read by [decodeEpubText].
  factory of(Uint8List bytes) {
    final found = epubTextEncodingOf(bytes);
    return ChapterEncoding(
      found.encoding,
      bom: found.bom,
      c1: found.encoding == EpubTextEncoding.windows1252
          ? {
              for (final byte in bytes)
                if (byte >= 0x80 && byte <= 0x9F) byte,
            }
          : const {},
    );
  }

  /// What the text is written as.
  final EpubTextEncoding kind;

  /// Whether a byte order mark opens the file.
  final bool bom;

  /// The bytes `0x80`–`0x9F` the file has. They are Windows-1252's quotes,
  /// dashes and euro, but a file may declare ISO-8859-1, where a strict
  /// reader takes them for control characters: only the ones the file uses
  /// are written, and any other such character is a reference.
  final Set<int> c1;

  /// [text] as the bytes of this encoding. A character the encoding cannot
  /// hold is written as a numeric character reference: only where [text]
  /// has one outside a tag, a comment or a CDATA section would that be
  /// wrong, and text the write-back adds never stands in one.
  Uint8List encode(String text) {
    switch (kind) {
      case EpubTextEncoding.utf8 || EpubTextEncoding.utf8Bom:
        final body = utf8.encode(text);
        if (!bom) return Uint8List.fromList(body);
        return Uint8List.fromList([0xEF, 0xBB, 0xBF, ...body]);
      case EpubTextEncoding.utf16le || EpubTextEncoding.utf16be:
        final big = kind == EpubTextEncoding.utf16be;
        final units = text.codeUnits;
        final out = Uint8List((units.length + (bom ? 1 : 0)) * 2);
        var at = 0;
        void put(int unit) {
          out[at++] = big ? unit >> 8 : unit & 0xFF;
          out[at++] = big ? unit & 0xFF : unit >> 8;
        }

        if (bom) put(0xFEFF);
        units.forEach(put);
        return out;
      case EpubTextEncoding.windows1252:
        return _windows1252(text);
    }
  }

  Uint8List _windows1252(String text) {
    final out = BytesBuilder(copy: false);
    for (final rune in text.runes) {
      final byte = rune < 0x80 || (rune >= 0xA0 && rune <= 0xFF)
          ? rune
          : _byOfC1[rune];
      if (byte != null && (byte < 0x80 || byte > 0x9F || c1.contains(byte))) {
        out.addByte(byte);
      } else {
        out.add(ascii.encode('&#$rune;'));
      }
    }
    return out.takeBytes();
  }

  /// The byte of each character `0x80`–`0x9F` stands for: the one table
  /// [decodeEpubText] reads them by, turned round.
  static final Map<int, int> _byOfC1 = {
    for (var byte = 0x80; byte <= 0x9F; byte++)
      decodeNoteText([byte]).codeUnitAt(0): byte,
  };
}
