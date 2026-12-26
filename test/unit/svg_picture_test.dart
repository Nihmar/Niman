// SVG pictures: what the drawing library is given, and what comes out of it.

import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/export/pdf_raster_support.dart';
import 'package:niman/src/preview/svg/svg_drawing.dart';
import 'package:niman/src/preview/svg/svg_slices.dart';
import 'package:niman/src/preview/svg/svg_source.dart';
import 'package:path/path.dart' as p;

String _svg(String body, {String root = 'viewBox="0 0 40 20"'}) =>
    '<svg xmlns="http://www.w3.org/2000/svg" '
    'xmlns:xlink="http://www.w3.org/1999/xlink" $root>$body</svg>';

/// The picture of [source] at its own size, unless [fit] says another.
Future<ui.Image> _drawn(String source, [SvgFit? fit]) =>
    drawSvg(utf8.encode(source), fit ?? (own) => own);

/// The colour at [x], [y] of [image], as `rrggbbaa`.
Future<String> _at(ui.Image image, int x, int y) async {
  final data = await image.toByteData(
    format: ui.ImageByteFormat.rawStraightRgba,
  );
  final pixel = data!.getUint32((y * image.width + x) * 4);
  return pixel.toRadixString(16).padLeft(8, '0');
}

/// The pixels of [image].
Future<List<int>> _pixels(ui.Image image) async =>
    (await image.toByteData())!.buffer.asUint8List();

List<String> _slices(String source, {int weight = 1}) =>
    svgSlices(preparedSvgDocument(source), weight: weight);

