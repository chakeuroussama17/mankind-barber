import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../l10n/l10n.dart';
import '../l10n/locale_controller.dart';
import '../theme/app_palette.dart';
import '../theme/app_spacing.dart';

/// Compact "EN | BM" pill toggle.
class LanguageSwitcher extends ConsumerWidget {
  const LanguageSwitcher({super.key});

  static const _options = [
    (LocaleController.english, 'EN'),
    (LocaleController.malay, 'BM'),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.palette;
    final current = ref.watch(localeProvider);
    return Semantics(
      label: context.l10n.language,
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.xxs),
        decoration: BoxDecoration(
          color: p.surface,
          borderRadius: AppRadius.pillAll,
          border: Border.all(color: p.border),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final (locale, label) in _options)
              GestureDetector(
                onTap: () =>
                    ref.read(localeProvider.notifier).setLocale(locale),
                child: AnimatedContainer(
                  duration: AppDurations.medium,
                  curve: Curves.easeOutCubic,
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.sm,
                    vertical: AppSpacing.xxs + 2,
                  ),
                  decoration: BoxDecoration(
                    color: current == locale ? p.gold : Colors.transparent,
                    borderRadius: AppRadius.pillAll,
                  ),
                  child: Text(
                    label,
                    style: context.text.labelMedium?.copyWith(
                      color: current == locale ? p.onGold : p.textSecondary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
