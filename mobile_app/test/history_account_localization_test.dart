import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:agrocare_ai/l10n/app_strings.dart';
import 'package:agrocare_ai/l10n/disease_localization.dart';
import 'package:agrocare_ai/l10n/scan_presentation.dart';
import 'package:agrocare_ai/models/account_profile.dart';
import 'package:agrocare_ai/models/scan_history.dart';
import 'package:agrocare_ai/models/scan_report.dart';
import 'package:agrocare_ai/screens/account_screen.dart';
import 'package:agrocare_ai/screens/scan_history_screen.dart';
import 'package:agrocare_ai/screens/scan_report_screen.dart';
import 'package:agrocare_ai/services/api_client.dart';

Map<String, dynamic> scanJson({bool legacy = false}) => {
  'scan_id': 17,
  'disease_name': legacy ? null : 'Potato___Early_blight',
  'display_name': legacy ? 'Not analyzed yet' : 'Potato - Early blight',
  'prediction_status': legacy ? 'unclassified' : 'disease',
  'confidence': legacy ? null : 98.33,
  'scan_date': '2026-12-24T10:00:00',
};

class FakeLocalizedApi extends ApiClient {
  int historyCalls = 0;
  int reportCalls = 0;
  int profileCalls = 0;
  bool authenticated = true;

  FakeLocalizedApi() : super(baseUrl: 'http://127.0.0.1:5000');

  @override
  bool get isAuthenticated => authenticated;

  @override
  Future<ScanHistoryPage> searchScans({
    String? query = '',
    ScanPredictionFilter? filter = ScanPredictionFilter.all,
    int? page = 1,
    int? pageSize = 20,
  }) async {
    historyCalls++;
    return ScanHistoryPage.fromJson({
      'success': true,
      'pagination': {
        'page': page ?? 1,
        'page_size': pageSize ?? 20,
        'total_count': 1,
        'total_pages': 1,
      },
      'scans': [scanJson()],
    });
  }

  @override
  Future<ScanReport> getScanReport(int scanId) async {
    reportCalls++;
    throw const ApiException('Synthetic report unavailable.');
  }

  @override
  Future<AccountProfile> getAccountProfile() async {
    profileCalls++;
    throw const ApiException('Synthetic profile unavailable.');
  }
}

Widget localized(String language, Widget child) => MaterialApp(
  locale: Locale(language),
  supportedLocales: AppStrings.supportedLocales,
  localizationsDelegates: GlobalMaterialLocalizations.delegates,
  home: Scaffold(body: child),
);

AccountScreen accountScreen(FakeLocalizedApi api) => AccountScreen(
  api: api,
  active: true,
  busy: false,
  onProfileUpdated: (_) {},
  onSessionExpired: () {},
  onReauthenticationRequired: (_) {},
  onLogout: () {},
  onMutationBusyChanged: (_) {},
);

void main() {
  test('Saved scan labels translate from exact canonical class', () {
    final scan = ScanHistoryEntry.fromJson(scanJson());
    const si = AppStrings('si');
    const ta = AppStrings('ta');
    expect(
      localizedScanLabel(si, scan),
      const DiseaseLocalization('si').label(scan.diseaseName, scan.displayName),
    );
    expect(
      localizedScanLabel(ta, scan),
      const DiseaseLocalization('ta').label(scan.diseaseName, scan.displayName),
    );
    expect(
      localizedScanLabel(const AppStrings('en'), scan),
      'Potato - Early blight',
    );
    expect(scan.confidence, 98.33);
  });

  test(
    'Unclassified records keep unknown confidence and do not invent a disease',
    () {
      final scan = ScanHistoryEntry.fromJson(scanJson(legacy: true));
      const strings = AppStrings('si');
      expect(
        localizedScanLabel(strings, scan),
        strings.t('mobile.history_not_analyzed'),
      );
      expect(scan.confidence, isNull);
      expect(scanTranslationMissing(strings, scan), isFalse);
    },
  );

  testWidgets('History language switch keeps search and cached scans', (
    tester,
  ) async {
    final api = FakeLocalizedApi();
    addTearDown(api.dispose);
    final history = ScanHistoryScreen(
      api: api,
      onSessionExpired: () {},
      active: true,
      revision: 0,
    );
    await tester.pumpWidget(localized('si', history));
    await tester.pumpAndSettle();
    const si = AppStrings('si');
    expect(find.text(si.t('mobile.history_title')), findsOneWidget);
    final search = find.byType(TextField);
    await tester.enterText(search, 'අර්තාපල්');
    await tester.pumpAndSettle();

    await tester.pumpWidget(localized('ta', history));
    await tester.pumpAndSettle();
    const ta = AppStrings('ta');
    expect(find.text(ta.t('mobile.history_title')), findsOneWidget);
    expect(tester.widget<TextField>(search).controller!.text, 'අර්තාපල්');
    expect(api.historyCalls, 1);
    final prediction = find.text(
      const DiseaseLocalization('ta')
          .label('Potato___Early_blight', 'Potato - Early blight'),
    );
    await tester.scrollUntilVisible(
      prediction,
      150,
      scrollable: find
          .descendant(
            of: find.byType(ListView),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    expect(prediction, findsOneWidget);
  });

  testWidgets(
    'Report load failure switches language without repeating request',
    (tester) async {
      final api = FakeLocalizedApi();
      addTearDown(api.dispose);
      final report = ScanReportScreen(
        api: api,
        scanId: 17,
        onBack: () {},
        onSessionExpired: () {},
      );
      await tester.pumpWidget(localized('si', report));
      await tester.pumpAndSettle();
      const si = AppStrings('si');
      expect(find.text(si.t('mobile.report_title')), findsOneWidget);
      expect(find.text(si.t('mobile.report_load_error')), findsOneWidget);

      await tester.pumpWidget(localized('ta', report));
      await tester.pumpAndSettle();
      const ta = AppStrings('ta');
      expect(find.text(ta.t('mobile.report_load_error')), findsOneWidget);
      expect(api.reportCalls, 1);
    },
  );

  testWidgets('Account error and authentication feedback localized', (
    tester,
  ) async {
    final api = FakeLocalizedApi();
    addTearDown(api.dispose);
    final account = accountScreen(api);
    await tester.pumpWidget(localized('ta', account));
    await tester.pumpAndSettle();
    const ta = AppStrings('ta');
    expect(find.text(ta.t('mobile.account_title')), findsOneWidget);
    expect(find.text(ta.t('mobile.account_load_error')), findsOneWidget);
    expect(api.profileCalls, 1);
    await tester.pumpWidget(localized('si', account));
    await tester.pumpAndSettle();
    const si = AppStrings('si');
    expect(find.text(si.t('mobile.account_load_error')), findsOneWidget);
    expect(api.profileCalls, 1);
  });

  test(
    'Password and reauthentication messages translate without changing meaning',
    () {
      const en = AppStrings('en');
      const si = AppStrings('si');
      const ta = AppStrings('ta');
      for (final key in [
        'mobile.account_password_length',
        'mobile.account_password_mismatch',
        'mobile.account_reauth_success',
        'mobile.account_reauth_unconfirmed',
      ]) {
        final original = en.t(key);
        expect(si.authMessage(original), si.t(key));
        expect(ta.authMessage(original), ta.t(key));
      }
    },
  );
}