/// [slices] drawn one over the other, ten times as large.
Future<ui.Image> _stacked(List<String> slices) async {
  final recorder = ui.PictureRecorder();
  final canvas = ui.Canvas(recorder);
  late ui.Image last;
  for (final slice in slices) {
    last = await _drawn(slice, (own) => own * 10);
    canvas.drawImage(last, ui.Offset.zero, ui.Paint());
  }
  return await recorder.endRecording().toImage(last.width, last.height);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  // The strings are markup: a space between two would be text in it.
  // ignore_for_file: missing_whitespace_between_adjacent_strings
  group('a large drawing in slices', () {
    const a = '<rect width="20" height="20" fill="#ff0000"/>';
    const b = '<rect x="5" y="5" width="20" height="10" fill="#0000ff"/>';
    const c = '<circle cx="20" cy="10" r="8" fill="#00ff00"/>';

    Future<void> same(String body, int slices) async {
      final source = _svg(body);
      final cut = _slices(source);
      expect(cut, hasLength(slices), reason: body);
      final stacked = await _pixels(await _stacked(cut));
      final whole = await _pixels(await _drawn(source, (own) => own * 10));
      expect(stacked, hasLength(whole.length));
      var apart = 0;
      for (var i = 0; i < whole.length; i++) {
        apart = math.max(apart, (stacked[i] - whole[i]).abs());
      }
      // What is seen through is rounded once more for every slice.
      expect(apart, lessThanOrEqualTo(2), reason: body);
    }

    test('comes to the same as the whole', () async {
      await same('$a$b$c', 3);
      // Groups inside of groups, with what they hand down.
      await same(
        '<g transform="translate(3 2)" fill="#abcdef">$a'
        '<g stroke="#123456" opacity="1"><path d="M2 2h9v9z"/>$b</g></g>$c',
        4,
      );
      // Definitions, wherever they stand, and a sheet: a slice draws as much
      // as they weigh.
      await same(
        '<style>.x{fill:url(#fade)} .y{fill:#334455}</style>'
        '<g><g><linearGradient id="fade"><stop stop-color="#ff0000"/>'
        '<stop offset="1" stop-color="#0000ff"/></linearGradient></g>$a</g>'
        '<defs><rect id="dot" width="4" height="4"/></defs>'
        '<use xlink:href="#dot" x="30" fill="#ff00ff"/>'
        '${'<rect class="y" x="8" y="8" width="9" height="9"/>' * 4}'
        '<rect class="x" x="4" width="20" height="9"/>',
        2,
      );
      // A colour that is seen through lies on what was drawn before it.
      await same('$a<rect width="9" height="9" fill-opacity="0.5"/>', 2);
    });

    test('leaves whole a group that is one picture', () async {
      await same('$a<g opacity="0.5">$b$c</g>', 2);
      await same('$a<g style="fill:red;opacity:.5">$b$c</g>', 2);
      await same('<style>.o{opacity:.5}</style>$a<g class="o">$b$c</g>', 2);
      await same('<style>#o{opacity:.5}</style>$a<g id="o">$b$c</g>', 1);
      await same(
        '<mask id="m"><rect width="9" height="20" fill="#fff"/></mask>'
        '$a<g mask="url(#m)">$b$c</g>',
        2,
      );
    });

    test('is not cut where a part would be missed', () async {
      // What is drawn is repeated by something else.
      await same('<g id="g">$a$b</g><use xlink:href="#g" x="9"/>', 1);
      // The size is that of all that is drawn.
      expect(_slices(_svg('$a$b', root: '')), hasLength(1));
      // It is small.
      expect(_slices(_svg('$a$b$c'), weight: 3), hasLength(1));
    });
  });

  group('the source', () {
    test('has the light colour of two, and the fallback of a variable', () {
      expect(plainSvgColors('red'), 'red');
      expect(
        plainSvgColors('fill: light-dark(rgb(1, 2, 3), #000); stroke: blue'),
        'fill: rgb(1, 2, 3); stroke: blue',
      );
      expect(plainSvgColors('light-dark(var(--a, #111), #222)'), '#111');
      expect(plainSvgColors('var(--a, light-dark(#111, #222))'), '#111');
      expect(plainSvgColors('var(--a)'), 'var(--a)');
      expect(plainSvgColors('light-dark(#111, '), 'light-dark(#111, ');
    });

    test('has both its sides, or leaves them to the view box', () {
      String sides(String root) =>
          RegExp('<svg[^>]*>').stringMatch(preparedSvg(_svg('', root: root)))!;
      expect(
        sides('width="20" viewBox="0 0 40 20"'),
        allOf(contains('width="20"'), contains('height="10.0"')),
      );
      expect(
        sides('height="1in" viewBox="0 0 40 20"'),
        allOf(contains('height="1in"'), contains('width="2.0in"')),
      );
      expect(
        sides('width="100%" height="50%" viewBox="0 0 40 20"'),
        isNot(contains('%')),
      );
      expect(sides('width="7px" height="9px"'), contains('height="9px"'));
    });

    test('is told by its first tag', () {
      expect(looksLikeSvg(utf8.encode('<svg/>')), isTrue);
      expect(
        looksLikeSvg(
          utf8.encode('\u{FEFF}<?xml version="1.0"?>\n<!-- a --><svg:svg>'),
        ),
        isTrue,
      );
      expect(looksLikeSvg(utf8.encode('about <svg>')), isFalse);
      expect(looksLikeSvg(utf8.encode('')), isFalse);
      expect(() => preparedSvg('<html><svg/></html>'), throwsFormatException);
      expect(() => preparedSvg('no svg'), throwsA(isA<Exception>()));
    });

    test('that repeats itself without end is refused', () {
      final bomb = StringBuffer('<defs><g id="a0"><rect/></g>');
      for (var i = 1; i < 30; i++) {
        bomb.write('<g id="a$i">${'<use xlink:href="#a${i - 1}"/>' * 10}</g>');
      }
      expect(
        () => preparedSvg(_svg('$bomb</defs><use xlink:href="#a29"/>')),
        throwsFormatException,
      );
      final masks = StringBuffer('<defs>');
      for (var i = 0; i < 30; i++) {
        masks.write(
          '<mask id="m$i">${'<rect mask="url(#m${i + 1})"/>' * 10}</mask>',
        );
      }
      expect(() => preparedSvg(_svg('$masks</defs>')), throwsFormatException);
    });
  });

  group('the drawing', () {
    test('takes its colours from a style sheet', () async {
      final image = await _drawn(
        _svg(
          '<style>.a{fill:#E03A3E} #b{fill:light-dark(#0000ff, #fff)}</style> '
          '<rect class="a" width="20" height="20"/> '
          '<rect id="b" x="20" width="20" height="20"/>',
        ),
      );
      expect((image.width, image.height), (40, 20));
      expect(await _at(image, 10, 10), 'e03a3eff');
      expect(await _at(image, 30, 10), '0000ffff');
    });

    test('is transparent where nothing is drawn', () async {
      final image = await _drawn(_svg('<rect width="20" height="20"/>'));
      expect(await _at(image, 10, 10), '000000ff');
      expect(await _at(image, 30, 10), '00000000');
    });

    test('begins where its view box does', () async {
      final image = await _drawn(
        _svg(
          '<rect x="-10" y="-10" width="5" height="5" fill="#00ff00"/>',
          root: 'viewBox="-10 -10 20 20"',
        ),
      );
      expect(await _at(image, 2, 2), '00ff00ff');
    });

    test('is as large as it is wanted, and never past the limit', () async {
      final source = _svg('<rect width="40" height="20"/>');
      Future<(int, int)> size(SvgFit fit) async {
        final image = await _drawn(source, fit);
        return (image.width, image.height);
      }

      expect(await size(svgFitting(400, 400)), (400, 200));
      expect(await size(svgFitting(400, 400, cover: true)), (800, 400));
      expect(await size(svgFitting(10, 400)), (10, 5));
      expect(await size(svgFitting(1000000, 1000000)), (
        maxSvgSide,
        maxSvgSide ~/ 2,
      ));
    });

    test('reads the entities of an old Illustrator', () async {
      final image = await _drawn('''
<?xml version="1.0"?>
<!-- Generator: Adobe Illustrator -->
<!DOCTYPE svg PUBLIC "-//W3C//DTD SVG 1.1//EN" "svg11.dtd" [
  <!ENTITY ns_svg "http://www.w3.org/2000/svg">
]>
<svg xmlns="&ns_svg;" width="10" height="10"><rect width="10" height="10"/></svg>
''');
      expect(await _at(image, 5, 5), '000000ff');
    });

    test('shows the text beside a foreign object, and a nested one', () async {
      // The way draw.io writes a label.
      final image = await _drawn(
        _svg(
          '<switch><foreignObject width="100%" height="100%" '
          'requiredFeatures="http://www.w3.org/TR/SVG11/feature#Extensibility">'
          '<div xmlns="http://www.w3.org/1999/xhtml">no</div></foreignObject> '
          '<rect width="20" height="20" fill="#ff0000"/></switch>',
        ),
      );
      expect(await _at(image, 10, 10), 'ff0000ff');
    });

    test(
      'leaves out what is outside the file, and what it cannot read',
      () async {
        final image = await _drawn(
          _svg(
            '<image width="20" height="20" xlink:href="http://127.0.0.1:9/a.png"/> '
            '<image width="20" height="20" xlink:href="file:///etc/hostname"/> '
            '<image width="20" height="20" '
            'xlink:href="data:image/png;base64,AAAA"/>'
            '<script>alert(1)</script><path d="M 0 zz"/> '
            '<rect x="20" width="20" height="20" fill="#ff0000"/>',
          ),
        );
        expect(await _at(image, 10, 10), '00000000');
        expect(await _at(image, 30, 10), 'ff0000ff');
      },
    );

    test('of a file is the same, and one that is no SVG has none', () async {
      final dir = Directory.systemTemp.createTempSync('niman_svg_');
      addTearDown(() => dir.deleteSync(recursive: true));
      final file = File(p.join(dir.path, 'a.svg'))
        ..writeAsStringSync(_svg('<rect width="40" height="20"/>'));
      expect((await drawSvgFile(file.path, (own) => own)).width, 40);
      for (final wrong in ['', 'not an svg', '<svg', _svg('', root: '')]) {
        file.writeAsStringSync(wrong);
        await expectLater(
          drawSvgFile(file.path, (own) => own),
          throwsA(anything),
          reason: wrong,
        );
      }
    });

    test('of a printed note is as wide as the page needs', () async {
      final image = await decodePicture(
        utf8.encode(_svg('<rect width="40" height="20"/>')),
        600,
      );
      expect((image.width, image.height), (600, 300));
    });
  });
}
