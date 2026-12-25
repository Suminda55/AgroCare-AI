import 'package:material_ui/material_ui.dart';

import '../l10n/app_strings.dart';
import '../l10n/disease_localization.dart';
import '../models/disease_detection_result.dart';
import '../models/plant_care_recommendation.dart';
import '../theme/app_theme.dart';

class PlantCareCard extends StatelessWidget {
  final Map<String, dynamic> recommendation;
  final String className;

  PlantCareCard({super.key, required DiseaseDetectionResult result})
    : recommendation = result.recommendation,
      className = result.diseaseName;

  const PlantCareCard.saved({
    super.key,
    required this.recommendation,
    required this.className,
  });

  Widget _heading(String text) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.bold,
        color: AppTheme.forest,
      ),
    );
  }

  Widget _section(String title, List<String> items) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _heading(title),
        const SizedBox(height: 10),
        for (final item in items)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Padding(
                  padding: EdgeInsets.only(top: 5),
                  child: Icon(Icons.circle, size: 7, color: AppTheme.green),
                ),
                const SizedBox(width: 10),
                Expanded(child: Text(item)),
              ],
            ),
          ),
        const SizedBox(height: 14),
      ],
    );
  }

  String _priorityLabel(AppStrings strings, PlantCareRecommendation care) {
    switch (care.priority) {
      case 'prompt_expert_review':
        return strings.t('mobile.disease_priority_prompt');
      case 'routine_monitoring':
        return strings.t('mobile.disease_priority_routine');
      default:
        return strings.t('mobile.disease_priority_confirm');
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    late final PlantCareRecommendation care;

    try {
      care = PlantCareRecommendation.fromJson(
        recommendation,
        expectedClassName: className,
      );
    } on FormatException {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Text(strings.t('mobile.disease_care_unavailable')),
        ),
      );
    }

    final localization = DiseaseLocalization(strings.language);
    final translated = localization.translatedCare(care);
    final common = translated == null ? null : localization.common;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              strings.t('mobile.disease_care_heading'),
              style: const TextStyle(
                fontSize: 23,
                fontWeight: FontWeight.bold,
                color: AppTheme.forest,
              ),
            ),
            const SizedBox(height: 14),
            if (localization.isNativeLanguage && translated == null) ...[
              Text(strings.t('mobile.disease_translation_unavailable')),
              const SizedBox(height: 12),
            ],

            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFFE5F0E4),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                _priorityLabel(strings, care),
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: AppTheme.forest,
                ),
              ),
            ),

            const SizedBox(height: 24),

            _section(
              care.status == 'healthy'
                  ? strings.t('mobile.disease_care_classification')
                  : strings.t('mobile.disease_care_symptoms'),
              translated?.symptoms ?? care.symptoms,
            ),

            _section(
              common?.managementHeading ?? care.managementHeading,
              translated?.management ?? care.management,
            ),

            _section(
              strings.t('mobile.disease_care_prevention'),
              translated?.prevention ?? care.prevention,
            ),

            _heading(strings.t('mobile.disease_care_sources')),
            const SizedBox(height: 12),

            for (final source in care.sources)
              Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      source.title,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 6),
                    SelectableText(
                      source.url.toString(),
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppTheme.green,
                      ),
                    ),
                  ],
                ),
              ),

            const Divider(height: 28),

            _heading(strings.t('mobile.disease_care_local')),
            const SizedBox(height: 10),
            Text(common?.localGuidance ?? care.localGuidance),

            const SizedBox(height: 20),

            _heading(strings.t('mobile.disease_care_chemical')),
            const SizedBox(height: 10),
            Text(common?.chemicalGuidance ?? care.chemicalGuidance),

            const SizedBox(height: 20),

            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFFEFF5EE),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    strings.t('mobile.disease_care_important'),
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: AppTheme.forest,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    common?.disclaimer ?? care.disclaimer,
                    style: const TextStyle(fontSize: 13),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    care.reviewStatus ==
                            'source_based_draft_pending_local_agricultural_expert_review'
                        ? (common?.reviewNotice ??
                              strings.t('mobile.disease_care_review_pending'))
                        : strings.t('mobile.disease_care_review_status', {
                            'status': care.reviewStatus.replaceAll('_', ' '),
                          }),
                    style: const TextStyle(fontSize: 13),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
