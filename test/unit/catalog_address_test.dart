import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/opds/catalog/catalog_address.dart';

void main() {
  String read(String typed) => CatalogAddress.parse(typed).uri.toString();

  CatalogAddressProblem? problem(String typed) {
    try {
      CatalogAddress.parse(typed);
      return null;
    } on CatalogAddressException catch (e) {
      return e.problem;
    }
  }

  group('a scheme is kept, and none means https', () {
    test('the address as typed', () {
      expect(
        read('https://books.example.org/opds'),
        'https://books.example.org/opds',
      );
      expect(
        read('http://nas.home:25600/opds/v1.2/catalog'),
        'http://nas.home:25600/opds/v1.2/catalog',
      );
    });

    test('a bare host gets https, never http', () {
      expect(read('books.example.org'), 'https://books.example.org');
      expect(read('books.example.org/opds'), 'https://books.example.org/opds');
      expect(CatalogAddress.parse('nas.home/opds').isPlain, isFalse);
    });

    test('a host with a port is not taken for a scheme', () {
      expect(read('nas:8080/opds'), 'https://nas:8080/opds');
      expect(read('localhost:25600'), 'https://localhost:25600');
      expect(read('192.168.1.5:8083/opds'), 'https://192.168.1.5:8083/opds');
    });

    test('http is flagged, https is not', () {
      expect(CatalogAddress.parse('http://nas/opds').isPlain, isTrue);
      expect(CatalogAddress.parse('HTTP://nas/opds').isPlain, isTrue);
      expect(CatalogAddress.parse('https://nas/opds').isPlain, isFalse);
    });
  });

  group('what is made of the rest', () {
    test('spaces around it go', () {
      expect(read('  https://a.example/opds \n'), 'https://a.example/opds');
    });

    test('scheme and host are lowercased, path and query kept', () {
      expect(
        read('HTTPS://Books.Example.ORG/OPDS/Key-AbC?x=Y'),
        'https://books.example.org/OPDS/Key-AbC?x=Y',
      );
    });

    test('the fragment goes', () {
      expect(read('https://a.example/opds#top'), 'https://a.example/opds');
    });

    test('IPv6 hosts are addresses too', () {
      expect(read('http://[::1]:8080/opds'), 'http://[::1]:8080/opds');
    });
  });

  group('what is refused, and why', () {
    test('nothing', () {
      expect(problem(''), CatalogAddressProblem.empty);
      expect(problem('   '), CatalogAddressProblem.empty);
    });

    test('other schemes', () {
      expect(
        problem('ftp://host/opds'),
        CatalogAddressProblem.unsupportedScheme,
      );
      expect(
        problem('file:///etc/passwd'),
        CatalogAddressProblem.unsupportedScheme,
      );
      expect(problem('opds://host/'), CatalogAddressProblem.unsupportedScheme);
    });

    test('an account inside the address', () {
      expect(
        problem('https://me:secret@host/opds'),
        CatalogAddressProblem.hasCredentials,
      );
      expect(problem('me@host/opds'), CatalogAddressProblem.hasCredentials);
    });

    test('what is no web address', () {
      expect(problem('https://'), CatalogAddressProblem.invalid);
      expect(problem('two words'), CatalogAddressProblem.invalid);
      expect(problem('host:notaport/x'), CatalogAddressProblem.invalid);
      expect(problem('https://host:99999/x'), CatalogAddressProblem.invalid);
    });
  });

  test('a description names the host and not the path', () {
    final address = CatalogAddress.parse('https://h.example/opds/secret-key');
    expect('$address', isNot(contains('secret-key')));
  });
}
