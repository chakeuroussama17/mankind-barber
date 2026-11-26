import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/router/routes.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/brand.dart';
import '../../../core/widgets/brand_mark.dart';
import '../../../core/widgets/glass_card.dart';
import '../application/auth_controller.dart';
import '../domain/auth_failure.dart';
import 'auth_ui_helpers.dart';

class SignupScreen extends ConsumerStatefulWidget {
  const SignupScreen({super.key});

  @override
  ConsumerState<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends ConsumerState<SignupScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _obscure = true;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;
    await ref
        .read(authControllerProvider.notifier)
        .signUp(name: _name.text, email: _email.text, password: _password.text);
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
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        leading: BackButton(onPressed: () => context.go(Routes.login)),
      ),
      body: Stack(
        fit: StackFit.expand,
        children: [
          const PhotoBackdrop(
            image: AppImages.bgSignup,
            topShade: 0.25,
            midShade: 0.6,
            alignment: Alignment(0, -0.5),
          ),
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: AppSpacing.screen.add(
                  const EdgeInsets.only(
                    top: AppSpacing.xl,
                    bottom: AppSpacing.xl,
                  ),
                ),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 440),
                  child: Form(
                    key: _formKey,
                    child: AutofillGroup(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const Center(child: BrandMark(size: 64)),
                          AppSpacing.gapLg,
                          Text(
                            l10n.signupTitle,
                            style: context.text.headlineSmall,
                            textAlign: TextAlign.center,
                          ),
                          AppSpacing.gapXs,
                          Text(
                            l10n.signupSubtitle,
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
                                AuthErrorBanner(message: errorText),
                                TextFormField(
                                  controller: _name,
                                  textCapitalization: TextCapitalization.words,
                                  textInputAction: TextInputAction.next,
                                  autofillHints: const [AutofillHints.name],
                                  decoration: InputDecoration(
                                    labelText: l10n.nameLabel,
                                    prefixIcon: const Icon(
                                      Icons.person_outline_rounded,
                                    ),
                                  ),
                                  validator: (v) =>
                                      AuthValidators.required(v, l10n),
                                ),
                                AppSpacing.gapMd,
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
                                  autofillHints: const [
                                    AutofillHints.newPassword,
                                  ],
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
                                      AuthValidators.password(v, l10n),
                                ),
                                AppSpacing.gapLg,
                                PrimaryButton(
                                  label: l10n.signUp,
                                  loading: busy,
                                  onPressed: busy ? null : _submit,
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
                                l10n.haveAccount,
                                style: context.text.bodyMedium,
                              ),
                              TextButton(
                                onPressed: busy
                                    ? null
                                    : () => context.go(Routes.login),
                                child: Text(
                                  l10n.signIn,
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
