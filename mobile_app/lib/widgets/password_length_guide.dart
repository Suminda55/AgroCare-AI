import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

class PasswordLengthGuide extends StatelessWidget {
  final TextEditingController controller;

  const PasswordLengthGuide({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<TextEditingValue>(
      valueListenable: controller,
      builder: (context, value, child) {
        final length = value.text.runes.length;

        final valid = length >= 15 && length <= 128;

        final message = length > 128
            ? 'Maximum length is 128 characters.'
            : valid
            ? '$length characters - length requirement met'
            : '$length / 15 minimum characters';

        return Container(
          width: double.infinity,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: const Color(0xFFEFF5EE),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    valid ? Icons.check_circle_outline : Icons.info_outline,
                    size: 18,
                    color: valid ? AppTheme.green : AppTheme.forest,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      message,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: length > 128
                            ? const Color(0xFF9B2424)
                            : AppTheme.forest,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 9),
              const Text(
                'Try a few unrelated words you can remember. '
                'Spaces are allowed. Avoid personal information '
                'and passwords you use elsewhere.',
                style: TextStyle(fontSize: 12),
              ),
            ],
          ),
        );
      },
    );
  }
}
