// The dialog that asks for a catalog's password (#1520): an empty answer is
// a password, for a catalog that asks for the account with it left blank.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/opds/catalog/catalog.dart';
import 'package:niman/src/opds/catalog/catalog_probe_result.dart';
import 'package:niman/src/ui/shelf/catalog_password_dialog.dart';
import 'package:niman/src/ui/strings.dart';

import '../fakes/fake_catalog_probe.dart';

void main() {
  late FakeCatalogProbe probe;
  Object? answer = 'unset';

  const catalog = Catalog(
    id: 'c1',
    name: 'Ebooks',
    url: 'https://books.test/opds',
    user: 'me@example.org',
  );

  setUp(() {
    probe = FakeCatalogProbe();
    answer = 'unset';
  });

  Future<void> show(WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              key: const Key('open'),
              onPressed: () async {
                answer = await showDialog<String>(
                  context: context,
                  builder: (_) => CatalogPasswordDialog(
                    probe: probe.call,
                    catalog: catalog,
                  ),
                );
              },
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.byKey(const Key('open')));
    await tester.pumpAndSettle();
  }

  testWidgets('an empty answer is tried, and kept when the catalog takes it', (
    tester,
  ) async {
    await show(tester);
    await tester.tap(find.byKey(const Key('catalog-password-ok')));
    await tester.pumpAndSettle();

    expect(probe.tries.single.user, 'me@example.org');
    expect(probe.tries.single.password, '');
    expect(answer, '');
  });

  testWidgets('an empty answer the catalog refuses is said so', (tester) async {
    probe.answer = (a, user, password, trusted) =>
        CatalogCredentialsRefused(address: a, user: user);
    await show(tester);
    await tester.tap(find.byKey(const Key('catalog-password-ok')));
    await tester.pumpAndSettle();

    expect(answer, 'unset', reason: 'the dialog is still open');
    expect(find.text(AppStrings.catalogCredentialsRefused), findsOneWidget);
  });

  testWidgets('a password typed is what is kept', (tester) async {
    await show(tester);
    await tester.enterText(
      find.byKey(const Key('catalog-password-field')),
      'secret',
    );
    await tester.tap(find.byKey(const Key('catalog-password-ok')));
    await tester.pumpAndSettle();

    expect(probe.tries.single.password, 'secret');
    expect(answer, 'secret');
  });

  testWidgets('Cancel keeps nothing', (tester) async {
    await show(tester);
    await tester.tap(find.byKey(const Key('catalog-password-cancel')));
    await tester.pumpAndSettle();

    expect(answer, isNull);
    expect(probe.tries, isEmpty);
  });
}
