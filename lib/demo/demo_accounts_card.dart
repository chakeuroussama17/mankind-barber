import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/l10n/l10n.dart';
import '../core/theme/app_palette.dart';
import '../core/theme/app_spacing.dart';
import '../features/auth/domain/app_user.dart';
import 'demo_backend.dart';

/// Demo-mode only: tap an account to fill the login form.
class DemoAccountsCard extends ConsumerWidget {
  const DemoAccountsCard({super.key, required this.onPick});

  final void Function(String email, String password) onPick;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.palette;
    final l10n = context.l10n;
    final accounts = ref.watch(demoAccountsProvider);
    if (accounts.isEmpty) return const SizedBox.shrink();

    String roleLabel(UserRole r) => switch (r) {
      UserRole.admin => l10n.roleAdmin,
      UserRole.barber => l10n.roleBarber,
      UserRole.client => l10n.roleClient,
    };

    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.lg),
      padding: const EdgeInsets.all(AppSpacing.sm),
      decoration: BoxDecoration(
        color: p.goldSoft,
        borderRadius: AppRadius.card,
        border: Border.all(color: p.gold.withValues(alpha: 0.4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.demoModeHint,
            style: context.text.labelSmall?.copyWith(color: p.gold),
          ),
          AppSpacing.gapXs,
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: [
              for (final a in accounts)
                ActionChip(
                  label: Text(
                    '${roleLabel(a.role)} · ${a.name.split(' ').first}',
                  ),
                  backgroundColor: p.surface,
                  side: BorderSide(color: p.border),
                  onPressed: () => onPick(a.email, a.password),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
