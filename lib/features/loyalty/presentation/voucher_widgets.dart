import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/format/formatters.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_spacing.dart';
import '../../catalog/application/catalog_providers.dart';
import '../domain/loyalty_rules.dart';
import '../domain/voucher.dart';

/// Row of scissor dots: filled for cuts done in the current cycle.
class LoyaltyDots extends StatelessWidget {
  const LoyaltyDots({
    super.key,
    required this.done,
    required this.total,
    this.size = 26,
  });

  final int done;
  final int total;
  final double size;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final small = size < 16;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < total.clamp(0, 12); i++)
          Padding(
            padding: EdgeInsets.symmetric(horizontal: small ? 1.5 : 3),
            child: AnimatedContainer(
              duration: AppDurations.slow,
              width: size,
              height: size,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: i < done ? p.gold : Colors.transparent,
                border: Border.all(
                  color: i < done ? p.gold : p.surfaceHighest,
                  width: 1.5,
                ),
              ),
              child: small
                  ? null
                  : Icon(
                      Icons.content_cut_rounded,
                      size: size * 0.5,
                      color: i < done ? p.onGold : p.textMuted,
                    ),
            ),
          ),
      ],
    );
  }
}

/// Gold-bordered card: "3 of 5 cuts · 2 more to unlock 20% off".
class LoyaltyCard extends ConsumerWidget {
  const LoyaltyCard({super.key, required this.completedCuts});

  final int completedCuts;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.palette;
    final l10n = context.l10n;
    final loyalty = ref.watch(shopSettingsProvider).value?.loyalty;
    final perReward = loyalty?.cutsPerReward ?? 5;
    final percent = loyalty?.rewardPercent ?? 20;
    final progress = LoyaltyRules.progress(completedCuts, perReward);

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        borderRadius: AppRadius.card,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [p.surfaceHigh, p.surface],
        ),
        border: Border.all(color: p.gold.withValues(alpha: 0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.workspace_premium_rounded, color: p.gold),
              AppSpacing.gapXs,
              Expanded(
                child: Text(
                  l10n.loyaltyCardTitle,
                  style: context.text.titleMedium,
                ),
              ),
              Text(
                l10n.cutsCount(completedCuts),
                style: context.text.bodySmall,
              ),
            ],
          ),
          AppSpacing.gapMd,
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: LoyaltyDots(done: progress.done, total: perReward),
          ),
          AppSpacing.gapSm,
          Text(
            l10n.cutsProgress(progress.done, perReward),
            style: context.text.titleSmall?.copyWith(color: p.gold),
          ),
          Text(
            l10n.rewardRemaining(progress.remaining, percent),
            style: context.text.bodySmall,
          ),
        ],
      ),
    );
  }
}

/// Ticket-shaped voucher: big "20% OFF", code (tap to copy), expiry, status.
class VoucherTicket extends StatelessWidget {
  const VoucherTicket({
    super.key,
    required this.voucher,
    this.selected = false,
    this.onTap,
  });

  final Voucher voucher;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final l10n = context.l10n;
    final lang = Localizations.localeOf(context).languageCode;
    final status = voucher.effectiveStatus(DateTime.now());
    final usable = status == VoucherStatus.active;
    final (statusText, statusColor) = switch (status) {
      VoucherStatus.active => (
        l10n.expiresOn(Formatters.longDate(voucher.expiresAt, lang)),
        p.textSecondary,
      ),
      VoucherStatus.reserved => (l10n.voucherReserved, p.warning),
      VoucherStatus.used => (l10n.voucherUsed, p.textMuted),
      VoucherStatus.expired => (l10n.voucherExpired, p.textMuted),
    };

    return Opacity(
      opacity: usable || status == VoucherStatus.reserved ? 1 : 0.5,
      child: Material(
        color: selected ? p.goldSoft : p.surface,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadius.card,
          side: BorderSide(
            color: selected ? p.gold : p.border,
            width: selected ? 1.5 : 1,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: IntrinsicHeight(
            child: Row(
              children: [
                Container(
                  width: 92,
                  color: usable ? p.gold : p.surfaceHighest,
                  alignment: Alignment.center,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        '${voucher.percent}%',
                        style: context.text.headlineSmall?.copyWith(
                          color: usable ? p.onGold : p.textSecondary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        l10n.offLabel,
                        style: context.text.labelSmall?.copyWith(
                          color: usable ? p.onGold : p.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.sm),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          voucher.source == VoucherSource.loyalty
                              ? l10n.loyaltyReward
                              : l10n.giftFromShop,
                          style: context.text.titleSmall,
                        ),
                        GestureDetector(
                          onTap: () {
                            Clipboard.setData(
                              ClipboardData(text: voucher.code),
                            );
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text(l10n.codeCopied)),
                            );
                          },
                          child: Text(
                            voucher.code,
                            style: context.text.labelLarge?.copyWith(
                              color: p.gold,
                              letterSpacing: 1.2,
                            ),
                          ),
                        ),
                        Text(
                          statusText,
                          style: context.text.bodySmall?.copyWith(
                            color: statusColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                if (onTap != null)
                  Padding(
                    padding: const EdgeInsets.only(right: AppSpacing.sm),
                    child: Icon(
                      selected
                          ? Icons.check_circle_rounded
                          : Icons.radio_button_off_rounded,
                      color: selected ? p.gold : p.textMuted,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
