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
import '../../auth/data/user_repository.dart';
import '../../auth/domain/app_user.dart';
import '../application/loyalty_providers.dart';
import '../domain/voucher.dart';
import 'voucher_widgets.dart';

/// Client profile: identity, loyalty progress, vouchers, settings.
class ClientProfileScreen extends ConsumerStatefulWidget {
  const ClientProfileScreen({super.key});

  @override
  ConsumerState<ClientProfileScreen> createState() =>
      _ClientProfileScreenState();
}

class _ClientProfileScreenState extends ConsumerState<ClientProfileScreen> {
  bool _showHistory = false;

  Future<void> _edit(AppUser u) async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final name = TextEditingController(text: u.name);
    final phone = TextEditingController(text: u.phone ?? '');
    final ok = await showDialog<bool>(
      context: context,
      builder: (d) => AlertDialog(
        title: Text(l10n.editProfile),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: name,
              textCapitalization: TextCapitalization.words,
              decoration: InputDecoration(labelText: l10n.nameLabel),
            ),
            AppSpacing.gapSm,
            TextField(
              controller: phone,
              keyboardType: TextInputType.phone,
              decoration: InputDecoration(
                labelText: l10n.phoneLabel,
                hintText: '+60 12-345 6789',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(d, false),
            child: Text(l10n.keepBooking),
          ),
          TextButton(
            onPressed: () => Navigator.pop(d, true),
            child: Text(l10n.save),
          ),
        ],
      ),
    );
    if (ok == true && name.text.trim().isNotEmpty) {
      await ref
          .read(userRepositoryProvider)
          .updateProfile(u.uid, name: name.text, phone: phone.text);
      messenger.showSnackBar(SnackBar(content: Text(l10n.saved)));
    }
    name.dispose();
    phone.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final p = context.palette;
    final user = ref.watch(currentUserProvider);
    final vouchers = ref.watch(myVouchersProvider);
    final signingOut = ref.watch(authControllerProvider).isLoading;
    final now = DateTime.now();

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
            padding: AppSpacing.screen.copyWith(
              top: AppSpacing.sm,
              bottom: 160,
            ),
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: 30,
                    backgroundColor: p.goldSoft,
                    child: Text(
                      u.name.isEmpty ? '?' : u.name[0].toUpperCase(),
                      style: context.text.titleLarge?.copyWith(color: p.gold),
                    ),
                  ),
                  AppSpacing.gapMd,
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          u.name.isEmpty ? u.email : u.name,
                          style: context.text.titleMedium,
                        ),
                        Text(u.email, style: context.text.bodySmall),
                        Text(
                          u.phone ?? l10n.addPhoneHint,
                          style: context.text.bodySmall?.copyWith(
                            color: u.phone == null ? p.gold : null,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: l10n.editProfile,
                    onPressed: () => _edit(u),
                    icon: const Icon(Icons.edit_outlined),
                  ),
                ],
              ),
              AppSpacing.gapLg,
              LoyaltyCard(completedCuts: u.completedCuts),
              AppSpacing.gapLg,
              Row(
                children: [
                  Expanded(
                    child: Text(
                      l10n.myVouchers,
                      style: context.text.titleMedium,
                    ),
                  ),
                  TextButton(
                    onPressed: () =>
                        setState(() => _showHistory = !_showHistory),
                    child: Text(
                      _showHistory ? l10n.showActive : l10n.showHistory,
                    ),
                  ),
                ],
              ),
              AsyncValueView<List<Voucher>>(
                value: vouchers,
                loading: const SizedBox(height: 80, child: LoadingView()),
                data: (all) {
                  final list = all.where((v) {
                    final s = v.effectiveStatus(now);
                    final current =
                        s == VoucherStatus.active ||
                        s == VoucherStatus.reserved;
                    return _showHistory ? !current : current;
                  }).toList();
                  if (list.isEmpty) {
                    return Padding(
                      padding: const EdgeInsets.symmetric(
                        vertical: AppSpacing.md,
                      ),
                      child: Text(
                        _showHistory ? l10n.noVoucherHistory : l10n.noVouchers,
                        style: context.text.bodyMedium,
                      ),
                    );
                  }
                  return Column(
                    children: [
                      for (final v in list) ...[
                        VoucherTicket(voucher: v),
                        AppSpacing.gapXs,
                      ],
                    ],
                  );
                },
              ),
              AppSpacing.gapLg,
              Card(
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.translate_rounded),
                      title: Text(l10n.language),
                      trailing: const LanguageSwitcher(),
                    ),
                    const Divider(
                      indent: AppSpacing.md,
                      endIndent: AppSpacing.md,
                    ),
                    ListTile(
                      leading: const Icon(Icons.credit_card_rounded),
                      title: Text(l10n.payOnline),
                      subtitle: Text(
                        l10n.payOnlineSoonDetail,
                        style: context.text.bodySmall,
                      ),
                      trailing: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.xs,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: p.goldSoft,
                          borderRadius: AppRadius.pillAll,
                        ),
                        child: Text(
                          l10n.comingSoon,
                          style: context.text.labelSmall?.copyWith(
                            color: p.gold,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              AppSpacing.gapLg,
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
