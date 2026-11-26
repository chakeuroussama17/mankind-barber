import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/widgets/brand.dart';
import '../../../core/format/formatters.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/models/localized_text.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/state_views.dart';
import '../../catalog/application/catalog_providers.dart';
import '../../catalog/domain/shop_settings.dart';
import '../../catalog/presentation/widgets/promo_banner_card.dart';
import '../../staff/data/staff_repository.dart';
import 'admin_widgets.dart';

/// Loyalty, booking rules and the promo banner (settings/app).
class AdminSettingsScreen extends ConsumerWidget {
  const AdminSettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        title: Text(context.l10n.adminSettings),
        actions: const [AppBarLogo()],
      ),
      body: AsyncValueView<ShopSettings>(
        value: ref.watch(shopSettingsProvider),
        onRetry: () => ref.invalidate(shopSettingsProvider),
        data: (s) => _SettingsForm(initial: s),
      ),
    );
  }
}

class _SettingsForm extends ConsumerStatefulWidget {
  const _SettingsForm({required this.initial});

  final ShopSettings initial;

  @override
  ConsumerState<_SettingsForm> createState() => _SettingsFormState();
}

class _SettingsFormState extends ConsumerState<_SettingsForm> {
  late bool _loyaltyOn = widget.initial.loyalty.enabled;
  late int _cuts = widget.initial.loyalty.cutsPerReward;
  late int _percent = widget.initial.loyalty.rewardPercent;
  late int _validity = widget.initial.loyalty.voucherValidityDays;
  late int _notice = widget.initial.minCancelNoticeHours;
  late int _lead = widget.initial.minLeadMinutes;
  late bool _promoOn = widget.initial.promoBanner?.active ?? false;
  late final _titleEn = TextEditingController(
    text: widget.initial.promoBanner?.title.values['en'],
  );
  late final _titleMs = TextEditingController(
    text: widget.initial.promoBanner?.title.values['ms'],
  );
  late final _subEn = TextEditingController(
    text: widget.initial.promoBanner?.subtitle.values['en'],
  );
  late final _subMs = TextEditingController(
    text: widget.initial.promoBanner?.subtitle.values['ms'],
  );
  bool _saving = false;

  @override
  void dispose() {
    for (final c in [_titleEn, _titleMs, _subEn, _subMs]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _saving = true);
    try {
      await ref.read(staffRepositoryProvider).saveSettings({
        'minCancelNoticeHours': _notice,
        'minLeadMinutes': _lead,
        'loyalty': {
          'enabled': _loyaltyOn,
          'cutsPerReward': _cuts,
          'rewardPercent': _percent,
          'voucherValidityDays': _validity,
        },
        'promoBanner': {
          'active': _promoOn,
          'title': bilingual(_titleEn, _titleMs),
          'subtitle': bilingual(_subEn, _subMs),
          'imageUrl': widget.initial.promoBanner?.imageUrl,
        },
      });
      messenger.showSnackBar(SnackBar(content: Text(l10n.saved)));
    } catch (_) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.errorGeneric)));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final p = context.palette;
    PromoBanner preview() => PromoBanner(
      active: true,
      title: LocalizedText(bilingual(_titleEn, _titleMs)),
      subtitle: LocalizedText(bilingual(_subEn, _subMs)),
    );

    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: AppSpacing.screen.copyWith(bottom: AppSpacing.xl),
            children: [
              AdminSection(
                title: l10n.loyaltySection,
                children: [
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    value: _loyaltyOn,
                    activeThumbColor: p.gold,
                    title: Text(l10n.loyaltyEnabled),
                    subtitle: Text(
                      l10n.loyaltyExplain(_cuts, _percent),
                      style: context.text.bodySmall,
                    ),
                    onChanged: (v) => setState(() => _loyaltyOn = v),
                  ),
                  StepperRow(
                    label: l10n.cutsPerReward,
                    value: _cuts,
                    display: '$_cuts',
                    min: 2,
                    max: 20,
                    onChanged: (v) => setState(() => _cuts = v),
                  ),
                  StepperRow(
                    label: l10n.rewardPercent,
                    value: _percent,
                    display: '$_percent%',
                    min: 5,
                    max: 100,
                    step: 5,
                    onChanged: (v) => setState(() => _percent = v),
                  ),
                  StepperRow(
                    label: l10n.voucherValidity,
                    value: _validity,
                    display: l10n.daysCount(_validity),
                    min: 7,
                    max: 365,
                    step: 7,
                    onChanged: (v) => setState(() => _validity = v),
                  ),
                ],
              ),
              AdminSection(
                title: l10n.bookingRules,
                children: [
                  StepperRow(
                    label: l10n.cancelNotice,
                    value: _notice,
                    display: l10n.durationHours(_notice),
                    max: 48,
                    onChanged: (v) => setState(() => _notice = v),
                  ),
                  StepperRow(
                    label: l10n.leadTime,
                    value: _lead,
                    display: _lead == 0 ? '0' : context.duration(_lead),
                    max: 240,
                    step: 15,
                    onChanged: (v) => setState(() => _lead = v),
                  ),
                ],
              ),
              AdminSection(
                title: l10n.promoSection,
                children: [
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    value: _promoOn,
                    activeThumbColor: p.gold,
                    title: Text(l10n.promoActive),
                    onChanged: (v) => setState(() => _promoOn = v),
                  ),
                  BilingualFields(
                    en: _titleEn,
                    ms: _titleMs,
                    label: l10n.promoTitle,
                  ),
                  AppSpacing.gapSm,
                  BilingualFields(
                    en: _subEn,
                    ms: _subMs,
                    label: l10n.promoSubtitle,
                  ),
                  AppSpacing.gapMd,
                  ListenableBuilder(
                    listenable: Listenable.merge([
                      _titleEn,
                      _titleMs,
                      _subEn,
                      _subMs,
                    ]),
                    builder: (_, _) => Opacity(
                      opacity: _promoOn ? 1 : 0.4,
                      child: PromoBannerCard(banner: preview()),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        SafeArea(
          minimum: const EdgeInsets.all(AppSpacing.md),
          child: PrimaryButton(
            label: l10n.save,
            loading: _saving,
            onPressed: _save,
          ),
        ),
      ],
    );
  }
}
