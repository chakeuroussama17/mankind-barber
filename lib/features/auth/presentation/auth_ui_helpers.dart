import 'package:flutter/material.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_spacing.dart';
import '../domain/auth_failure.dart';

extension AuthFailureL10n on AuthFailure {
  String message(AppLocalizations l10n) => switch (this) {
    AuthFailure.invalidCredentials => l10n.authErrorInvalidCredentials,
    AuthFailure.emailInUse => l10n.authErrorEmailInUse,
    AuthFailure.weakPassword => l10n.authErrorWeakPassword,
    AuthFailure.network => l10n.authErrorNetwork,
    AuthFailure.tooManyRequests => l10n.authErrorTooManyRequests,
    AuthFailure.cancelled || AuthFailure.unknown => l10n.authErrorUnknown,
  };
}

abstract final class AuthValidators {
  static final _email = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  static String? required(String? v, AppLocalizations l10n) =>
      (v == null || v.trim().isEmpty) ? l10n.fieldRequired : null;

  static String? email(String? v, AppLocalizations l10n) {
    if (v == null || v.trim().isEmpty) return l10n.fieldRequired;
    return _email.hasMatch(v.trim()) ? null : l10n.invalidEmail;
  }

  static String? password(String? v, AppLocalizations l10n) {
    if (v == null || v.isEmpty) return l10n.fieldRequired;
    return v.length < 6 ? l10n.passwordTooShort : null;
  }
}

/// Inline error banner shown above the auth form.
class AuthErrorBanner extends StatelessWidget {
  const AuthErrorBanner({super.key, required this.message});

  final String? message;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return AnimatedSize(
      duration: AppDurations.medium,
      curve: Curves.easeOutCubic,
      child: message == null
          ? const SizedBox(width: double.infinity)
          : Container(
              width: double.infinity,
              margin: const EdgeInsets.only(bottom: AppSpacing.md),
              padding: const EdgeInsets.all(AppSpacing.sm),
              decoration: BoxDecoration(
                color: p.danger.withValues(alpha: 0.12),
                borderRadius: AppRadius.card,
                border: Border.all(color: p.danger.withValues(alpha: 0.4)),
              ),
              child: Row(
                children: [
                  Icon(Icons.error_outline_rounded, color: p.danger, size: 20),
                  AppSpacing.gapSm,
                  Expanded(
                    child: Text(
                      message!,
                      style: context.text.bodyMedium?.copyWith(color: p.danger),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}

/// "──── ou continue com ────"
class OrDivider extends StatelessWidget {
  const OrDivider({super.key, required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Expanded(child: Divider()),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
          child: Text(label, style: context.text.bodySmall),
        ),
        const Expanded(child: Divider()),
      ],
    );
  }
}

/// Small "G" mark so we don't need a bitmap asset for the Google button.
class GoogleMark extends StatelessWidget {
  const GoogleMark({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Container(
      width: 22,
      height: 22,
      alignment: Alignment.center,
      decoration: BoxDecoration(shape: BoxShape.circle, color: p.textPrimary),
      child: Text(
        'G',
        style: context.text.labelLarge?.copyWith(
          color: p.background,
          fontSize: 13,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
