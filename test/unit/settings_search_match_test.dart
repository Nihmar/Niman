// How the settings search reads what is typed: whole words from their start,
// whatever the case and the accents, and in what order it lists the answers.
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/ui/settings_search_match.dart';
import 'package:niman/src/ui/settings_searchable.dart';

final class _Item implements SettingsSearchable {
  const new(
    this.title, {
    this.areaTitle = '',
    this.keywords = '',
    this.isArea = false,
  });

  @override
  final String title;
  @override
  final String areaTitle;
  @override
  final String keywords;
  @override
  final bool isArea;
}

void main() {
  List<String> found(List<_Item> items, String query) => [
    for (final item in matchSettings(items, query)) item.title,
  ];

  test('case and accents do not count, typed or listed', () {
    const items = [_Item('Propriétés'), _Item('Ordner')];
    for (final query in ['proprietes', 'PROPRIÉTÉS', 'propriétés']) {
      expect(found(items, query), ['Propriétés'], reason: query);
    }
  });

  test('a short word is found only at the start of a word', () {
    const items = [
      _Item('Cestino e cronologia'),
      _Item('Esporta il log'),
      _Item('L’ora'),
    ];
    expect(found(items, 'log'), ['Esporta il log']);
    expect(found(items, 'ora'), ['L’ora']);
    expect(found(items, "l'ora"), ['L’ora']);
    expect(found(items, 'logi'), ['Cestino e cronologia']);
  });

  test('a writing without spaces is found anywhere', () {
    const items = [_Item('全屏时间'), _Item('文字サイズ')];
    expect(found(items, '时间'), ['全屏时间']);
    expect(found(items, 'サイズ'), ['文字サイズ']);
  });

  test('every word has to be found, each where it is', () {
    const items = [
      _Item('Folder', areaTitle: 'Journal', keywords: 'path'),
      _Item('Folder', areaTitle: 'Export'),
    ];
    expect(matchSettings(items, 'journal path fold'), [items.first]);
    expect(matchSettings(items, '  '), isEmpty);
  });

  test('the area named so first, then titles, keywords and area names', () {
    const items = [
      _Item('In the area', areaTitle: 'Themes'),
      _Item('By a keyword', keywords: 'dark, theme'),
      _Item('An area by a keyword', keywords: 'theme', isArea: true),
      _Item('Subthemes'),
      _Item('The theme'),
      _Item('Themes', areaTitle: 'Themes', isArea: true),
    ];
    expect(found(items, 'theme'), [
      'Themes',
      'The theme',
      'Subthemes',
      'An area by a keyword',
      'By a keyword',
      'In the area',
    ]);
  });

  test('the reason is the phrase that was found, when the title does not '
      'say', () {
    const item = _Item('Themes', keywords: 'dark, dark theme, night');
    expect(settingsMatchReason(item, 'them'), isNull);
    expect(settingsMatchReason(item, 'NIGHT'), 'night');
    expect(settingsMatchReason(item, 'dark'), 'dark');
    expect(
      settingsMatchReason(
        const _Item('Temi', keywords: 'notte, tema scuro'),
        'tema scuro',
      ),
      'tema scuro',
    );
    expect(
      settingsMatchReason(const _Item('Row', areaTitle: 'Themes'), 'themes'),
      isNull,
    );
  });
}
