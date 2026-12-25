import '../models/plant_care_recommendation.dart';
import 'disease_catalog_data.dart';

export 'disease_catalog_data.dart'
    show DiseaseText, DiseaseCommonText, SupportedCrop, supportedCropCatalog;

class DiseaseLocalization {
  final String language;

  const DiseaseLocalization(this.language);

  bool get isNativeLanguage => language == 'si' || language == 'ta';

  DiseaseText? entry(String? className) => diseaseCatalog[className]?[language];

  DiseaseCommonText? get common => diseaseCommonCatalog[language];

  String label(String? className, String fallback) {
    if (!isNativeLanguage) return fallback;
    final text = entry(className);
    return text == null ? fallback : '${text.crop} - ${text.name}';
  }

  static bool _same(List<String> left, List<String> right) {
    if (left.length != right.length) return false;
    for (var i = 0; i < left.length; i++) {
      if (left[i] != right[i]) return false;
    }
    return true;
  }

  // Never replace mismatched, changed, or unvalidated recommendations.
  // The caller must first parse the original authenticated API response.
  DiseaseText? translatedCare(PlantCareRecommendation care) {
    if (!isNativeLanguage) return null;
    final english = diseaseCatalog[care.className]?['en'];
    final metadata = diseaseMetadata[care.className];
    final defaults = diseaseCommonCatalog['en']!;

    if (english == null ||
        metadata == null ||
        care.knowledgeBaseId != diseaseKnowledgeBaseId ||
        care.reviewStatus != diseaseKnowledgeReview ||
        care.status != metadata.status ||
        care.priority != metadata.priority ||
        care.displayName != english.name ||
        !_same(care.symptoms, english.symptoms) ||
        !_same(care.management, english.management) ||
        !_same(care.prevention, english.prevention) ||
        care.managementHeading != defaults.managementHeading ||
        care.disclaimer != defaults.disclaimer ||
        care.chemicalGuidance != defaults.chemicalGuidance ||
        care.localGuidance != defaults.localGuidance ||
        !_same(
          care.sources
              .map((source) => '${source.title}\n${source.url}')
              .toList()
            ..sort(),
          metadata.sources.toList()..sort(),
        )) {
      return null;
    }
    return entry(care.className);
  }
}
