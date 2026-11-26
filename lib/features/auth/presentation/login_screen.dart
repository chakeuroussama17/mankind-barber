import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/l10n.dart';
import '../../../demo/demo_accounts_card.dart';
import '../../../core/router/routes.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/brand.dart';
import '../../../core/widgets/brand_mark.dart';
import '../../../core/widgets/glass_card.dart';
import '../../../core/widgets/language_switcher.dart';
import '../application/auth_controller.dart';
import '../domain/auth_failure.dart';
import 'auth_ui_helpers.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _obscure = true;
  bool _googlePending = false;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;
    await ref
        .read(authControllerProvider.notifier)
        .signIn(_email.text, _password.text);
  }

  Future<void> _google() async {
    setState(() => _googlePending = true);
    await ref.read(authControllerProvider.notifier).signInWithGoogle();
    if (mounted) setState(() => _googlePending = false);
  }

  Future<void> _forgotPassword() async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final email = _email.text.trim();
    if (AuthValidators.email(email, l10n) != null) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.enterEmailFirst)));
      return;
    }
    final ok = await ref
        .read(authControllerProvider.notifier)
        .sendPasswordReset(email);
    if (ok) {
      messenger.showSnackBar(
        SnackBar(content: Text(l10n.passwordResetSent(email))),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final p = context.palette;
    final state = ref.watch(authControllerProvider);
    final busy = state.isLoading;
    final error = state.error;
    final errorText = error is AuthFailure ? error.message(l10n) : null;

    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          const PhotoBackdrop(
            image: AppImages.bgLogin,
            topShade: 0.2,
            midShade: 0.55,
            alignment: Alignment(-0.12, 0),
          ),
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: AppSpacing.screen.add(
                  const EdgeInsets.symmetric(vertical: AppSpacing.lg),
                ),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 440),
                  child: Form(
                    key: _formKey,
                    child: AutofillGroup(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const Align(
                            alignment: Alignment.centerRight,
                            child: LanguageSwitcher(),
                          ),
                          AppSpacing.gapLg,
                          const Center(child: BrandMark(size: 88)),
                          AppSpacing.gapLg,
                          Text(
                            l10n.loginTitle,
                            style: context.text.headlineSmall,
                            textAlign: TextAlign.center,
                          ),
                          AppSpacing.gapXs,
                          Text(
                            l10n.loginSubtitle,
                            style: context.text.bodyMedium?.copyWith(
                              color: p.textPrimary.withValues(alpha: 0.8),
                            ),
                            textAlign: TextAlign.center,
                          ),
                          AppSpacing.gapLg,
                          GlassCard(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                // Renders nothing outside demo mode.
                                DemoAccountsCard(
                                  onPick: (email, password) {
                                    _email.text = email;
                                    _password.text = password;
                                  },
                                ),
                                AuthErrorBanner(message: errorText),
                                TextFormField(
                                  controller: _email,
                                  keyboardType: TextInputType.emailAddress,
                                  textInputAction: TextInputAction.next,
                                  autofillHints: const [AutofillHints.email],
                                  decoration: InputDecoration(
                                    labelText: l10n.emailLabel,
                                    prefixIcon: const Icon(
                                      Icons.mail_outline_rounded,
                                    ),
                                  ),
                                  validator: (v) =>
                                      AuthValidators.email(v, l10n),
                                ),
                                AppSpacing.gapMd,
                                TextFormField(
                                  controller: _password,
                                  obscureText: _obscure,
                                  textInputAction: TextInputAction.done,
                                  autofillHints: const [AutofillHints.password],
                                  onFieldSubmitted: (_) => _submit(),
                                  decoration: InputDecoration(
                                    labelText: l10n.passwordLabel,
                                    prefixIcon: const Icon(
                                      Icons.lock_outline_rounded,
                                    ),
                                    suffixIcon: IconButton(
                                      onPressed: () =>
                                          setState(() => _obscure = !_obscure),
                                      icon: Icon(
                                        _obscure
                                            ? Icons.visibility_outlined
                                            : Icons.visibility_off_outlined,
                                      ),
                                    ),
                                  ),
                                  validator: (v) =>
                                      AuthValidators.required(v, l10n),
                                ),
                                Align(
                                  alignment: Alignment.centerRight,
                                  child: TextButton(
                                    onPressed: busy ? null : _forgotPassword,
                                    child: Text(l10n.forgotPassword),
                                  ),
                                ),
                                AppSpacing.gapXs,
                                PrimaryButton(
                                  label: l10n.signIn,
                                  loading: busy && !_googlePending,
                                  onPressed: busy ? null : _submit,
                                ),
                                AppSpacing.gapMd,
                                OrDivider(label: l10n.orContinueWith),
                                AppSpacing.gapMd,
                                SecondaryButton(
                                  label: l10n.continueWithGoogle,
                                  icon: const GoogleMark(),
                                  loading: busy && _googlePending,
                                  onPressed: busy ? null : _google,
                                ),
                              ],
                            ),
                          ),
                          AppSpacing.gapMd,
                          Wrap(
                            alignment: WrapAlignment.center,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              Text(
                                l10n.noAccount,
                                style: context.text.bodyMedium,
                              ),
                              TextButton(
                                onPressed: busy
                                    ? null
                                    : () => context.go(Routes.signup),
                                child: Text(
                                  l10n.createAccount,
                                  style: TextStyle(color: p.gold),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
