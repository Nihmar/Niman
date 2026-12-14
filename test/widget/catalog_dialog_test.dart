// #1520: the Add catalog dialog — Try says what it found for each answer, a
// self-signed certificate goes through the sync's trust flow, `http://` is
// warned about and never refused, and Add keeps what was found.
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/opds/catalog/catalog.dart';
import 'package:niman/src/opds/catalog/catalog_access.dart';
import 'package:niman/src/opds/catalog/catalog_address.dart';
import 'package:niman/src/opds/catalog/catalog_probe_result.dart';
import 'package:niman/src/opds/catalog/public_catalog.dart';
import 'package:niman/src/opds/opds_credentials.dart';
import 'package:niman/src/ui/shelf/catalog_dialog.dart';
import 'package:niman/src/ui/shelf/catalog_dialog_result.dart';
import 'package:niman/src/ui/shelf/catalog_probe_fn.dart';
import 'package:niman/src/ui/shelf/public_catalogs.dart';
import 'package:niman/src/ui/strings.dart';

import '../fakes/fake_catalog_probe.dart';

void main() {
  late FakeCatalogProbe probe;
  CatalogDialogResult? result;
  var closed = false;

  setUp(() {
    probe = FakeCatalogProbe();
    result = null;
    closed = false;
  });

  Future<void> show(
    WidgetTester tester, {
    Catalog? edit,
    CatalogAccess? access,
    Size size = const Size(900, 900),
    double textScale = 1,
    List<Catalog> existing = const [],
    CatalogProbeFn? probeFn,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(textScale)),
          child: child!,
        ),
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              key: const Key('open'),
              onPressed: () async {
                result = await showDialog<CatalogDialogResult>(
                  context: context,
                  builder: (_) => CatalogDialog(
                    probe: probeFn ?? probe.call,
                    edit: edit,
                    access: access,
                    existing: existing,
                  ),
                );
                closed = true;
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

  Future<void> type(WidgetTester tester, String key, String text) async {
    await tester.enterText(find.byKey(Key(key)), text);
    await tester.pump();
  }

  Future<void> tryIt(WidgetTester tester) async {
    await tester.tap(find.byKey(const Key('catalog-try')));
    await tester.pumpAndSettle();
  }

  group('Try says what it found', () {
    testWidgets('an open catalog: its title becomes the name', (tester) async {
      await show(tester);
      await type(tester, 'catalog-address', 'books.home/opds');
      await tryIt(tester);

      expect(find.text(AppStrings.catalogFound('calibre-web')), findsOneWidget);
      expect(probe.tries.single.typed, 'books.home/opds');
      final name = tester.widget<TextField>(
        find.byKey(const Key('catalog-name')),
      );
      expect(name.controller!.text, 'calibre-web');
    });

    testWidgets("a name typed is not taken over by the feed's", (tester) async {
      await show(tester);
      await type(tester, 'catalog-address', 'https://b.test/opds');
      await type(tester, 'catalog-name', 'Home');
      await tryIt(tester);
      final name = tester.widget<TextField>(
        find.byKey(const Key('catalog-name')),
      );
      expect(name.controller!.text, 'Home');
    });

    testWidgets('a catalog that asks for an account says so', (tester) async {
      probe.answer = (address, user, password, trusted) => CatalogFound(
        address: address,
        title: 'calibre-web',
        credentialsNeeded: true,
        searchable: false,
        user: user,
      );
      await show(tester);
      await type(tester, 'catalog-address', 'https://b.test/opds');
      await type(tester, 'catalog-user', 'reader');
      await type(tester, 'catalog-password', 'secret');
      await tryIt(tester);

      expect(
        find.text(AppStrings.catalogFoundAccount('calibre-web')),
        findsOneWidget,
      );
      expect(probe.tries.single.user, 'reader');
      expect(probe.tries.single.password, 'secret');
    });

    testWidgets('a catalog that asks for an account names itself', (
      tester,
    ) async {
      probe.answer = (address, user, password, trusted) =>
          CatalogNeedsCredentials(address: address, title: 'Komga');
      await show(tester);
      await type(tester, 'catalog-address', 'https://b.test/opds');
      await tryIt(tester);

      final name = tester.widget<TextField>(
        find.byKey(const Key('catalog-name')),
      );
      expect(name.controller!.text, 'Komga');
      expect(find.text(AppStrings.catalogNeedsCredentials), findsOneWidget);
    });

    testWidgets('a name the user typed is kept', (tester) async {
      probe.answer = (address, user, password, trusted) =>
          CatalogNeedsCredentials(address: address, title: 'Komga');
      await show(tester);
      await type(tester, 'catalog-address', 'https://b.test/opds');
      await type(tester, 'catalog-name', 'Mine');
      await tryIt(tester);

      final name = tester.widget<TextField>(
        find.byKey(const Key('catalog-name')),
      );
      expect(name.controller!.text, 'Mine');
    });

    final cases =
        <(String, CatalogProbeResult Function(CatalogAddress), String)>[
          (
            'asks for credentials',
            (a) => CatalogNeedsCredentials(address: a),
            AppStrings.catalogNeedsCredentials,
          ),
          (
            'refuses them',
            (a) => CatalogCredentialsRefused(address: a),
            AppStrings.catalogCredentialsRefused,
          ),
          (
            'answers with something else',
            (a) => CatalogNotOpds(address: a, detail: 'a web page'),
            AppStrings.catalogNotOpds,
          ),
          (
            'is not found',
            (a) => CatalogNotFound(address: a),
            AppStrings.catalogNotFound,
          ),
          (
            'is out of reach',
            (a) => CatalogUnreachable(address: a, detail: 'timeout'),
            AppStrings.catalogUnreachable,
          ),
        ];
    for (final (name, make, message) in cases) {
      testWidgets('a catalog that $name', (tester) async {
        probe.answer = (address, user, password, trusted) => make(address);
        await show(tester);
        await type(tester, 'catalog-address', 'https://b.test/opds');
        await tryIt(tester);
        expect(find.text(message), findsOneWidget);
      });
    }

    testWidgets('an address that is none says why', (tester) async {
      await show(tester);
      await type(tester, 'catalog-address', 'ftp://b.test/opds');
      await tryIt(tester);
      expect(find.text(AppStrings.catalogAddressScheme), findsOneWidget);

      await type(tester, 'catalog-address', 'https://me:pw@b.test/opds');
      await tryIt(tester);
      expect(find.text(AppStrings.catalogAddressCredentials), findsOneWidget);

      await type(tester, 'catalog-address', '');
      await tryIt(tester);
      expect(find.text(AppStrings.catalogAddressEmpty), findsOneWidget);
    });
  });

  group('http://', () {
    testWidgets('is warned about as it is typed, and never refused', (
      tester,
    ) async {
      await show(tester);
      expect(find.byKey(const Key('catalog-plain-warning')), findsNothing);

      await type(tester, 'catalog-address', 'http://nas.home/opds');
      expect(find.byKey(const Key('catalog-plain-warning')), findsOneWidget);
      expect(find.text(AppStrings.catalogPlainWarning), findsOneWidget);

      await tester.tap(find.byKey(const Key('catalog-submit')));
      await tester.pumpAndSettle();
      expect(result?.found?.address.uri.scheme, 'http');
      expect(closed, isTrue);
    });

    testWidgets('https and a bare host carry no warning', (tester) async {
      await show(tester);
      await type(tester, 'catalog-address', 'https://nas.home/opds');
      expect(find.byKey(const Key('catalog-plain-warning')), findsNothing);
      await type(tester, 'catalog-address', 'nas.home/opds');
      expect(find.byKey(const Key('catalog-plain-warning')), findsNothing);
    });
  });

  group('a certificate the device cannot verify', () {
    CatalogProbeResult untrusted(CatalogAddress a, String? trusted) =>
        trusted == 'AB:CD'
        ? CatalogFound(
            address: a,
            title: 'calibre-web',
            credentialsNeeded: false,
            searchable: false,
            trustedFingerprint: trusted,
          )
        : CatalogUntrustedCertificate(
            address: a,
            host: 'nas.home',
            fingerprint: 'AB:CD',
          );

    testWidgets("is offered with the sync's fingerprint and wording", (
      tester,
    ) async {
      probe.answer = (a, user, password, trusted) => untrusted(a, trusted);
      await show(tester);
      await type(tester, 'catalog-address', 'https://nas.home/opds');
      await tryIt(tester);

      expect(find.text(AppStrings.syncTestCertificate), findsOneWidget);
      expect(find.text(AppStrings.syncTestCertificateHint), findsOneWidget);
      expect(find.byKey(const Key('catalog-fingerprint')), findsOneWidget);
      expect(find.text('AB:CD'), findsOneWidget);

      await tester.tap(find.byKey(const Key('catalog-trust-certificate')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('sync-trust-dialog')), findsOneWidget);
      expect(find.textContaining('AB:CD'), findsWidgets);

      await tester.tap(find.byKey(const Key('sync-trust-confirm')));
      await tester.pumpAndSettle();
      // Tried again, trusting that certificate.
      expect(probe.tries.last.trusted, 'AB:CD');
      expect(find.text(AppStrings.catalogFound('calibre-web')), findsOneWidget);

      await tester.tap(find.byKey(const Key('catalog-submit')));
      await tester.pumpAndSettle();
      expect(result?.trustedFingerprint, 'AB:CD');
    });

    testWidgets('declined, it stays untrusted', (tester) async {
      probe.answer = (a, user, password, trusted) => untrusted(a, trusted);
      await show(tester);
      await type(tester, 'catalog-address', 'https://nas.home/opds');
      await tryIt(tester);
      await tester.tap(find.byKey(const Key('catalog-trust-certificate')));
      await tester.pumpAndSettle();
      await tester.tap(find.text(AppStrings.actionCancel).last);
      await tester.pumpAndSettle();
      expect(probe.tries, hasLength(1));
      expect(find.text(AppStrings.syncTestCertificate), findsOneWidget);
    });
  });

  group('Add', () {
    testWidgets('tries the address first, and keeps what it found', (
      tester,
    ) async {
      await show(tester);
      await type(tester, 'catalog-address', 'https://b.test/opds');
      await type(tester, 'catalog-user', 'reader');
      await type(tester, 'catalog-password', 'secret');
      await tester.tap(find.byKey(const Key('catalog-submit')));
      await tester.pumpAndSettle();

      expect(probe.tries, hasLength(1));
      expect(result?.found?.title, 'calibre-web');
      expect(result?.name, 'calibre-web', reason: "the feed's own title");
      expect(result?.user, 'reader');
      expect(result?.password, 'secret');
    });

    testWidgets('a user with the password left empty is an account', (
      tester,
    ) async {
      await show(tester);
      await type(tester, 'catalog-address', 'https://b.test/opds');
      await type(tester, 'catalog-user', 'me@example.org');
      await tester.tap(find.byKey(const Key('catalog-submit')));
      await tester.pumpAndSettle();

      expect(probe.tries.single.password, '');
      expect(result?.user, 'me@example.org');
      expect(result?.password, '');
    });

    testWidgets('no user and no password is no account', (tester) async {
      await show(tester);
      await type(tester, 'catalog-address', 'https://b.test/opds');
      await tester.tap(find.byKey(const Key('catalog-submit')));
      await tester.pumpAndSettle();

      expect(probe.tries.single.password, isNull);
      expect(result?.password, isNull);
    });

    testWidgets('an empty password the catalog refuses is said so', (
      tester,
    ) async {
      probe.answer = (a, user, password, trusted) =>
          CatalogCredentialsRefused(address: a, user: user);
      await show(tester);
      await type(tester, 'catalog-address', 'https://b.test/opds');
      await type(tester, 'catalog-user', 'me@example.org');
      await tester.tap(find.byKey(const Key('catalog-submit')));
      await tester.pumpAndSettle();

      expect(closed, isFalse);
      expect(find.text(AppStrings.catalogCredentialsRefused), findsOneWidget);
    });

    testWidgets('does not try again what Try already found', (tester) async {
      await show(tester);
      await type(tester, 'catalog-address', 'https://b.test/opds');
      await tryIt(tester);
      await tester.tap(find.byKey(const Key('catalog-submit')));
      await tester.pumpAndSettle();
      expect(probe.tries, hasLength(1));
      expect(result, isNotNull);
    });

    testWidgets('tries again once a field changed after Try', (tester) async {
      await show(tester);
      await type(tester, 'catalog-address', 'https://b.test/opds');
      await tryIt(tester);
      await type(tester, 'catalog-user', 'someone');
      await tester.tap(find.byKey(const Key('catalog-submit')));
      await tester.pumpAndSettle();
      expect(probe.tries, hasLength(2));
      expect(probe.tries.last.user, 'someone');
    });

    testWidgets('keeps the dialog open on what was not found', (tester) async {
      probe.answer = (a, user, password, trusted) =>
          CatalogNotFound(address: a);
      await show(tester);
      await type(tester, 'catalog-address', 'https://b.test/opds');
      await tester.tap(find.byKey(const Key('catalog-submit')));
      await tester.pumpAndSettle();
      expect(closed, isFalse);
      expect(find.text(AppStrings.catalogNotFound), findsOneWidget);
    });

    testWidgets('Cancel leaves nothing', (tester) async {
      await show(tester);
      await tester.tap(find.byKey(const Key('catalog-cancel')));
      await tester.pumpAndSettle();
      expect(closed, isTrue);
      expect(result, isNull);
    });
  });

  group('Edit', () {
    const catalog = Catalog(
      id: 'c1',
      name: 'Home',
      url: 'https://books.test/opds',
      user: 'reader',
    );

    testWidgets('starts from the catalog, and keeps the password it holds', (
      tester,
    ) async {
      await show(
        tester,
        edit: catalog,
        access: const CatalogAccess(
          credentials: OpdsCredentials(username: 'reader', password: 'kept'),
        ),
      );
      expect(find.text(AppStrings.catalogEditTitle), findsOneWidget);
      expect(find.text('https://books.test/opds'), findsOneWidget);
      expect(find.text(AppStrings.syncPasswordKeepHint), findsOneWidget);

      // Trying with no password typed uses the one the device keeps.
      await tryIt(tester);
      expect(probe.tries.single.password, 'kept');

      await type(tester, 'catalog-name', 'Mine');
      await tester.tap(find.byKey(const Key('catalog-submit')));
      await tester.pumpAndSettle();
      expect(result?.found, isNull, reason: 'an edit is not an addition');
      expect(result?.name, 'Mine');
      expect(result?.password, isNull, reason: 'blank keeps the old one');
    });

    testWidgets('a user changed with the box empty is an empty password, '
        'not the old password', (tester) async {
      await show(
        tester,
        edit: catalog,
        access: const CatalogAccess(
          credentials: OpdsCredentials(username: 'reader', password: 'kept'),
        ),
      );
      await type(tester, 'catalog-user', 'other');
      await tryIt(tester);
      expect(probe.tries.single.password, '');

      await tester.tap(find.byKey(const Key('catalog-submit')));
      await tester.pumpAndSettle();
      expect(result?.user, 'other');
      expect(result?.password, '');
    });

    testWidgets('the user cleared keeps no password', (tester) async {
      await show(
        tester,
        edit: catalog,
        access: const CatalogAccess(
          credentials: OpdsCredentials(username: 'reader', password: 'kept'),
        ),
      );
      await type(tester, 'catalog-user', '');
      await tester.tap(find.byKey(const Key('catalog-submit')));
      await tester.pumpAndSettle();
      expect(result?.user, '');
      expect(result?.password, isNull);
    });

    testWidgets('does not lend the password to another address', (
      tester,
    ) async {
      await show(
        tester,
        edit: catalog,
        access: const CatalogAccess(
          credentials: OpdsCredentials(username: 'reader', password: 'kept'),
          trustedFingerprint: 'AB:CD',
        ),
      );
      await type(tester, 'catalog-address', 'https://elsewhere.test/opds');
      await tryIt(tester);
      expect(probe.tries.single.password, isNull);
      expect(probe.tries.single.trusted, isNull);
    });

    testWidgets('refuses a save with no address', (tester) async {
      await show(tester, edit: catalog);
      await type(tester, 'catalog-address', '');
      await tester.tap(find.byKey(const Key('catalog-submit')));
      await tester.pumpAndSettle();
      expect(closed, isFalse);
      expect(find.text(AppStrings.catalogAddressEmpty), findsOneWidget);
    });
  });

  group('Public catalogs', () {
    final gutenberg = publicCatalogs.firstWhere((c) => c.id == 'gutenberg');
    final textos = publicCatalogs.firstWhere((c) => c.id == 'textos');

    Finder addButton(PublicCatalog c) =>
        find.byKey(Key('catalog-public-add-${c.id}'));

    Future<void> scrollToList(WidgetTester tester) async {
      await tester.ensureVisible(find.byKey(const Key('catalog-public')));
      await tester.pump();
    }

    testWidgets('are offered below the fields, with what each holds', (
      tester,
    ) async {
      await show(tester);
      await scrollToList(tester);
      expect(find.text(AppStrings.catalogPublicTitle), findsOneWidget);
      for (final catalog in publicCatalogs) {
        expect(addButton(catalog), findsOneWidget);
        expect(find.textContaining(catalog.name), findsWidgets);
        expect(find.text(catalog.about()), findsOneWidget);
      }
      // The language of the books, in itself.
      expect(find.textContaining('Espa\u00f1ol'), findsOneWidget);
    });

    testWidgets('are not offered when editing', (tester) async {
      await show(
        tester,
        edit: const Catalog(id: 'c1', name: 'Home', url: 'https://a.test/o'),
      );
      expect(find.byKey(const Key('catalog-public')), findsNothing);
    });

    testWidgets('one tap tries the address and adds what it found', (
      tester,
    ) async {
      await show(tester);
      await scrollToList(tester);
      await tester.tap(addButton(textos));
      await tester.pumpAndSettle();

      expect(probe.tries.single.typed, textos.address);
      expect(probe.tries.single.user, isEmpty);
      expect(probe.tries.single.password, isNull);
      expect(closed, isTrue);
      expect(result?.name, textos.name);
      expect(result?.address, textos.address);
      expect(result?.user, isEmpty);
      expect(result?.found?.address.uri.toString(), textos.address);
    });

    testWidgets(
      'is kept at the address the list gives, not where the probe went',
      (tester) async {
        probe.answer = (a, user, password, trusted) => CatalogFound(
          address: CatalogAddress.parse('https://www.textos.info/v2/catalogo'),
          title: 'textos.info',
          credentialsNeeded: false,
          searchable: true,
        );
        await show(tester);
        await scrollToList(tester);
        await tester.tap(addButton(textos));
        await tester.pumpAndSettle();

        expect(result?.found?.address.uri.toString(), textos.address);
        expect(result?.found?.title, 'textos.info');
        // So the library's catalog is this one, and its row says so.
        final kept = Catalog(
          id: 'c1',
          name: 'textos.info',
          url: result!.found!.address.uri.toString(),
        );
        expect(textos.isIn(kept), isTrue);
      },
    );

    testWidgets('show that one is being tried, and hold the others back', (
      tester,
    ) async {
      final held = Completer<CatalogProbeResult>();
      var answered = false;
      Future<CatalogProbeResult> slow(
        String typed, {
        String user = '',
        String? password,
        String? trustedFingerprint,
      }) {
        answered = true;
        return held.future;
      }

      await show(tester, probeFn: slow);
      await scrollToList(tester);
      await tester.tap(addButton(textos));
      await tester.pump();

      expect(answered, isTrue);
      expect(
        find.byKey(const Key('catalog-public-trying-textos')),
        findsOneWidget,
      );
      expect(
        tester.widget<OutlinedButton>(addButton(gutenberg)).onPressed,
        isNull,
      );
      held.complete(
        CatalogFound(
          address: CatalogAddress.parse(textos.address),
          title: 'textos.info',
          credentialsNeeded: false,
          searchable: true,
        ),
      );
      await tester.pumpAndSettle();
      expect(closed, isTrue);
    });

    testWidgets('a failure is said in the dialog, which stays open', (
      tester,
    ) async {
      probe.answer = (a, user, password, trusted) =>
          CatalogUnreachable(address: a, detail: 'no answer');
      await show(tester);
      await scrollToList(tester);
      await tester.tap(addButton(gutenberg));
      await tester.pumpAndSettle();

      expect(closed, isFalse);
      expect(find.text(AppStrings.catalogUnreachable), findsOneWidget);
      expect(
        find.byKey(Key('catalog-public-trying-${gutenberg.id}')),
        findsNothing,
      );
      // And it can be tried again.
      expect(
        tester.widget<OutlinedButton>(addButton(gutenberg)).onPressed,
        isNotNull,
      );
    });

    testWidgets('one the library has says so, in its place, disabled', (
      tester,
    ) async {
      await show(
        tester,
        existing: [
          Catalog(
            id: 'c1',
            name: 'My Gutenberg',
            url: CatalogAddress.parse(gutenberg.address).uri.toString(),
          ),
        ],
      );
      await scrollToList(tester);
      expect(addButton(gutenberg), findsNothing);
      expect(
        find.byKey(Key('catalog-public-added-${gutenberg.id}')),
        findsOneWidget,
      );
      expect(find.text(AppStrings.catalogPublicAdded), findsOneWidget);
      expect(addButton(textos), findsOneWidget);
    });

    testWidgets('fit on the narrowest phone, with large text, and scroll', (
      tester,
    ) async {
      await show(tester, size: const Size(320, 640), textScale: 2);
      await scrollToList(tester);
      expect(tester.takeException(), isNull);
      expect(addButton(publicCatalogs.last), findsOneWidget);
      await tester.ensureVisible(addButton(publicCatalogs.last));
      await tester.pump();
      expect(tester.takeException(), isNull);
    });
  });

  group('on the narrowest phone, with large text', () {
    testWidgets('nothing overflows, with an answer under the address', (
      tester,
    ) async {
      probe.answer = (a, user, password, trusted) =>
          CatalogUntrustedCertificate(
            address: a,
            host: 'a-rather-long-host-name.example.org',
            fingerprint:
                'AB:CD:EF:01:23:45:67:89:AB:CD:EF:01:23:45:67:89:AB:CD:EF:01',
          );
      await show(tester, size: const Size(320, 640), textScale: 2);
      await type(tester, 'catalog-address', 'http://nas.home/opds');
      await tryIt(tester);
      expect(tester.takeException(), isNull);
      expect(
        find.byKey(const Key('catalog-trust-certificate')),
        findsOneWidget,
      );
      expect(find.byKey(const Key('catalog-plain-warning')), findsOneWidget);
    });
  });
}
