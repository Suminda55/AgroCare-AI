import 'package:flutter_test/flutter_test.dart';

import 'package:agrocare_ai/main.dart';
import 'package:agrocare_ai/services/api_client.dart';

void main() {
  group('Release API configuration', () {
    test('Production HTTPS endpoint is accepted', () {
      final uri = ApiClient.validateApiUrl(
        'https://api.example.test',
        debugMode: false,
      );

      expect(uri.scheme, 'https');
      expect(uri.host, 'api.example.test');
    });

    test('Valid custom HTTPS port is accepted', () {
      final uri = ApiClient.validateApiUrl(
        'https://api.example.test:8443/',
        debugMode: false,
      );

      expect(uri.port, 8443);
    });

    test('Release mode rejects all HTTP endpoints', () {
      for (final value in [
        'http://127.0.0.1:5000',
        'http://api.example.test',
      ]) {
        expect(
          () => ApiClient.validateApiUrl(value, debugMode: false),
          throwsA(isA<ApiException>()),
        );
      }
    });

    test('Debug mode permits loopback HTTP', () {
      final uri = ApiClient.validateApiUrl(
        'http://127.0.0.1:5000',
        debugMode: true,
      );

      expect(uri.host, '127.0.0.1');
      expect(uri.port, 5000);
    });

    test('Debug mode rejects non-loopback HTTP', () {
      for (final value in [
        'http://api.example.test',
        'http://192.0.2.1:5000',
        'http://localhost:5000',
      ]) {
        expect(
          () => ApiClient.validateApiUrl(value, debugMode: true),
          throwsA(isA<ApiException>()),
        );
      }
    });

    test('Malformed and empty API URLs are rejected', () {
      for (final value in [
        '',
        'api.example.test',
        'https://',
        'ftp://api.example.test',
      ]) {
        expect(
          () => ApiClient.validateApiUrl(value, debugMode: false),
          throwsA(isA<ApiException>()),
        );
      }
    });

    test('Embedded URL credentials are rejected', () {
      expect(
        () => ApiClient.validateApiUrl(
          'https://synthetic:password@api.example.test',
          debugMode: false,
        ),
        throwsA(isA<ApiException>()),
      );
    });

    test('Unexpected paths queries and fragments are rejected', () {
      for (final value in [
        'https://api.example.test/api',
        'https://api.example.test?debug=true',
        'https://api.example.test/#section',
      ]) {
        expect(
          () => ApiClient.validateApiUrl(value, debugMode: false),
          throwsA(isA<ApiException>()),
        );
      }
    });

    test('Whitespace and backslashes are rejected', () {
      for (final value in [
        ' https://api.example.test',
        'https://api.example.test ',
        r'https://api.example.test\invalid',
      ]) {
        expect(
          () => ApiClient.validateApiUrl(value, debugMode: false),
          throwsA(isA<ApiException>()),
        );
      }
    });

    test('Invalid API ports are rejected', () {
      for (final value in [
        'https://api.example.test:0',
        'https://api.example.test:65536',
        'https://api.example.test:invalid',
      ]) {
        expect(
          () => ApiClient.validateApiUrl(value, debugMode: false),
          throwsA(isA<ApiException>()),
        );
      }
    });

    test('Debug default client remains available', () {
      final api = ApiClient();

      try {
        expect(api.isAuthenticated, isFalse);
      } finally {
        api.dispose();
      }
    });

    testWidgets('Invalid configuration displays error instead of crashing', (
      tester,
    ) async {
      await tester.pumpWidget(
        const AgroCareApp(apiBaseUrl: 'http://api.example.test'),
      );

      await tester.pumpAndSettle();

      expect(find.text('Configuration required'), findsOneWidget);

      expect(tester.takeException(), isNull);
    });
  });
}
