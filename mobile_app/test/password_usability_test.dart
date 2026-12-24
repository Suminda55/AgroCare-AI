import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:agrocare_ai/models/account_profile.dart';
import 'package:agrocare_ai/screens/auth_screen.dart';
import 'package:agrocare_ai/screens/account_screen.dart';
import 'package:agrocare_ai/services/api_client.dart';
import 'package:agrocare_ai/widgets/password_length_guide.dart';

class MockProfileApi extends ApiClient {
  @override
  bool get isAuthenticated => true;

  @override
  Future<AccountProfile> getAccountProfile() async {
    return AccountProfile.fromJson({
      'user_id': 1,
      'full_name': 'Test Farmer',
      'email': 'farmer@example.test',
      'created_at': '2026-12-24T10:00:00',
    });
  }
}

void main() {
  void configureView(WidgetTester tester) {
    tester.view.physicalSize = const Size(480, 1600);
    tester.view.devicePixelRatio = 1;

    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  }

  EditableText editable(WidgetTester tester, String key) {
    return tester.widget<EditableText>(
      find.descendant(
        of: find.byKey(ValueKey(key)),
        matching: find.byType(EditableText),
      ),
    );
  }

  Widget authScreen(ApiClient api) {
    return MaterialApp(
      home: AuthScreen(api: api, onAuthenticated: (_) {}),
    );
  }

  testWidgets('Login password is hidden by default and can be toggled', (
    tester,
  ) async {
    configureView(tester);

    final api = ApiClient();
    addTearDown(api.dispose);

    await tester.pumpWidget(authScreen(api));

    expect(editable(tester, 'password').obscureText, isTrue);

    await tester.tap(find.byTooltip('Show password'));

    await tester.pump();

    expect(editable(tester, 'password').obscureText, isFalse);

    await tester.tap(find.byTooltip('Hide password'));

    await tester.pump();

    expect(editable(tester, 'password').obscureText, isTrue);
  });

  testWidgets('Registration visibility is independent and length updates', (
    tester,
  ) async {
    configureView(tester);

    final api = ApiClient();
    addTearDown(api.dispose);

    await tester.pumpWidget(authScreen(api));

    await tester.tap(find.byKey(const ValueKey('switchMode')));

    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const ValueKey('password')),
      '12345678901234',
    );

    await tester.pump();

    expect(find.text('14 / 15 minimum characters'), findsOneWidget);

    await tester.enterText(
      find.byKey(const ValueKey('password')),
      '123456789012345',
    );

    await tester.pump();

    expect(find.text('15 characters - length requirement met'), findsOneWidget);

    await tester.tap(find.byTooltip('Show confirm password'));

    await tester.pump();

    expect(editable(tester, 'password').obscureText, isTrue);

    expect(editable(tester, 'confirmPassword').obscureText, isFalse);
  });

  testWidgets('Password length feedback counts Unicode code points', (
    tester,
  ) async {
    final controller = TextEditingController();

    addTearDown(controller.dispose);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: PasswordLengthGuide(controller: controller)),
      ),
    );

    controller.text = List.filled(15, String.fromCharCode(0x1F331)).join();

    await tester.pump();

    expect(find.text('15 characters - length requirement met'), findsOneWidget);

    controller.text = List.filled(129, 'a').join();

    await tester.pump();

    expect(find.text('Maximum length is 128 characters.'), findsOneWidget);

    controller.clear();

    await tester.pump();

    expect(find.text('0 / 15 minimum characters'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('Account password visibility is independent and resets on exit', (
    tester,
  ) async {
    configureView(tester);

    final api = MockProfileApi();

    addTearDown(api.dispose);

    Widget screen(bool active) {
      return MaterialApp(
        home: Scaffold(
          body: AccountScreen(
            api: api,
            active: active,
            busy: false,
            onProfileUpdated: (_) {},
            onSessionExpired: () {},
            onReauthenticationRequired: (_) {},
            onLogout: () {},
            onMutationBusyChanged: (_) {},
          ),
        ),
      );
    }

    await tester.pumpWidget(screen(true));

    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const ValueKey('currentPassword')),
      'synthetic-current-password',
    );

    await tester.enterText(
      find.byKey(const ValueKey('newPassword')),
      'synthetic-new-password',
    );

    await tester.ensureVisible(find.byTooltip('Show new password'));

    await tester.tap(find.byTooltip('Show new password'));

    await tester.pump();

    expect(editable(tester, 'currentPassword').obscureText, isTrue);

    expect(editable(tester, 'newPassword').obscureText, isFalse);

    await tester.pumpWidget(screen(false));

    await tester.pumpAndSettle();

    expect(editable(tester, 'currentPassword').controller.text, isEmpty);

    expect(editable(tester, 'newPassword').controller.text, isEmpty);

    expect(editable(tester, 'newPassword').obscureText, isTrue);
  });
}
