import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:agrocare_ai/l10n/app_strings.dart';
import 'package:agrocare_ai/models/dashboard_statistics.dart';
import 'package:agrocare_ai/screens/dashboard_screen.dart';
import 'package:agrocare_ai/services/api_client.dart';
import 'package:agrocare_ai/widgets/password_length_guide.dart';

class FakeStatisticsApi extends ApiClient {
  int calls = 0;
  bool fail;
  bool empty;

  FakeStatisticsApi({this.fail = false, this.empty = false})
    : super(baseUrl: 'http://127.0.0.1:5000');

  @override
  Future<DashboardStatistics> getStatistics() async {
    calls++;
    if (fail) throw const ApiException('Test statistics unavailable.');
    return DashboardStatistics(
      totalScans: empty ? 0 : 2,
      healthyPredictions: 0,
      diseasePredictions: empty ? 0 : 2,
      unclassifiedScans: 0,
      averageConfidence: empty ? null : 87.03,
      confidenceSampleCount: empty ? 0 : 2,
      dailyActivity: [
        for (var day = 19; day <= 25; day++)
          DailyScanActivity(
            date: '2026-12-$day',
            count: !empty && day == 25 ? 2 : 0,
          ),
      ],
    );
  }
}

Widget localized(String language, Widget child) {
  return MaterialApp(
    locale: Locale(language),
    supportedLocales: AppStrings.supportedLocales,
    localizationsDelegates: GlobalMaterialLocalizations.delegates,
    home: Scaffold(body: child),
  );
}

void main() {
  testWidgets('Sinhala dashboard renders localized labels and unchanged data', (
    tester,
  ) async {
    final api = FakeStatisticsApi();
    addTearDown(api.dispose);

    await tester.pumpWidget(
      localized(
        'si',
        DashboardScreen(api: api, fullName: 'Suminda', onSessionExpired: () {}),
      ),
    );
    await tester.pumpAndSettle();

    const strings = AppStrings('si');
    expect(
      find.text(
        strings.t('mobile.dashboard_welcome_name', {'name': 'Suminda'}),
      ),
      findsOneWidget,
    );
    expect(find.text(strings.t('mobile.dashboard_total')), findsOneWidget);
    expect(find.text('87.03%'), findsOneWidget);
    expect(
      find.text(strings.t('mobile.dashboard_confidence_note', {'count': 2})),
      findsOneWidget,
    );
    expect(api.calls, 1);
  });

  testWidgets(
    'Language change re-renders cached statistics without a new request',
    (tester) async {
      final api = FakeStatisticsApi();
      addTearDown(api.dispose);
      final dashboard = DashboardScreen(
        api: api,
        fullName: 'Suminda',
        onSessionExpired: () {},
      );

      await tester.pumpWidget(localized('en', dashboard));
      await tester.pumpAndSettle();
      expect(find.text('Total scans'), findsOneWidget);

      await tester.pumpWidget(localized('ta', dashboard));
      await tester.pumpAndSettle();
      const strings = AppStrings('ta');
      expect(find.text(strings.t('mobile.dashboard_total')), findsOneWidget);
      expect(
        find.text(strings.t('mobile.dashboard_weekly', {'count': 2})),
        findsOneWidget,
      );
      expect(find.text('87.03%'), findsOneWidget);
      expect(api.calls, 1);
    },
  );

  testWidgets('Tamil dashboard error and retry are localized', (tester) async {
    final api = FakeStatisticsApi(fail: true);
    addTearDown(api.dispose);
    await tester.pumpWidget(
      localized(
        'ta',
        DashboardScreen(api: api, fullName: 'Suminda', onSessionExpired: () {}),
      ),
    );
    await tester.pumpAndSettle();

    const strings = AppStrings('ta');
    expect(
      find.text(strings.t('mobile.dashboard_load_failed')),
      findsOneWidget,
    );
    api.fail = false;
    await tester.tap(find.text(strings.t('mobile.dashboard_retry')));
    await tester.pumpAndSettle();
    expect(api.calls, 2);
    expect(find.text(strings.t('mobile.dashboard_total')), findsOneWidget);
  });

  testWidgets('Empty Sinhala dashboard keeps unknown confidence', (
    tester,
  ) async {
    final api = FakeStatisticsApi(empty: true);
    addTearDown(api.dispose);
    await tester.pumpWidget(
      localized(
        'si',
        DashboardScreen(api: api, fullName: 'Suminda', onSessionExpired: () {}),
      ),
    );
    await tester.pumpAndSettle();

    const strings = AppStrings('si');
    expect(find.text(strings.t('mobile.dashboard_empty')), findsOneWidget);
    expect(find.text('--'), findsOneWidget);
  });

  testWidgets(
    'Password guide updates in Sinhala and Tamil with unchanged length limits',
    (tester) async {
      final controller = TextEditingController();
      addTearDown(controller.dispose);
      final guide = PasswordLengthGuide(controller: controller);
      const sinhala = AppStrings('si');
      const tamil = AppStrings('ta');

      await tester.pumpWidget(localized('si', guide));
      expect(
        find.text(sinhala.t('mobile.password_minimum', {'length': 0})),
        findsOneWidget,
      );

      controller.text = List.filled(15, 'a').join();
      await tester.pump();
      expect(
        find.text(sinhala.t('mobile.password_valid', {'length': 15})),
        findsOneWidget,
      );

      await tester.pumpWidget(localized('ta', guide));
      await tester.pumpAndSettle();
      expect(
        find.text(tamil.t('mobile.password_valid', {'length': 15})),
        findsOneWidget,
      );
      expect(find.text(tamil.t('mobile.password_advice')), findsOneWidget);
      expect(controller.text.length, 15);

      controller.text = List.filled(129, 'a').join();
      await tester.pump();
      expect(find.text(tamil.t('mobile.password_maximum')), findsOneWidget);
    },
  );
}
