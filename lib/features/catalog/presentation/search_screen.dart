import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/state_views.dart';
import '../application/catalog_providers.dart';
import 'widgets/barber_card.dart';
import 'widgets/service_widgets.dart';

/// Full-screen search across services (name/description, any language) and
/// barbers (name or offered services).
class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  late final _controller = TextEditingController(
    text: ref.read(searchQueryProvider),
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final services = ref.watch(serviceSearchResultsProvider);
    final barbers = ref.watch(searchResultsProvider);

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: Padding(
          padding: const EdgeInsets.only(right: AppSpacing.md),
          child: TextField(
            controller: _controller,
            autofocus: true,
            textInputAction: TextInputAction.search,
            onChanged: ref.read(searchQueryProvider.notifier).set,
            decoration: InputDecoration(
              hintText: l10n.searchHint,
              prefixIcon: const Icon(Icons.search_rounded),
              isDense: true,
              suffixIcon: ListenableBuilder(
                listenable: _controller,
                builder: (_, _) => _controller.text.isEmpty
                    ? const SizedBox.shrink()
                    : IconButton(
                        icon: const Icon(Icons.close_rounded),
                        onPressed: () {
                          _controller.clear();
                          ref.read(searchQueryProvider.notifier).set('');
                        },
                      ),
              ),
            ),
          ),
        ),
      ),
      body: AsyncValueView(
        value: barbers,
        onRetry: () => ref.invalidate(barbersProvider),
        data: (barberList) {
          final serviceList = services.value ?? const [];
          if (barberList.isEmpty && serviceList.isEmpty) {
            return EmptyView(
              icon: Icons.search_off_rounded,
              title: l10n.searchEmptyTitle,
              message: l10n.searchEmptyMessage,
            );
          }
          return ListView(
            padding: AppSpacing.screen.copyWith(
              top: AppSpacing.md,
              bottom: AppSpacing.xxl,
            ),
            children: [
              if (serviceList.isNotEmpty) ...[
                Text(l10n.ourServices, style: context.text.titleMedium),
                AppSpacing.gapSm,
                for (final s in serviceList) ...[
                  ServiceListTile(service: s),
                  AppSpacing.gapXs,
                ],
                AppSpacing.gapLg,
              ],
              if (barberList.isNotEmpty) ...[
                Text(l10n.ourBarbers, style: context.text.titleMedium),
                AppSpacing.gapSm,
                for (final b in barberList) ...[
                  BarberListTile(barber: b),
                  AppSpacing.gapXs,
                ],
              ],
            ],
          );
        },
      ),
    );
  }
}
