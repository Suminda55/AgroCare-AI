import 'package:material_ui/material_ui.dart';

import '../l10n/app_strings.dart';
import '../l10n/disease_localization.dart';

class SupportedCropsCard extends StatelessWidget {
  const SupportedCropsCard({super.key});

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    return Card(
      child: ExpansionTile(
        key: const ValueKey('supportedCrops'),
        leading: const Icon(Icons.eco_outlined),
        title: Text(strings.t('mobile.disease_supported_crops')),
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                strings.t('mobile.disease_crop_diseases'),
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: [
                  for (final crop in supportedCropCatalog.where(
                    (crop) => crop.diseaseClasses > 0,
                  ))
                    Chip(label: Text(crop.name(strings.language))),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                strings.t('mobile.disease_crop_healthy_only'),
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: [
                  for (final crop in supportedCropCatalog.where(
                    (crop) => crop.diseaseClasses == 0,
                  ))
                    Chip(label: Text(crop.name(strings.language))),
                ],
              ),
              const SizedBox(height: 8),
              Text(strings.t('mobile.disease_crop_healthy_note')),
            ],
          ),
        ],
      ),
    );
  }
}
