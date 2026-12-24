import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:agrocare_ai/services/api_client.dart';

void main() {
  test(
    'Delayed dashboard response cannot restore logged-out session',
    () async {
      final started = Completer<void>();
      final release = Completer<void>();

      final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);

      final api = ApiClient(baseUrl: 'http://127.0.0.1:${server.port}');

      var statisticsRequests = 0;

      addTearDown(() async {
        if (!release.isCompleted) release.complete();
        api.dispose();
        await server.close(force: true);
      });

      server.listen((request) async {
        await request.drain<void>();

        final response = request.response;
        response.headers.contentType = ContentType.json;

        Map<String, dynamic> result = {'success': true};

        switch (request.uri.path) {
          case '/api/login':
            response.cookies.add(
              Cookie('session', 'synthetic-session')
                ..httpOnly = true
                ..path = '/',
            );

          case '/api/profile':
            result['user'] = {
              'user_id': 1,
              'full_name': 'Test Farmer',
              'email': 'fixture@example.test',
            };

          case '/api/scans/statistics':
            statisticsRequests++;

            if (statisticsRequests == 2) {
              started.complete();
              await release.future;

              response.cookies.add(
                Cookie('session', 'stale-session')
                  ..httpOnly = true
                  ..path = '/',
              );
            }

            result['statistics'] = {
              'total_scans': 1,
              'healthy_predictions': 1,
              'disease_predictions': 0,
              'unclassified_scans': 0,
              'average_confidence': 95.0,
              'confidence_sample_count': 1,
              'daily_activity': List.generate(
                7,
                (index) => {
                  'date': '2026-12-${17 + index}',
                  'count': index == 6 ? 1 : 0,
                },
              ),
            };

          case '/api/logout':
            result = {'success': true};

          default:
            response.statusCode = 404;
            result = {'success': false};
        }

        response.write(jsonEncode(result));
        await response.close();
      });

      await api.login(
        email: 'fixture@example.test',
        password: 'synthetic-test-password',
      );

      final statistics = await api.getStatistics();

      expect(statistics.totalScans, 1);
      expect(api.isAuthenticated, isTrue);

      final pending = api.getStatistics();

      final rejected = expectLater(
        pending,
        throwsA(
          isA<ApiException>().having(
            (error) => error.statusCode,
            'statusCode',
            409,
          ),
        ),
      );

      await started.future.timeout(const Duration(seconds: 10));

      await api.logout();

      expect(api.isAuthenticated, isFalse);

      release.complete();

      await rejected;

      expect(api.isAuthenticated, isFalse);
    },
  );
}
