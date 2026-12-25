import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:agrocare_ai/l10n/app_strings.dart';
import 'package:agrocare_ai/l10n/disease_catalog_data.dart';
import 'package:agrocare_ai/l10n/disease_localization.dart'
    show DiseaseLocalization;
import 'package:agrocare_ai/models/plant_care_recommendation.dart';
import 'package:agrocare_ai/widgets/plant_care_card.dart';
import 'package:agrocare_ai/widgets/supported_crops_card.dart';

const className = 'Potato___Early_blight';

Map<String, dynamic> originalCare() => <String, dynamic>{
  'class_name': 'Potato___Early_blight',
  'crop': 'Potato',
  'display_name': 'Early blight',
  'status': 'potential_issue',
  'priority': 'consult_if_suspected',
  'symptoms': [
    'Brown spots with concentric rings, often starting on older leaves.',
    'Yellowing may accompany the lesions.',
  ],
  'management': [
    'Remove affected foliage when appropriate and keep it out of the production area.',
    'Reduce soil splash and keep foliage dry during irrigation.',
  ],
  'prevention': [
    'Rotate with non-host crops and use resistant varieties where available.',
    'Use suitable mulch and water at the base.',
  ],
  'sources': [
    {
      'title': 'University of Minnesota Extension — Early blight in tomato and potato',
      'url': 'https://extension.umn.edu/agriculture/specialty-crops/vegetable-farming/disease-management/early-blight-in-tomato-and-potato',
    },
  ],
  'management_heading': 'Management if the diagnosis is confirmed',
  'disclaimer': 'This information is educational. A model result is not a confirmed diagnosis; symptoms may overlap with other diseases, pests or nutrient and environmental stress. Recommendations are conditional on confirmation. Model confidence is not a calibrated probability of a correct diagnosis.',
  'chemical_guidance': 'No pesticide product, dose or schedule is prescribed. Consult a qualified local agricultural adviser and use only products authorized for the crop and purpose in your location, following the label.',
  'local_guidance': {
    'text': 'In Sri Lanka, contact the Department of Agriculture or a local agricultural extension officer for diagnosis and locally appropriate advice.',
    'source_id': 'doa',
  },
  'review_status':
      'source_based_draft_pending_local_agricultural_expert_review',
  'knowledge_base_id': 'agrocare_disease_knowledge_v1',
};

Widget localized(String language, Widget child) => MaterialApp(
  locale: Locale(language),
  supportedLocales: AppStrings.supportedLocales,
  localizationsDelegates: GlobalMaterialLocalizations.delegates,
  home: Scaffold(body: SingleChildScrollView(child: child)),
);

