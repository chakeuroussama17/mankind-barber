import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/widgets/brand.dart';
import '../../../core/format/formatters.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/models/localized_text.dart';
import '../../../core/router/routes.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/state_views.dart';
import '../../auth/application/session.dart';
import '../../catalog/domain/barber.dart';
import '../../catalog/domain/working_hours.dart';
import '../../catalog/presentation/widgets/catalog_widgets.dart';
import '../../staff/application/staff_providers.dart';
import '../../staff/data/staff_repository.dart';
import 'admin_widgets.dart';

class AdminBarbersScreen extends ConsumerWidget {
  const AdminBarbersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final p = context.palette;
    final invites = ref.watch(invitesProvider).value ?? const {};

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.adminBarbers),
        actions: const [AppBarLogo()],
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: p.gold,
        foregroundColor: p.onGold,
        onPressed: () => context.push(Routes.adminBarber('new')),
        icon: const Icon(Icons.add_rounded),
        label: Text(l10n.newBarber),
      ),
      body: AsyncValueView<List<Barber>>(
        value: ref.watch(allBarbersProvider),
        onRetry: () => ref.invalidate(allBarbersProvider),
        data: (barbers) => ListView.separated(
          padding: AppSpacing.screen.copyWith(top: AppSpacing.sm, bottom: 120),
          itemCount: barbers.length,
          separatorBuilder: (_, _) => AppSpacing.gapXs,
          itemBuilder: (_, i) {
            final b = barbers[i];
            final pendingInvite = invites.entries
                .where(
                  (e) =>
                      e.value['barberId'] == b.id &&
                      e.value['status'] == 'pending',
                )
                .firstOrNull;
            final (accessIcon, accessText, accessColor) = b.userId != null
                ? (Icons.verified_user_outlined, l10n.accountLinked, p.success)
                : pendingInvite != null
                ? (
                    Icons.mark_email_unread_outlined,
                    l10n.invitePending(pendingInvite.key),
                    p.warning,
                  )
                : (Icons.no_accounts_outlined, l10n.noAppAccess, p.textMuted);
            return Opacity(
              opacity: b.active ? 1 : 0.55,
              child: Card(
                clipBehavior: Clip.antiAlias,
                child: ListTile(
                  contentPadding: const EdgeInsets.all(AppSpacing.sm),
                  leading: BarberAvatar(
                    barber: b,
                    size: 52,
                    fontSize: 18,
                    borderRadius: const BorderRadius.all(
                      Radius.circular(AppRadius.sm),
                    ),
                  ),
                  title: Row(
                    children: [
                      Flexible(
                        child: Text(b.name, style: context.text.titleSmall),
                      ),
                      if (!b.active) ...[
                        AppSpacing.gapXs,
                        Text(
                          '· ${l10n.hiddenLabel}',
                          style: context.text.bodySmall,
                        ),
                      ],
                    ],
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.servicesCount(b.serviceIds.length),
                        style: context.text.bodySmall,
                      ),
                      Row(
                        children: [
                          Icon(accessIcon, size: 14, color: accessColor),
                          const SizedBox(width: AppSpacing.xxs),
                          Flexible(
                            child: Text(
                              accessText,
                              overflow: TextOverflow.ellipsis,
                              style: context.text.bodySmall?.copyWith(
                                color: accessColor,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => context.push(Routes.adminBarber(b.id)),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

/// Create or edit a barber; also handles the app-access invite.
class AdminBarberEditScreen extends ConsumerStatefulWidget {
  const AdminBarberEditScreen({super.key, required this.barberId});

  /// 'new' to create.
  final String barberId;

  @override
  ConsumerState<AdminBarberEditScreen> createState() =>
      _AdminBarberEditScreenState();
}

class _AdminBarberEditScreenState extends ConsumerState<AdminBarberEditScreen> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _bioEn = TextEditingController();
  final _bioMs = TextEditingController();
  final _photo = TextEditingController();
  final _inviteEmail = TextEditingController();
  Set<String> _services = {};
  bool _active = true;
  bool _loaded = false;
  bool _saving = false;

  bool get _isNew => widget.barberId == 'new';

  @override
  void dispose() {
    for (final c in [_name, _bioEn, _bioMs, _photo, _inviteEmail]) {
      c.dispose();
    }
    super.dispose();
  }

  void _load(Barber? b) {
    if (_loaded) return;
    _loaded = true;
    if (b == null) return;
    _name.text = b.name;
    _bioEn.text = b.bio.values['en'] ?? '';
    _bioMs.text = b.bio.values['ms'] ?? '';
    _photo.text = b.photoUrl ?? '';
    _services = b.serviceIds.toSet();
    _active = b.active;
  }

  Future<void> _save() async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    if (!_form.currentState!.validate()) return;
    if (_services.isEmpty) {
      messenger.showSnackBar(
        SnackBar(content: Text(l10n.pickAtLeastOneService)),
      );
      return;
    }
    setState(() => _saving = true);
    final repo = ref.read(staffRepositoryProvider);
    try {
      final data = <String, dynamic>{
        'name': _name.text.trim(),
        'bio': bilingual(_bioEn, _bioMs),
        'photoUrl': _photo.text.trim().isEmpty ? null : _photo.text.trim(),
        'serviceIds': _services.toList(),
        'active': _active,
        if (_isNew) ...{
          'rating': 5.0,
          'ratingCount': 0,
          'daysOff': <String>[],
          'workingHours': _defaultWeek(),
        },
      };
      final id = await repo.saveBarber(_isNew ? null : widget.barberId, data);
      await repo.refreshStartingPrices();
      if (!mounted) return;
      messenger.showSnackBar(SnackBar(content: Text(l10n.saved)));
      if (_isNew) context.pushReplacement(Routes.adminBarber(id));
    } catch (_) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.errorGeneric)));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  /// Tue–Sun 10:00–20:00 with a 13:00 lunch, Monday closed.
  static Map<String, dynamic> _defaultWeek() => {
    for (var wd = 1; wd <= 7; wd++)
      '$wd': wd == 1
          ? {'open': false}
          : {
              'open': true,
              'start': '10:00',
              'end': '20:00',
              'breaks': [
                {'start': '13:00', 'end': '14:00'},
              ],
            },
  };

  Future<void> _invite() async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final email = _inviteEmail.text.trim().toLowerCase();
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.invalidEmail)));
      return;
    }
    await ref
        .read(staffRepositoryProvider)
        .inviteBarber(
          email: email,
          barberId: widget.barberId,
          adminUid: ref.read(currentUserProvider).value?.uid ?? '',
        );
    _inviteEmail.clear();
    messenger.showSnackBar(SnackBar(content: Text(l10n.inviteSent(email))));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final p = context.palette;
    final barbers = ref.watch(allBarbersProvider);
    final services = ref.watch(allServicesProvider).value ?? const [];
    final invites = ref.watch(invitesProvider).value ?? const {};

    if (!_isNew && barbers.isLoading && !barbers.hasValue) {
      return const Scaffold(body: LoadingView());
    }
    final barber = barbers.value
        ?.where((b) => b.id == widget.barberId)
        .firstOrNull;
    _load(barber);
    final pending = invites.entries
        .where(
          (e) =>
              e.value['barberId'] == widget.barberId &&
              e.value['status'] == 'pending',
        )
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(_isNew ? l10n.newBarber : l10n.editBarber),
        actions: const [AppBarLogo()],
      ),
      body: Form(
        key: _form,
        child: ListView(
          padding: AppSpacing.screen.copyWith(bottom: AppSpacing.xl),
          children: [
            AdminSection(
              title: l10n.profileSection,
              children: [
                TextFormField(
                  controller: _name,
                  textCapitalization: TextCapitalization.words,
                  decoration: InputDecoration(labelText: l10n.nameLabel),
                  validator: (v) => (v == null || v.trim().isEmpty)
                      ? l10n.fieldRequired
                      : null,
                ),
                AppSpacing.gapSm,
                BilingualFields(
                  en: _bioEn,
                  ms: _bioMs,
                  label: l10n.bioLabel,
                  maxLines: 2,
                ),
                AppSpacing.gapSm,
                TextFormField(
                  controller: _photo,
                  keyboardType: TextInputType.url,
                  decoration: InputDecoration(
                    labelText: l10n.photoUrlLabel,
                    helperText: l10n.photoUrlHint,
                  ),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  value: _active,
                  activeThumbColor: p.gold,
                  title: Text(l10n.activeLabel),
                  onChanged: (v) => setState(() => _active = v),
                ),
              ],
            ),
            AdminSection(
              title: l10n.servicesOffered,
              children: [
                Wrap(
                  spacing: AppSpacing.xs,
                  runSpacing: AppSpacing.xs,
                  children: [
                    for (final s in services)
                      FilterChip(
                        label: Text(context.tr(s.name)),
                        selected: _services.contains(s.id),
                        selectedColor: p.goldSoft,
                        checkmarkColor: p.gold,
                        side: BorderSide(
                          color: _services.contains(s.id) ? p.gold : p.border,
                        ),
                        onSelected: (v) => setState(
                          () =>
                              v ? _services.add(s.id) : _services.remove(s.id),
                        ),
                      ),
                  ],
                ),
              ],
            ),
            if (!_isNew && barber != null) ...[
              AdminSection(
                title: l10n.workingHours,
                children: [
                  _HoursSummary(schedule: barber.workingHours),
                  AppSpacing.gapXs,
                  OutlinedButton.icon(
                    onPressed: () =>
                        context.push(Routes.adminBarberHours(barber.id)),
                    icon: const Icon(Icons.schedule_rounded),
                    label: Text(l10n.editHours),
                  ),
                ],
              ),
              AdminSection(
                title: l10n.appAccess,
                children: [
                  if (barber.userId != null)
                    _InfoRow(
                      icon: Icons.verified_user_outlined,
                      color: p.success,
                      text: l10n.accountLinked,
                    )
                  else ...[
                    for (final e in pending)
                      _InfoRow(
                        icon: Icons.mark_email_unread_outlined,
                        color: p.warning,
                        text: l10n.invitePending(e.key),
                        trailing: TextButton(
                          onPressed: () => ref
                              .read(staffRepositoryProvider)
                              .revokeInvite(e.key),
                          child: Text(l10n.revoke),
                        ),
                      ),
                    if (pending.isEmpty) ...[
                      TextField(
                        controller: _inviteEmail,
                        keyboardType: TextInputType.emailAddress,
                        decoration: InputDecoration(
                          labelText: l10n.inviteEmail,
                          prefixIcon: const Icon(Icons.mail_outline_rounded),
                        ),
                      ),
                      AppSpacing.gapXs,
                      Text(l10n.inviteHint, style: context.text.bodySmall),
                      AppSpacing.gapSm,
                      OutlinedButton.icon(
                        onPressed: _invite,
                        icon: const Icon(Icons.send_rounded),
                        label: Text(l10n.sendInvite),
                      ),
                    ],
                  ],
                ],
              ),
            ],
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.all(AppSpacing.md),
        child: PrimaryButton(
          label: l10n.save,
          loading: _saving,
          onPressed: _save,
        ),
      ),
    );
  }
}

class _HoursSummary extends StatelessWidget {
  const _HoursSummary({required this.schedule});

  final WeeklySchedule schedule;

  @override
  Widget build(BuildContext context) {
    final open = [
      for (var wd = 1; wd <= 7; wd++)
        if (schedule.forWeekday(wd).isOpen) wd,
    ];
    final days = open.map((wd) => context.weekdayShortOf(wd)).join(' · ');
    return Text(
      days.isEmpty ? context.l10n.closedDay : days,
      style: context.text.bodyMedium,
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.color,
    required this.text,
    this.trailing,
  });

  final IconData icon;
  final Color color;
  final String text;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.xs,
        ),
        child: Row(
          children: [
            Icon(icon, color: color, size: 20),
            AppSpacing.gapSm,
            Expanded(
              child: Text(
                text,
                style: context.text.bodyMedium?.copyWith(color: color),
              ),
            ),
            ?trailing,
          ],
        ),
      ),
    );
  }
}
