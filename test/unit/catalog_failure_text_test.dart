// What a failure of a catalog says (#1521): in words, never the address or an
// exception, and a book that did not come says what a page that did not load
// does not.
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/opds/catalog/catalog_probe_result.dart';
import 'package:niman/src/opds/opds_failure.dart';
import 'package:niman/src/ui/shelf/catalog_probe_text.dart';
import 'package:niman/src/ui/strings.dart';

void main() {
  group('a page of a catalog', () {
    test('a full disk and a folder that cannot be written are two words', () {
      expect(
        catalogFailureText(const OpdsStorageFailure('full', diskFull: true))
            .message,
        AppStrings.catalogStorageFull,
      );
      expect(
        catalogFailureText(const OpdsStorageFailure('locked')).message,
        AppStrings.catalogStorageFailed,
      );
    });

    test(
      'a catalog that signs in some other way is not asked for a password',
      () {
        final text = catalogFailureText(
          const OpdsAuthFailure('a', unsupportedSignIn: true),
        );
        expect(text.message, AppStrings.catalogNotOpds);
        expect(text.detail, CatalogNotOpds.unsupportedSignIn);
      },
    );

    test('every failure has a message of its own kind', () {
      final messages = {
        for (final failure in const <OpdsFailure>[
          OpdsAuthFailure('a'),
          OpdsAuthFailure('a', credentialsSent: true),
          OpdsCertificateFailure('c', host: 'h'),
          OpdsNotFound('n'),
          OpdsNetworkFailure('n'),
          OpdsProtocolFailure('p'),
          OpdsStorageFailure('s'),
        ])
          catalogFailureText(failure).message,
      };
      expect(messages, hasLength(7));
      for (final message in messages) {
        expect(message, isNotEmpty);
      }
    });
  });

  group('a book', () {
    test('that was not a book says so, not that the catalog is none', () {
      expect(
        downloadFailureReason(const OpdsProtocolFailure('web page')),
        AppStrings.catalogDownloadNotBook,
      );
      expect(
        downloadFailureReason(const OpdsParseFailure('x')),
        AppStrings.catalogDownloadNotBook,
      );
    });

    test("that did not come for another reason says the page's", () {
      expect(
        downloadFailureReason(const OpdsNotFound('gone')),
        AppStrings.catalogNotFound,
      );
      expect(
        downloadFailureReason(const OpdsStorageFailure('f', diskFull: true)),
        AppStrings.catalogStorageFull,
      );
    });

    test('never carries an address or an exception', () {
      const failures = <OpdsFailure>[
        OpdsNetworkFailure('GET books.example.org: no answer in 30 s'),
        OpdsAuthFailure('books.example.org said 401'),
        OpdsProtocolFailure('https://books.example.org/get/1'),
      ];
      for (final failure in failures) {
        final reason = downloadFailureReason(failure);
        expect(reason, isNot(contains('example.org')));
        expect(reason, isNot(contains('Exception')));
      }
    });
  });
}
