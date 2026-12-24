import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:agrocare_ai/models/account_profile.dart';
import 'package:agrocare_ai/services/api_client.dart';

Map<String, dynamic> profileJson({
  int id = 1,
  String name = 'Test Farmer',
  String email = 'farmer@example.test',
}) => {
  'user_id': id,
  'full_name': name,
  'email': email,
  'created_at': '2026-12-23T15:30:00',
};

void main() {
  group('Account profile model', () {
    test('Public profile fields are parsed safely', () {
      final json = profileJson();

      json['password_hash'] = 'synthetic-hidden-value';
      json['csrf_token'] = 'synthetic-hidden-token';

      final profile = AccountProfile.fromJson(json, expectedUserId: 1);

      expect(profile.userId, 1);
      expect(profile.fullName, 'Test Farmer');
      expect(profile.email, 'farmer@example.test');

      expect(profile.createdAt, DateTime(2026, 12, 23, 15, 30));

      expect(
        profile.toUserMap().keys,
        unorderedEquals(['user_id', 'full_name', 'email', 'created_at']),
      );
    });

    test('Malformed profile data is rejected', () {
      final invalid = [
        {...profileJson(), 'user_id': 0},
        {...profileJson(), 'full_name': ''},
        {...profileJson(), 'email': 'invalid-email'},
        {...profileJson(), 'created_at': 'invalid-date'},
        profileJson(id: 99),
      ];

      for (final json in invalid) {
        expect(
          () => AccountProfile.fromJson(json, expectedUserId: 1),
          throwsFormatException,
        );
      }
    });

    test('Missing account date is supported', () {
      final json = profileJson();
      json['created_at'] = null;

      final profile = AccountProfile.fromJson(json);

      expect(profile.createdAt, isNull);
    });
  });

  group('Secure account API', () {
    late HttpServer server;
    late ApiClient api;

    late String session;
    late String token;

    late int loginCount;
    late int profileRequests;
    late int updateRequests;
    late int passwordRequests;

    late int profileStatus;
    late int profileUserId;
    late int updateStatus;
    late int passwordStatus;

    late bool malformedToken;
    late bool rotateCookie;
    late bool wrongEmail;
    late bool requireReauthentication;

    late bool mutationSessionValid;
    late bool mutationCsrfValid;

    late String? receivedMethod;
    late Map<String, dynamic>? updateBody;
    late Map<String, dynamic>? passwordBody;

    Completer<void>? profileStarted;
    Completer<void>? profileRelease;

    Completer<void>? passwordStarted;
    Completer<void>? passwordRelease;

    const oldPassword = 'synthetic-current-password';
    const newPassword = 'synthetic-new-password-2026';

    Matcher apiError([int? status]) {
      final matcher = isA<ApiException>();

      if (status == null) return matcher;

      return matcher.having((error) => error.statusCode, 'statusCode', status);
    }

    setUp(() async {
      session = '';
      token = List.filled(43, 'A').join();

      loginCount = 0;
      profileRequests = 0;
      updateRequests = 0;
      passwordRequests = 0;

      profileStatus = 200;
      profileUserId = 1;
      updateStatus = 200;
      passwordStatus = 200;

      malformedToken = false;
      rotateCookie = false;
      wrongEmail = false;
      requireReauthentication = true;

      mutationSessionValid = false;
      mutationCsrfValid = false;

      receivedMethod = null;
      updateBody = null;
      passwordBody = null;

      profileStarted = null;
      profileRelease = null;

      passwordStarted = null;
      passwordRelease = null;

      server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);

      server.listen((request) async {
        final raw = await request
            .cast<List<int>>()
            .transform(utf8.decoder)
            .join();

        final body = raw.isEmpty
            ? <String, dynamic>{}
            : jsonDecode(raw) as Map<String, dynamic>;

        final response = request.response;
        response.headers.contentType = ContentType.json;

        final authenticated =
            session.isNotEmpty &&
            request.cookies.any(
              (cookie) => cookie.name == 'session' && cookie.value == session,
            );

        Future<void> send(
          Map<String, dynamic> payload, {
          int status = 200,
        }) async {
          response.statusCode = status;
          response.write(jsonEncode(payload));
          await response.close();
        }

        Future<void> reject(int status) {
          return send({
            'success': false,
            'message': 'Synthetic request rejected',
          }, status: status);
        }

        try {
          switch (request.uri.path) {
            case '/api/login':
              loginCount++;
              session = 'mock-account-session-$loginCount';

              response.cookies.add(Cookie('session', session)..httpOnly = true);

              await send({'success': true});
              return;

            case '/api/logout':
              session = '';

              await send({'success': true});
              return;

            case '/api/profile':
              if (request.method == 'GET') {
                profileRequests++;

                if (!authenticated) {
                  await reject(401);
                  return;
                }

                if (profileStatus != 200) {
                  await reject(profileStatus);
                  return;
                }

                final started = profileStarted;
                final release = profileRelease;

                if (started != null && release != null) {
                  started.complete();
                  await release.future;
                }

                if (rotateCookie) {
                  rotateCookie = false;

                  session = '$session-rotated';
                  token = List.filled(43, 'B').join();

                  response.cookies.add(
                    Cookie('session', session)..httpOnly = true,
                  );
                }

                await send({
                  'success': true,
                  'user': profileJson(id: profileUserId),
                  'csrf_token': malformedToken ? 'invalid-token' : token,
                });

                return;
              }

              updateRequests++;
              receivedMethod = request.method;
              updateBody = body;

              mutationSessionValid = authenticated;
              mutationCsrfValid =
                  request.headers.value('X-CSRF-Token') == token;

              if (!authenticated) {
                await reject(401);
                return;
              }

              if (!mutationCsrfValid) {
                await reject(403);
                return;
              }

              if (updateStatus != 200) {
                await reject(updateStatus);
                return;
              }

              await send({
                'success': true,
                'user': profileJson(
                  name: body['full_name'] as String,
                  email: wrongEmail
                      ? 'other@example.test'
                      : 'farmer@example.test',
                ),
              });

              return;

            case '/api/profile/password':
              passwordRequests++;
              receivedMethod = request.method;
              passwordBody = body;

              mutationSessionValid = authenticated;
              mutationCsrfValid =
                  request.headers.value('X-CSRF-Token') == token;

              if (!authenticated) {
                await reject(401);
                return;
              }

              if (!mutationCsrfValid) {
                await reject(403);
                return;
              }

              final started = passwordStarted;
              final release = passwordRelease;

              if (started != null && release != null) {
                started.complete();
                await release.future;
              }

              if (passwordStatus != 200) {
                await reject(passwordStatus);
                return;
              }

              await send({
                'success': true,
                'reauthentication_required': requireReauthentication,
              });

              return;

            default:
              await reject(404);
          }
        } on HttpException {
          // A stale request may have been aborted.
        } on SocketException {
          // A stale connection may have been closed.
        }
      });

      api = ApiClient(baseUrl: 'http://127.0.0.1:${server.port}');
    });

    tearDown(() async {
      for (final gate in [profileRelease, passwordRelease]) {
        if (gate != null && !gate.isCompleted) {
          gate.complete();
        }
      }

      api.dispose();

      await server.close(force: true);
    });

    Future<void> login() async {
      await api.login(email: 'farmer@example.test', password: oldPassword);
    }

    Future<void> changePassword() {
      return api.changePassword(
        currentPassword: oldPassword,
        newPassword: newPassword,
      );
    }

    test('Unauthenticated account operations are blocked', () async {
      await expectLater(api.getAccountProfile(), throwsA(apiError(401)));

      await expectLater(
        api.updateFullName('New Farmer'),
        throwsA(apiError(401)),
      );

      await expectLater(changePassword(), throwsA(apiError(401)));

      expect(profileRequests, 0);
      expect(updateRequests, 0);
      expect(passwordRequests, 0);
    });

    test('Invalid account inputs are rejected locally', () async {
      await login();

      for (final name in [
        '',
        '   ',
        List.filled(101, 'x').join(),
        'Invalid\nName',
      ]) {
        await expectLater(api.updateFullName(name), throwsA(apiError(400)));
      }

      for (final password in [
        'short',
        List.filled(129, 'x').join(),
        oldPassword,
      ]) {
        await expectLater(
          api.changePassword(
            currentPassword: oldPassword,
            newPassword: password,
          ),
          throwsA(apiError(400)),
        );
      }

      expect(profileRequests, 1);
      expect(updateRequests, 0);
      expect(passwordRequests, 0);
    });

    test('Authenticated account profile is loaded', () async {
      await login();

      final profile = await api.getAccountProfile();

      expect(profile.userId, 1);
      expect(profile.fullName, 'Test Farmer');
      expect(profile.createdAt, isNotNull);
      expect(profileRequests, 2);
    });

    test('Name update sends only allowed fields and valid CSRF', () async {
      await login();

      rotateCookie = true;

      final profile = await api.updateFullName('  Updated Farmer  ');

      expect(receivedMethod, 'PATCH');

      expect(updateBody, {'full_name': 'Updated Farmer'});

      expect(mutationSessionValid, isTrue);
      expect(mutationCsrfValid, isTrue);

      expect(profile.fullName, 'Updated Farmer');

      expect(profile.email, 'farmer@example.test');

      expect(profile.createdAt, DateTime(2026, 12, 23, 15, 30));

      expect(updateRequests, 1);
      expect(api.isAuthenticated, isTrue);
    });

    test('Malformed CSRF token blocks account mutations', () async {
      await login();

      malformedToken = true;

      await expectLater(
        api.updateFullName('Updated Farmer'),
        throwsA(apiError()),
      );

      await expectLater(changePassword(), throwsA(apiError()));

      expect(updateRequests, 0);
      expect(passwordRequests, 0);
    });

    test('Unexpected account identity invalidates session', () async {
      await login();

      profileUserId = 99;

      await expectLater(api.getAccountProfile(), throwsA(apiError()));

      expect(api.isAuthenticated, isFalse);
    });

    test('Unexpected email update response is rejected', () async {
      await login();

      wrongEmail = true;

      await expectLater(
        api.updateFullName('Updated Farmer'),
        throwsA(apiError()),
      );

      expect(api.isAuthenticated, isFalse);
    });

    test('Concurrent account mutations are blocked', () async {
      await login();

      profileStarted = Completer<void>();
      profileRelease = Completer<void>();

      final pending = api.getAccountProfile();

      try {
        await profileStarted!.future.timeout(const Duration(seconds: 10));

        await expectLater(
          api.updateFullName('Updated Farmer'),
          throwsA(apiError(409)),
        );

        await expectLater(changePassword(), throwsA(apiError(409)));
      } finally {
        profileRelease!.complete();
      }

      await pending;

      expect(updateRequests, 0);
      expect(passwordRequests, 0);
    });

    test('Incorrect current password keeps valid session', () async {
      await login();

      passwordStatus = 403;

      await expectLater(changePassword(), throwsA(apiError(403)));

      expect(passwordRequests, 1);
      expect(api.isAuthenticated, isTrue);
    });

    test('Successful password change revokes local session', () async {
      await login();

      await changePassword();

      expect(receivedMethod, 'POST');

      expect(passwordBody, {
        'current_password': oldPassword,
        'new_password': newPassword,
      });

      expect(mutationSessionValid, isTrue);
      expect(mutationCsrfValid, isTrue);

      expect(passwordRequests, 1);
      expect(api.isAuthenticated, isFalse);

      await expectLater(api.getAccountProfile(), throwsA(apiError(401)));
    });

    test('Password conflict or missing account invalidates session', () async {
      for (final status in [409, 404]) {
        await login();

        passwordStatus = status;

        await expectLater(changePassword(), throwsA(apiError(status)));

        expect(api.isAuthenticated, isFalse);
      }
    });

    test('Unconfirmed password change fails closed', () async {
      await login();

      passwordStatus = 503;

      await expectLater(changePassword(), throwsA(apiError(503)));

      expect(passwordRequests, 1);
      expect(api.isAuthenticated, isFalse);
    });

    test('Invalid reauthentication flag does not restore session', () async {
      await login();

      requireReauthentication = false;

      await expectLater(changePassword(), throwsA(apiError()));

      expect(api.isAuthenticated, isFalse);
    });

    test('Old password response cannot clear a newer login', () async {
      await login();

      passwordStarted = Completer<void>();
      passwordRelease = Completer<void>();

      final pending = changePassword();

      final assertion = expectLater(pending, throwsA(apiError(409)));

      try {
        await passwordStarted!.future.timeout(const Duration(seconds: 10));

        await api.logout();
        await login();
      } finally {
        passwordRelease!.complete();
      }

      await assertion;

      expect(api.isAuthenticated, isTrue);
      expect(loginCount, 2);
    });

    test('Expired or missing profile invalidates authentication', () async {
      for (final status in [401, 404]) {
        profileStatus = 200;

        await login();

        profileStatus = status;

        await expectLater(api.getAccountProfile(), throwsA(apiError(status)));

        expect(api.isAuthenticated, isFalse);
      }
    });
  });
}
