import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:agrocare_ai/main.dart';

void main() {
  testWidgets('Login and registration navigation', (tester) async {
    await tester.pumpWidget(const AgroCareApp());

    expect(find.text('AgroCare AI'), findsOneWidget);
    expect(find.text('Welcome back'), findsOneWidget);

    final toggle = find.byKey(const ValueKey('switchMode'));

    await tester.ensureVisible(toggle);
    await tester.tap(toggle);
    await tester.pumpAndSettle();

    expect(find.text('Create your account'), findsOneWidget);
    expect(find.byKey(const ValueKey('fullName')), findsOneWidget);
  });
}
