import 'package:flutter_test/flutter_test.dart';
import 'package:agrocare_ai/models/plant_care_recommendation.dart';

void main() {
  const diseaseClass = 'Tomato___Late_blight';

  Map<String, dynamic> fixture() => {
    'class_name': diseaseClass,
    'display_name': 'Late blight',
    'status': 'potential_issue',
    'priority': 'prompt_expert_review',
    'symptoms': ['Example symptom'],
    'management': ['Example conditional management guidance'],
    'prevention': ['Example prevention guidance'],
    'sources': [
      {
        'title': 'Example agricultural source',
        'url': 'https://example.test/guidance',
      },
    ],
    'management_heading': 'Management if diagnosis is confirmed',
    'disclaimer': 'AI result is not a confirmed diagnosis.',
    'chemical_guidance': 'Consult a qualified adviser.',
    'local_guidance': {
      'text': 'Contact a local agricultural extension officer.',
    },
    'review_status':
        'source_based_draft_pending_local_agricultural_expert_review',
    'knowledge_base_id': 'agrocare_disease_knowledge_v1',
  };

  PlantCareRecommendation parse(Map<String, dynamic> json) {
    return PlantCareRecommendation.fromJson(
      json,
      expectedClassName: diseaseClass,
    );
  }

  test('Valid recommendation preserves guidance', () {
    final care = parse(fixture());

    expect(care.className, diseaseClass);
    expect(care.symptoms, hasLength(1));
    expect(care.management, hasLength(1));
    expect(care.prevention, hasLength(1));
    expect(care.sources.single.url.scheme, 'https');
    expect(care.disclaimer, isNotEmpty);
    expect(care.chemicalGuidance, isNotEmpty);
    expect(care.localGuidance, isNotEmpty);
  });

  test('Healthy recommendation is accepted', () {
    final json = fixture();

    json['class_name'] = 'Tomato___healthy';
    json['status'] = 'healthy';
    json['priority'] = 'routine_monitoring';
    json['display_name'] = 'Healthy (model classification)';

    final care = PlantCareRecommendation.fromJson(
      json,
      expectedClassName: 'Tomato___healthy',
    );

    expect(care.status, 'healthy');
    expect(care.priority, 'routine_monitoring');
  });

  test('Mismatched recommendation class is rejected', () {
    final json = fixture();

    json['class_name'] = 'Potato___Early_blight';

    expect(() => parse(json), throwsFormatException);
  });

  test('Unsafe source URLs are rejected', () {
    for (final url in [
      'http://example.test',
      'javascript:alert(1)',
      'file:///private.txt',
      'https://user:password@example.test',
      'https:///missing-host',
    ]) {
      final json = fixture();

      json['sources'] = [
        {'title': 'Invalid source', 'url': url},
      ];

      expect(() => parse(json), throwsFormatException, reason: url);
    }
  });

  test('Missing safety guidance is rejected', () {
    for (final key in [
      'disclaimer',
      'chemical_guidance',
      'local_guidance',
      'review_status',
    ]) {
      final json = fixture()..remove(key);

      expect(() => parse(json), throwsFormatException, reason: key);
    }
  });

  test('Malformed recommendation lists are rejected', () {
    for (final value in [
      [],
      [123],
      [''],
      'Invalid list',
    ]) {
      final json = fixture();

      json['management'] = value;

      expect(() => parse(json), throwsFormatException);
    }
  });

  test('Parsed list cannot be changed externally', () {
    final care = parse(fixture());

    expect(() => care.symptoms.add('Unexpected item'), throwsUnsupportedError);

    expect(() => care.sources.clear(), throwsUnsupportedError);
  });
}
