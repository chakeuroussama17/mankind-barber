import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/widgets/brand.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/language_switcher.dart';
import '../../../core/widgets/state_views.dart';
import '../../auth/application/auth_controller.dart';
import '../../auth/application/session.dart';
import '../../auth/domain/app_user.dart';

/// Minimal profile for Phase 1 (identity, role, sign out). The full client
/// profile (cuts, rewards, vouchers) arrives in Phase 5.
class AccountScreen extends ConsumerWidget {
  const AccountScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final user = ref.watch(currentUserProvider);
    final signingOut = ref.watch(authControllerProvider).isLoading;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.navProfile),
        actions: const [AppBarLogo()],
      ),
      body: AsyncValueView<AppUser?>(
        value: user,
        onRetry: () => ref.invalidate(currentUserProvider),
        data: (u) {
          if (u == null) return const LoadingView();
          return ListView(
            padding: AppSpacing.screen.add(
              const EdgeInsets.only(top: AppSpacing.md, bottom: 120),
            ),
            children: [
              _Header(user: u),
              AppSpacing.gapMd,
              Card(
                child: ListTile(
                  leading: const Icon(Icons.translate_rounded),
                  title: Text(l10n.language),
                  trailing: const LanguageSwitcher(),
                ),
              ),
              AppSpacing.gapXl,
              SecondaryButton(
                label: l10n.signOut,
                loading: signingOut,
                icon: const Icon(Icons.logout_rounded, size: 20),
                onPressed: () =>
                    ref.read(authControllerProvider.notifier).signOut(),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.user});

  final AppUser user;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final l10n = context.l10n;
    final roleLabel = switch (user.role) {
      UserRole.client => l10n.roleClient,
      UserRole.barber => l10n.roleBarber,
      UserRole.admin => l10n.roleAdmin,
    };
    final initial = user.name.isNotEmpty ? user.name[0].toUpperCase() : '?';

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Row(
          children: [
            CircleAvatar(
              radius: 30,
              backgroundColor: p.goldSoft,
              foregroundImage: user.photoUrl != null
                  ? NetworkImage(user.photoUrl!)
                  : null,
              child: Text(
                initial,
                style: context.text.titleLarge?.copyWith(color: p.gold),
              ),
            ),
            AppSpacing.gapMd,
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    user.name.isEmpty ? user.email : user.name,
                    style: context.text.titleMedium,
                  ),
                  Text(user.email, style: context.text.bodySmall),
                  if (user.phone != null)
                    Text(user.phone!, style: context.text.bodySmall),
                  AppSpacing.gapXs,
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.sm,
                      vertical: AppSpacing.xxs,
                    ),
                    decoration: BoxDecoration(
                      color: p.goldSoft,
                      borderRadius: AppRadius.pillAll,
                    ),
                    child: Text(
                      roleLabel,
                      style: context.text.labelSmall?.copyWith(color: p.gold),
                    ),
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
