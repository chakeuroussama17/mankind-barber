import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/l10n/l10n.dart';
import 'core/l10n/locale_controller.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'core/widgets/intro_curtain.dart';

class BarberApp extends ConsumerStatefulWidget {
  const BarberApp({super.key, this.showIntro = true});

  /// Plays the curtain + clipper opening animation on launch.
  final bool showIntro;

  @override
  ConsumerState<BarberApp> createState() => _BarberAppState();
}

class _BarberAppState extends ConsumerState<BarberApp> {
  late bool _intro = widget.showIntro;

  @override
  Widget build(BuildContext context) {
    final router = ref.watch(routerProvider);
    return MaterialApp.router(
      onGenerateTitle: (context) => context.l10n.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.dark(),
      darkTheme: AppTheme.dark(),
      themeMode: ThemeMode.dark,
      routerConfig: router,
      locale: ref.watch(localeProvider),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      builder: (context, child) => Stack(
        fit: StackFit.expand,
        children: [
          ?child,
          if (_intro)
            IntroCurtain(onDone: () => setState(() => _intro = false)),
        ],
      ),
    );
  }
}
