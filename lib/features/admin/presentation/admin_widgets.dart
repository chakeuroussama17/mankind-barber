import 'package:flutter/material.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_spacing.dart';

/// Titled group of form fields on admin screens.
class AdminSection extends StatelessWidget {
  const AdminSection({super.key, required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(title, style: context.text.titleMedium),
          AppSpacing.gapSm,
          ...children,
        ],
      ),
    );
  }
}

/// English + Malay text fields for one piece of user-facing content.
class BilingualFields extends StatelessWidget {
  const BilingualFields({
    super.key,
    required this.en,
    required this.ms,
    required this.label,
    this.maxLines = 1,
    this.requiredEn = false,
  });

  final TextEditingController en;
  final TextEditingController ms;
  final String label;
  final int maxLines;
  final bool requiredEn;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      children: [
        TextFormField(
          controller: en,
          maxLines: maxLines,
          decoration: InputDecoration(labelText: '$label · English'),
          validator: requiredEn
              ? (v) =>
                    (v == null || v.trim().isEmpty) ? l10n.fieldRequired : null
              : null,
        ),
        AppSpacing.gapSm,
        TextFormField(
          controller: ms,
          maxLines: maxLines,
          decoration: InputDecoration(
            labelText: '$label · Bahasa Melayu',
            helperText: l10n.malayFallbackHint,
          ),
        ),
      ],
    );
  }
}

/// Builds the `{en, ms}` map stored in Firestore (empty Malay is omitted so
/// the app falls back to English).
Map<String, String> bilingual(
  TextEditingController en,
  TextEditingController ms,
) => {
  'en': en.text.trim(),
  if (ms.text.trim().isNotEmpty) 'ms': ms.text.trim(),
};

/// "−  5  +" integer stepper row.
class StepperRow extends StatelessWidget {
  const StepperRow({
    super.key,
    required this.label,
    required this.value,
    required this.display,
    required this.onChanged,
    this.min = 0,
    this.max = 999,
    this.step = 1,
  });

  final String label;
  final int value;
  final String display;
  final ValueChanged<int> onChanged;
  final int min;
  final int max;
  final int step;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.xxs,
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: context.text.bodyMedium?.copyWith(color: p.textPrimary),
              ),
            ),
            IconButton(
              onPressed: value - step >= min
                  ? () => onChanged(value - step)
                  : null,
              icon: const Icon(Icons.remove_circle_outline_rounded),
            ),
            SizedBox(
              width: 72,
              child: Text(
                display,
                textAlign: TextAlign.center,
                style: context.text.titleSmall?.copyWith(color: p.gold),
              ),
            ),
            IconButton(
              onPressed: value + step <= max
                  ? () => onChanged(value + step)
                  : null,
              icon: const Icon(Icons.add_circle_outline_rounded),
            ),
          ],
        ),
      ),
    );
  }
}
