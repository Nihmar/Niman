// The theme a books' look names: a shipped palette, a custom theme of the
// device's, or the app's own when there is none to wear.
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/core/app_theme.dart';
import 'package:niman/src/core/custom_theme.dart';
import 'package:niman/src/core/theme.dart';
import 'package:niman/src/epub/epub_look.dart';
import 'package:niman/src/epub/epub_look_theme.dart';

import '../fakes/sample_themes.dart';

void main() {
  final custom = sampleCustomTheme();
  Future<CustomTheme?> held(String id) async => id == custom.id ? custom : null;

  test('is none for a look that names none', () async {
    expect(await resolveEpubTheme(const EpubLook(), held), isNull);
  });

  test('is the shipped palette a look names', () async {
    final theme = await resolveEpubTheme(
      EpubLook(theme: AppPalette.gruvbox.id),
      held,
    );
    expect(theme?.id, AppPalette.gruvbox.id);
  });

  test('is the custom theme the device holds', () async {
    final id = CustomAppTheme(custom).id;
    expect((await resolveEpubTheme(EpubLook(theme: id), held))?.id, id);
  });

  test('is none for a custom theme the device no longer holds', () async {
    expect(
      await resolveEpubTheme(const EpubLook(theme: 'custom:gone'), held),
      isNull,
    );
  });
}
