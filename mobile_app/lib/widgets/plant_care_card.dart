import 'package:material_ui/material_ui.dart';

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

  String _priorityLabel(PlantCareRecommendation care) {
    switch (care.priority) {
      case 'prompt_expert_review':
        return 'Prompt expert review recommended';
      case 'routine_monitoring':
        return 'Routine plant monitoring';
      default:
        return 'Confirm suspected condition';
    }
  }

  @override
  Widget build(BuildContext context) {
    late final PlantCareRecommendation care;

    try {
      care = PlantCareRecommendation.fromJson(
        recommendation,
        expectedClassName: className,
      );
    } on FormatException {
      return const Card(
        child: Padding(
          padding: EdgeInsets.all(20),
          child: Text(
            'Plant care guidance is unavailable. '
            'Consult a qualified local agricultural adviser.',
          ),
        ),
      );
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Plant care recommendations',
              style: TextStyle(
                fontSize: 23,
                fontWeight: FontWeight.bold,
                color: AppTheme.forest,
              ),
            ),
            const SizedBox(height: 14),

            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFFE5F0E4),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                _priorityLabel(care),
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: AppTheme.forest,
                ),
              ),
            ),

            const SizedBox(height: 24),

            _section(
              care.status == 'healthy'
                  ? 'Model classification'
                  : 'Common symptoms',
              care.symptoms,
            ),

            _section(care.managementHeading, care.management),

            _section('Prevention', care.prevention),

            _heading('Source references'),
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

            _heading('Local agricultural guidance'),
            const SizedBox(height: 10),
            Text(care.localGuidance),

            const SizedBox(height: 20),

            _heading('Chemical safety'),
            const SizedBox(height: 10),
            Text(care.chemicalGuidance),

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
                  const Text(
                    'Important information',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: AppTheme.forest,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(care.disclaimer, style: const TextStyle(fontSize: 13)),
                  const SizedBox(height: 14),
                  Text(
                    care.reviewStatus == 'source_based_draft_pending_local_agricultural_expert_review'
                        ? 'Local agricultural expert review is pending.'
                        : 'Review status: ${care.reviewStatus.replaceAll('_', ' ')}',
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