void main() {
  test('Verified catalog contains 38 classes and 14 crops', () {
    expect(diseaseCatalog, hasLength(38));
    expect(diseaseMetadata, hasLength(38));
    expect(supportedCropCatalog, hasLength(14));
    expect(
      supportedCropCatalog.where((crop) => crop.diseaseClasses > 0),
      hasLength(11),
    );
    expect(
      supportedCropCatalog.where((crop) => crop.diseaseClasses == 0),
      hasLength(3),
    );
    expect(
      supportedCropCatalog.fold<int>(
        0,
        (total, crop) => total + crop.diseaseClasses,
      ),
      26,
    );
    for (final entry in diseaseCatalog.values) {
      expect(entry.keys.toSet(), {'en', 'si', 'ta'});
      expect(entry['si']!.name, isNot(entry['en']!.name));
      expect(entry['ta']!.name, isNot(entry['en']!.name));
    }
  });

  test(
    'Localized class labels preserve exact class identity and English fallback',
    () {
      const si = DiseaseLocalization('si');
      const ta = DiseaseLocalization('ta');
      const en = DiseaseLocalization('en');
      expect(
        si.label(className, 'English'),
        '${si.entry(className)!.crop} - ${si.entry(className)!.name}',
      );
      expect(
        ta.label(className, 'English'),
        '${ta.entry(className)!.crop} - ${ta.entry(className)!.name}',
      );
      expect(
        en.label(className, 'Original English label'),
        'Original English label',
      );
      expect(si.label('unknown', 'Fallback'), 'Fallback');
    },
  );

  test('Validated recommendation maps to translated text and preserves source data', () {
    final care = PlantCareRecommendation.fromJson(
      originalCare(),
      expectedClassName: className,
    );
    for (final language in ['si', 'ta']) {
      final localization = DiseaseLocalization(language);
      final translated = localization.translatedCare(care);
      expect(translated, isNotNull);
      expect(translated!.symptoms, localization.entry(className)!.symptoms);
      expect(translated.management, localization.entry(className)!.management);
      expect(translated.prevention, localization.entry(className)!.prevention);
      expect(localization.common!.disclaimer, isNotEmpty);
      expect(localization.common!.chemicalGuidance, isNotEmpty);
      expect(localization.common!.reviewNotice, isNotEmpty);
      expect(care.className, className);
      expect(care.sources.first.url.scheme, 'https');
      expect(care.symptoms, diseaseCatalog[className]!['en']!.symptoms);
    }
  });

  test(
    'Changed or mismatched recommendation is not replaced by old translation',
    () {
      final raw = originalCare();
      raw['management'] = ['Updated management advice.'];
      final care = PlantCareRecommendation.fromJson(
        raw,
        expectedClassName: className,
      );
      expect(const DiseaseLocalization('si').translatedCare(care), isNull);
      raw['knowledge_base_id'] = 'future_version';
      final updated = PlantCareRecommendation.fromJson(
        raw,
        expectedClassName: className,
      );
      expect(const DiseaseLocalization('ta').translatedCare(updated), isNull);
    },
  );

  testWidgets('Saved plant guidance switches language without new API calls', (
    tester,
  ) async {
    final card = PlantCareCard.saved(
      recommendation: originalCare(),
      className: className,
    );
    await tester.pumpWidget(localized('si', card));
    await tester.pumpAndSettle();
    const si = DiseaseLocalization('si');
    expect(find.text(si.entry(className)!.symptoms.first), findsOneWidget);
    expect(find.text(si.common!.disclaimer), findsOneWidget);

    await tester.pumpWidget(localized('ta', card));
    await tester.pumpAndSettle();
    const ta = DiseaseLocalization('ta');
    expect(find.text(ta.entry(className)!.symptoms.first), findsOneWidget);
    expect(find.text(ta.common!.chemicalGuidance), findsOneWidget);
    expect(find.text(si.entry(className)!.symptoms.first), findsNothing);
  });

  testWidgets('Unmatched guidance shows explicit fallback notice', (
    tester,
  ) async {
    final raw = originalCare()..['management'] = ['New source guidance.'];
    const strings = AppStrings('si');
    await tester.pumpWidget(
      localized(
        'si',
        PlantCareCard.saved(recommendation: raw, className: className),
      ),
    );
    await tester.pumpAndSettle();
    expect(
      find.text(strings.t('mobile.disease_translation_unavailable')),
      findsOneWidget,
    );
    expect(find.text('New source guidance.'), findsOneWidget);
  });

  testWidgets('Supported crop menu separates disease and healthy-only crops', (
    tester,
  ) async {
    const strings = AppStrings('si');
    await tester.pumpWidget(localized('si', const SupportedCropsCard()));
    await tester.pumpAndSettle();
    await tester.tap(find.text(strings.t('mobile.disease_supported_crops')));
    await tester.pumpAndSettle();
    expect(
      find.text(strings.t('mobile.disease_crop_diseases')),
      findsOneWidget,
    );
    expect(
      find.text(strings.t('mobile.disease_crop_healthy_only')),
      findsOneWidget,
    );
    expect(find.byType(Chip), findsNWidgets(14));
    expect(
      find.text(strings.t('mobile.disease_crop_healthy_note')),
      findsOneWidget,
    );
  });
}
