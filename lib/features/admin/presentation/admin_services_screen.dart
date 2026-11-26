import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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
import '../../catalog/domain/service.dart';
import '../../catalog/presentation/widgets/service_widgets.dart';
import '../../staff/application/staff_providers.dart';
import '../../staff/data/staff_repository.dart';
import 'admin_widgets.dart';

class AdminServicesScreen extends ConsumerWidget {
  const AdminServicesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final p = context.palette;
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.adminServices),
        actions: const [AppBarLogo()],
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: p.gold,
        foregroundColor: p.onGold,
        onPressed: () => context.push(Routes.adminService('new')),
        icon: const Icon(Icons.add_rounded),
        label: Text(l10n.newService),
      ),
      body: AsyncValueView<List<Service>>(
        value: ref.watch(allServicesProvider),
        onRetry: () => ref.invalidate(allServicesProvider),
        data: (services) => ListView.separated(
          padding: AppSpacing.screen.copyWith(top: AppSpacing.sm, bottom: 120),
          itemCount: services.length,
          separatorBuilder: (_, _) => AppSpacing.gapXs,
          itemBuilder: (_, i) {
            final s = services[i];
            return Opacity(
              opacity: s.active ? 1 : 0.55,
              child: ServiceListTile(
                service: s,
                onTap: () => context.push(Routes.adminService(s.id)),
              ),
            );
          },
        ),
      ),
    );
  }
}

class AdminServiceEditScreen extends ConsumerStatefulWidget {
  const AdminServiceEditScreen({super.key, required this.serviceId});

  /// 'new' to create.
  final String serviceId;

  @override
  ConsumerState<AdminServiceEditScreen> createState() =>
      _AdminServiceEditScreenState();
}

class _AdminServiceEditScreenState
    extends ConsumerState<AdminServiceEditScreen> {
  static const _icons = [
    'content_cut',
    'gradient',
    'face',
    'auto_awesome',
    'spa',
    'child_care',
    'water_drop',
    'visibility',
    'palette',
    'waves',
  ];

  final _form = GlobalKey<FormState>();
  final _nameEn = TextEditingController();
  final _nameMs = TextEditingController();
  final _descEn = TextEditingController();
  final _descMs = TextEditingController();
  final _price = TextEditingController();
  final _image = TextEditingController();
  int _duration = 30;
  String _icon = 'content_cut';
  bool _active = true;
  bool _loaded = false;
  bool _saving = false;

  bool get _isNew => widget.serviceId == 'new';

  @override
  void dispose() {
    for (final c in [_nameEn, _nameMs, _descEn, _descMs, _price, _image]) {
      c.dispose();
    }
    super.dispose();
  }

  void _load(Service? s) {
    if (_loaded) return;
    _loaded = true;
    if (s == null) return;
    _nameEn.text = s.name.values['en'] ?? '';
    _nameMs.text = s.name.values['ms'] ?? '';
    _descEn.text = s.description.values['en'] ?? '';
    _descMs.text = s.description.values['ms'] ?? '';
    _price.text = (s.priceCents / 100).toStringAsFixed(
      s.priceCents % 100 == 0 ? 0 : 2,
    );
    _image.text = s.imageUrl ?? '';
    _duration = s.durationMinutes;
    _icon = s.iconKey ?? 'content_cut';
    _active = s.active;
  }

  int? get _priceCents {
    final v = double.tryParse(_price.text.trim().replaceAll(',', '.'));
    if (v == null || v <= 0 || v > 10000) return null;
    return (v * 100).round();
  }

  Future<void> _save() async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    if (!_form.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      await ref
          .read(staffRepositoryProvider)
          .saveService(_isNew ? null : widget.serviceId, {
            'name': bilingual(_nameEn, _nameMs),
            'description': bilingual(_descEn, _descMs),
            'priceCents': _priceCents,
            'durationMinutes': _duration,
            'icon': _icon,
            'imageUrl': _image.text.trim().isEmpty ? null : _image.text.trim(),
            'active': _active,
          });
      if (!mounted) return;
      messenger.showSnackBar(SnackBar(content: Text(l10n.saved)));
      context.pop();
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
    final services = ref.watch(allServicesProvider);
    if (!_isNew && !services.hasValue) {
      return const Scaffold(body: LoadingView());
    }
    _load(services.value?.where((s) => s.id == widget.serviceId).firstOrNull);

    final preview = Service(
      id: 'preview',
      name: LocalizedText(bilingual(_nameEn, _nameMs)),
      priceCents: _priceCents ?? 0,
      durationMinutes: _duration,
      iconKey: _icon,
      imageUrl: _image.text.trim().isEmpty ? null : _image.text.trim(),
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(_isNew ? l10n.newService : l10n.editService),
        actions: const [AppBarLogo()],
      ),
      body: Form(
        key: _form,
        onChanged: () => setState(() {}),
        child: ListView(
          padding: AppSpacing.screen.copyWith(bottom: AppSpacing.xl),
          children: [
            SizedBox(
              height: 120,
              child: ServiceArt(
                service: preview,
                iconSize: 48,
                borderRadius: AppRadius.card,
              ),
            ),
            AppSpacing.gapLg,
            AdminSection(
              title: l10n.profileSection,
              children: [
                BilingualFields(
                  en: _nameEn,
                  ms: _nameMs,
                  label: l10n.nameLabel,
                  requiredEn: true,
                ),
                AppSpacing.gapSm,
                BilingualFields(
                  en: _descEn,
                  ms: _descMs,
                  label: l10n.descriptionLabel,
                  maxLines: 3,
                ),
              ],
            ),
            AdminSection(
              title: l10n.priceAndTime,
              children: [
                TextFormField(
                  controller: _price,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
                  ],
                  decoration: InputDecoration(
                    labelText: l10n.priceLabel,
                    prefixText: 'RM ',
                  ),
                  validator: (_) =>
                      _priceCents == null ? l10n.invalidPrice : null,
                ),
                AppSpacing.gapSm,
                StepperRow(
                  label: l10n.durationLabel,
                  value: _duration,
                  display: context.duration(_duration),
                  min: 15,
                  max: 240,
                  step: 15,
                  onChanged: (v) => setState(() => _duration = v),
                ),
              ],
            ),
            AdminSection(
              title: l10n.pictureSection,
              children: [
                Wrap(
                  spacing: AppSpacing.xs,
                  runSpacing: AppSpacing.xs,
                  children: [
                    for (final key in _icons)
                      ChoiceChip(
                        label: Icon(
                          ServiceArt.iconFor(key),
                          size: 20,
                          color: key == _icon ? p.onGold : p.gold,
                        ),
                        selected: key == _icon,
                        showCheckmark: false,
                        selectedColor: p.gold,
                        onSelected: (_) => setState(() => _icon = key),
                      ),
                  ],
                ),
                AppSpacing.gapSm,
                TextFormField(
                  controller: _image,
                  keyboardType: TextInputType.url,
                  decoration: InputDecoration(
                    labelText: l10n.photoUrlLabel,
                    helperText: l10n.photoUrlHint,
                  ),
                ),
              ],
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
