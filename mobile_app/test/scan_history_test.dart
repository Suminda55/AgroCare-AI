import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:agrocare_ai/models/scan_history.dart';
import 'package:agrocare_ai/services/api_client.dart';

Map<String, dynamic> scanJson(int id) => {
  'scan_id': id,
  'disease_name': 'Potato___Early_blight',
  'display_name': 'Potato - Early blight',
  'prediction_status': 'disease',
  'confidence': 98.33,
  'scan_date': '2026-12-24T10:00:00',
};

Map<String, dynamic> pageJson({
  int page = 1,
  int pageSize = 2,
  int totalCount = 4,
  int? totalPages,
  List<Map<String, dynamic>>? records,
}) => {
  'success': true,
  'pagination': {
    'page': page,
    'page_size': pageSize,
    'total_count': totalCount,
    'total_pages': totalPages ?? (totalCount + pageSize - 1) ~/ pageSize,
  },
  'scans': records ?? [scanJson(17), scanJson(16)],
};

void main() {
  group('Scan history models', () {
    test('Valid paginated history is parsed', () {
      final result = ScanHistoryPage.fromJson(pageJson());

      expect(result.scans, hasLength(2));
      expect(result.scans.first.scanId, 17);
      expect(result.scans.first.confidence, 98.33);

      expect(result.scans.first.status, ScanPredictionStatus.disease);

      expect(result.page, 1);
      expect(result.totalPages, 2);
      expect(result.totalCount, 4);
      expect(result.hasNext, isTrue);
      expect(result.hasPrevious, isFalse);

      expect(() => result.scans.clear(), throwsUnsupportedError);
    });

    test('Empty scan history is supported', () {
      for (final pages in [0, 1]) {
        final result = ScanHistoryPage.fromJson(
          pageJson(totalCount: 0, totalPages: pages, records: []),
        );

        expect(result.scans, isEmpty);
        expect(result.hasNext, isFalse);
      }
    });

    test('Legacy scan confidence is not presented', () {
      final json = scanJson(2);

      json['prediction_status'] = 'unclassified';
      json['disease_name'] = null;
      json['display_name'] = 'Not analyzed yet';
      json['scan_date'] = null;

      final result = ScanHistoryEntry.fromJson(json);

      expect(result.status, ScanPredictionStatus.unclassified);
      expect(result.confidence, isNull);
      expect(result.scanDate, isNull);
    });

    test('Invalid confidence is rejected', () {
      for (final value in [-1, 101, double.nan, '99']) {
        final json = scanJson(17);

        json['confidence'] = value;

        expect(() => ScanHistoryEntry.fromJson(json), throwsFormatException);
      }
    });

    test('Duplicate scan records are rejected', () {
      expect(
        () => ScanHistoryPage.fromJson(
          pageJson(records: [scanJson(17), scanJson(17)]),
        ),
        throwsFormatException,
      );
    });

    test('Invalid pagination metadata is rejected', () {
      expect(
        () => ScanHistoryPage.fromJson(pageJson(totalPages: 9)),
        throwsFormatException,
      );
    });
  });

  group('Authenticated history API', () {
    late HttpServer server;
    late ApiClient api;
    late int requests;
    late bool rejectSession;
    late bool mismatchPage;
    late bool sessionReceived;
    late Map<String, String> query;

    setUp(() async {
      requests = 0;
      rejectSession = false;
      mismatchPage = false;
      sessionReceived = false;
      query = {};

      server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);

      server.listen((request) async {
        await request.drain<void>();

        final response = request.response;
        response.headers.contentType = ContentType.json;

        Map<String, dynamic> payload;

        switch (request.uri.path) {
          case '/api/login':
            response.cookies.add(
              Cookie('session', 'mock-history-session')..httpOnly = true,
            );

            payload = {'success': true};
            break;

          case '/api/profile':
            payload = {
              'success': true,
              'user': {
                'user_id': 1,
                'full_name': 'Test User',
                'email': 'test@example.test',
              },
            };
            break;

          case '/api/scans/search':
            requests++;
            query = request.uri.queryParameters;

            sessionReceived = request.cookies.any(
              (cookie) =>
                  cookie.name == 'session' &&
                  cookie.value == 'mock-history-session',
            );

            if (rejectSession) {
              response.statusCode = 401;

              payload = {'success': false, 'message': 'Please login first'};
            } else {
              final page = int.parse(query['page']!);
              final size = int.parse(query['page_size']!);

              payload = pageJson(
                page: mismatchPage ? page + 1 : page,
                pageSize: size,
                totalCount: (page - 1) * size + 2,
              );
            }

            break;

          default:
            response.statusCode = 404;
            payload = {'success': false};
        }

        response.write(jsonEncode(payload));
        await response.close();
      });

      api = ApiClient(baseUrl: 'http://127.0.0.1:${server.port}');
    });

    tearDown(() async {
      api.dispose();
      await server.close(force: true);
    });

    Future<void> login() async {
      await api.login(
        email: 'test@example.test',
        password: 'synthetic-test-password',
      );
    }

    test('Unauthenticated history access is blocked', () async {
      await expectLater(
        api.searchScans(),
        throwsA(
          isA<ApiException>().having(
            (error) => error.statusCode,
            'statusCode',
            401,
          ),
        ),
      );

      expect(requests, 0);
    });

    test('Search filters and pagination are encoded safely', () async {
      await login();

      final result = await api.searchScans(
        query: ' Tomato & late blight ',
        filter: ScanPredictionFilter.disease,
        page: 2,
        pageSize: 2,
      );

      expect(requests, 1);
      expect(sessionReceived, isTrue);
      expect(query['q'], 'Tomato & late blight');
      expect(query['status'], 'disease');
      expect(query['page'], '2');
      expect(query['page_size'], '2');

      expect(result.page, 2);
      expect(result.hasPrevious, isTrue);
      expect(result.hasNext, isFalse);
    });

    test('Invalid search input is blocked before request', () async {
      await login();

      await expectLater(
        api.searchScans(query: List.filled(81, 'x').join()),
        throwsA(isA<ApiException>()),
      );

      await expectLater(api.searchScans(page: 0), throwsA(isA<ApiException>()));

      await expectLater(
        api.searchScans(pageSize: 51),
        throwsA(isA<ApiException>()),
      );

      expect(requests, 0);
    });

    test('Expired session clears authentication', () async {
      await login();

      rejectSession = true;

      await expectLater(
        api.searchScans(),
        throwsA(
          isA<ApiException>().having(
            (error) => error.statusCode,
            'statusCode',
            401,
          ),
        ),
      );

      expect(api.isAuthenticated, isFalse);
    });

    test('Unexpected pagination response is rejected', () async {
      await login();

      mismatchPage = true;

      await expectLater(api.searchScans(), throwsA(isA<ApiException>()));
    });
  });
}
