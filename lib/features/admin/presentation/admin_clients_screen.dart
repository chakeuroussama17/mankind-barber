import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/widgets/brand.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/state_views.dart';
import '../../auth/application/session.dart';
import '../../auth/domain/app_user.dart';
import '../../catalog/application/catalog_providers.dart';
import '../../loyalty/application/loyalty_providers.dart';
import '../../loyalty/domain/loyalty_rules.dart';
import '../../loyalty/presentation/voucher_widgets.dart';
import '../../staff/application/staff_providers.dart';
import '../../staff/data/staff_repository.dart';

class AdminClientsScreen extends ConsumerStatefulWidget {
  const AdminClientsScreen({super.key});

  @override
  ConsumerState<AdminClientsScreen> createState() => _AdminClientsScreenState();
}

class _AdminClientsScreenState extends ConsumerState<AdminClientsScreen> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final loyalty = ref.watch(shopSettingsProvider).value?.loyalty;
    final perReward = loyalty?.cutsPerReward ?? 5;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.adminClients),
        actions: const [AppBarLogo()],
      ),
      body: Column(
        children: [
          Padding(
            padding: AppSpacing.screen,
            child: TextField(
              onChanged: (v) => setState(() => _query = v.trim().toLowerCase()),
              decoration: InputDecoration(
                hintText: l10n.searchClients,
                prefixIcon: const Icon(Icons.search_rounded),
              ),
            ),
          ),
          AppSpacing.gapSm,
          Expanded(
            child: AsyncValueView<List<AppUser>>(
              value: ref.watch(clientsProvider),
              onRetry: () => ref.invalidate(clientsProvider),
              data: (all) {
                final clients = all
                    .where(
                      (c) =>
                          _query.isEmpty ||
                          c.name.toLowerCase().contains(_query) ||
                          c.email.toLowerCase().contains(_query) ||
                          (c.phone ?? '').contains(_query),
                    )
                    .toList();
                if (clients.isEmpty) {
                  return EmptyView(
                    icon: Icons.people_outline_rounded,
                    title: l10n.searchEmptyTitle,
                  );
                }
                return ListView.separated(
                  padding: AppSpacing.screen.copyWith(bottom: 120),
                  itemCount: clients.length,
                  separatorBuilder: (_, _) => AppSpacing.gapXs,
                  itemBuilder: (_, i) =>
                      _ClientTile(client: clients[i], perReward: perReward),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _ClientTile extends StatelessWidget {
  const _ClientTile({required this.client, required this.perReward});

  final AppUser client;
  final int perReward;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final l10n = context.l10n;
    final progress = LoyaltyRules.progress(client.completedCuts, perReward);
    return Card(
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.xxs,
        ),
        leading: CircleAvatar(
          backgroundColor: p.goldSoft,
          child: Text(
            client.name.isEmpty ? '?' : client.name[0].toUpperCase(),
            style: context.text.titleSmall?.copyWith(color: p.gold),
          ),
        ),
        title: Text(
          client.name.isEmpty ? client.email : client.name,
          style: context.text.titleSmall,
        ),
        subtitle: Text(
          '${l10n.cutsCount(client.completedCuts)} · ${l10n.nextRewardIn(progress.remaining)}',
          style: context.text.bodySmall,
        ),
        trailing: LoyaltyDots(done: progress.done, total: perReward, size: 8),
        onTap: () => showModalBottomSheet<void>(
          context: context,
          isScrollControlled: true,
          showDragHandle: true,
          builder: (_) => _ClientSheet(client: client),
        ),
      ),
    );
  }
}

class _ClientSheet extends ConsumerStatefulWidget {
  const _ClientSheet({required this.client});

  final AppUser client;

  @override
  ConsumerState<_ClientSheet> createState() => _ClientSheetState();
}

class _ClientSheetState extends ConsumerState<_ClientSheet> {
  int _percent = 20;
  int _days = 30;
  bool _giving = false;

  Future<void> _give() async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _giving = true);
    try {
      final code = await ref
          .read(staffRepositoryProvider)
          .giveVoucher(
            clientId: widget.client.uid,
            percent: _percent,
            validDays: _days,
            adminUid: ref.read(currentUserProvider).value?.uid ?? '',
          );
      messenger.showSnackBar(
        SnackBar(content: Text(l10n.voucherGiven(code, widget.client.name))),
      );
    } catch (_) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.errorGeneric)));
    } finally {
      if (mounted) setState(() => _giving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final l10n = context.l10n;
    final c = widget.client;
    final vouchers = ref.watch(clientVouchersProvider(c.uid));

    Widget choice<T>(
      T value,
      T selected,
      String label,
      ValueChanged<T> onTap,
    ) => ChoiceChip(
      label: Text(label),
      selected: value == selected,
      showCheckmark: false,
      selectedColor: p.gold,
      labelStyle: context.text.labelMedium?.copyWith(
        color: value == selected ? p.onGold : p.textSecondary,
      ),
      onSelected: (_) => setState(() => onTap(value)),
    );

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.75,
      maxChildSize: 0.92,
      builder: (_, controller) => ListView(
        controller: controller,
        padding: AppSpacing.screen.copyWith(bottom: AppSpacing.xl),
        children: [
          Text(
            c.name.isEmpty ? c.email : c.name,
            style: context.text.titleLarge,
          ),
          Text(c.email, style: context.text.bodySmall),
          if (c.phone != null) Text(c.phone!, style: context.text.bodySmall),
          AppSpacing.gapMd,
          LoyaltyCard(completedCuts: c.completedCuts),
          AppSpacing.gapLg,
          Text(l10n.giveVoucher, style: context.text.titleMedium),
          AppSpacing.gapSm,
          Wrap(
            spacing: AppSpacing.xs,
            children: [
              for (final v in [10, 15, 20, 30, 50])
                choice(v, _percent, l10n.percentOff(v), (x) => _percent = x),
            ],
          ),
          AppSpacing.gapSm,
          Text(l10n.validFor, style: context.text.bodySmall),
          AppSpacing.gapXs,
          Wrap(
            spacing: AppSpacing.xs,
            children: [
              for (final d in [7, 30, 90])
                choice(d, _days, l10n.daysCount(d), (x) => _days = x),
            ],
          ),
          AppSpacing.gapMd,
          PrimaryButton(
            label: l10n.giveVoucher,
            loading: _giving,
            icon: const Icon(Icons.card_giftcard_rounded, size: 20),
            onPressed: _give,
          ),
          AppSpacing.gapLg,
          Text(l10n.myVouchers, style: context.text.titleMedium),
          AppSpacing.gapSm,
          AsyncValueView(
            value: vouchers,
            data: (list) => list.isEmpty
                ? Text(l10n.noVouchersAdmin, style: context.text.bodyMedium)
                : Column(
                    children: [
                      for (final v in list) ...[
                        VoucherTicket(voucher: v),
                        AppSpacing.gapXs,
                      ],
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}
