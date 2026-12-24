import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:agrocare_ai/services/api_client.dart';

void main() {
  test('Authentication and session lifecycle', () async {
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);

    final api = ApiClient(baseUrl: 'http://127.0.0.1:${server.port}');

    bool registered = false;
    bool loggedOut = false;

    addTearDown(() async {
      api.dispose();
      await server.close(force: true);
    });

    server.listen((request) async {
      final raw = await utf8.decoder.bind(request).join();

      final response = request.response;
      response.headers.contentType = ContentType.json;

      Map<String, dynamic> result;

      final session = request.cookies
          .where((cookie) => cookie.name == 'session')
          .map((cookie) => cookie.value)
          .toList();

      switch (request.uri.path) {
        case '/api/register':
          final data = jsonDecode(raw);

          registered = data['full_name'] == 'Test Farmer';

          response.statusCode = 201;

          result = {'success': true, 'user_id': 1};

        case '/api/login':
          final data = jsonDecode(raw);

          if (data['password'] != 'fixture-password-only') {
            response.statusCode = 401;

            result = {'success': false, 'message': 'Invalid email or password'};
          } else {
            response.cookies.add(
              Cookie('session', 'fixture-session-one')
                ..path = '/'
                ..httpOnly = true,
            );

            result = {'success': true};
          }

        case '/api/profile':
          if (!session.contains('fixture-session-one') &&
              !session.contains('fixture-session-two')) {
            response.statusCode = 401;

            result = {'success': false, 'message': 'Please login first'};
          } else {
            response.cookies.add(
              Cookie('session', 'fixture-session-two')
                ..path = '/'
                ..httpOnly = true,
            );

            result = {
              'success': true,
              'user': {
                'user_id': 1,
                'full_name': 'Test Farmer',
                'email': 'fixture@example.test',
              },
            };
          }

        case '/api/logout':
          loggedOut = session.contains('fixture-session-two');

          if (!loggedOut) {
            response.statusCode = 401;
          }

          result = {'success': loggedOut};

        default:
          response.statusCode = 404;
          result = {'success': false};
      }

      response.write(jsonEncode(result));
      await response.close();
    });

    await api.register(
      fullName: ' Test Farmer ',
      email: 'fixture@example.test',
      password: 'fixture-password-only',
    );

    expect(registered, isTrue);

    await expectLater(
      api.login(email: 'fixture@example.test', password: 'incorrect'),
      throwsA(isA<ApiException>()),
    );

    expect(api.isAuthenticated, isFalse);

    final user = await api.login(
      email: 'fixture@example.test',
      password: 'fixture-password-only',
    );

    expect(api.isAuthenticated, isTrue);
    expect(user['full_name'], 'Test Farmer');

    await api.logout();

    expect(loggedOut, isTrue);
    expect(api.isAuthenticated, isFalse);

    await expectLater(api.getProfile(), throwsA(isA<ApiException>()));
  });

  test('Non-local insecure HTTP is rejected', () {
    expect(
      () => ApiClient(baseUrl: 'http://example.test'),
      throwsA(isA<ApiException>()),
    );
  });
}
