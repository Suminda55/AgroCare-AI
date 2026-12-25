import '../models/scan_history.dart';
import 'app_strings.dart';
import 'disease_localization.dart';

String localizedScanLabel(AppStrings strings, ScanHistoryEntry scan) {
  if (strings.language == 'en') return scan.displayName;
  if (scan.status == ScanPredictionStatus.unclassified) {
    if (scan.displayName == 'Not analyzed yet') {
      return strings.t('mobile.history_not_analyzed');
    }
    return scan.displayName;
  }
  return DiseaseLocalization(strings.language)
      .label(scan.diseaseName, scan.displayName);
}

bool scanTranslationMissing(AppStrings strings, ScanHistoryEntry scan) {
  final localization = DiseaseLocalization(strings.language);
  return localization.isNativeLanguage &&
      scan.status != ScanPredictionStatus.unclassified &&
      localization.entry(scan.diseaseName) == null;
}
