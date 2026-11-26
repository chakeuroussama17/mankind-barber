import 'package:flutter/material.dart';

import '../theme/app_palette.dart';
import '../theme/app_spacing.dart';

/// Bundled images. Photos are from Unsplash (free licence); swap them for
/// the shop's own photos by replacing the files with the same names.
abstract final class AppImages {
  static const logo = 'assets/logo.png';
  static const bgLogin = 'assets/images/bg/login.jpg';
  static const bgSignup = 'assets/images/bg/signup.jpg';
  static const bgShop = 'assets/images/bg/shop.jpg';
  static const bgChair = 'assets/images/bg/chair.jpg';
  static const bgVintage = 'assets/images/bg/vintage.jpg';
  static const bgTools = 'assets/images/bg/tools.jpg';

  /// Images can be bundled (`assets/...`) or links (`https://...`).
  static ImageProvider provider(String url) =>
      url.startsWith('assets/') ? AssetImage(url) : NetworkImage(url);

  /// [Image] for either kind of path, falling back to [fallback] on errors.
  static Widget image(
    String url, {
    BoxFit fit = BoxFit.cover,
    Alignment alignment = Alignment.center,
    Widget? fallback,
  }) {
    final error = fallback == null ? null : (_, _, _) => fallback;
    return url.startsWith('assets/')
        ? Image.asset(url, fit: fit, alignment: alignment, errorBuilder: error)
        : Image.network(
            url,
            fit: fit,
            alignment: alignment,
            errorBuilder: error,
          );
  }
}

/// The shop's logo (white on transparent). Pass [color] to tint it.
class ShopLogo extends StatelessWidget {
  const ShopLogo({super.key, this.height = 56, this.color});

  final double height;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'The Mankind Barber',
      image: true,
      child: Image.asset(
        AppImages.logo,
        height: height,
        fit: BoxFit.contain,
        filterQuality: FilterQuality.medium,
        color: color,
        colorBlendMode: color == null ? null : BlendMode.srcIn,
      ),
    );
  }
}

/// Small logo for the right side of app bars.
class AppBarLogo extends StatelessWidget {
  const AppBarLogo({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: AppSpacing.md, left: AppSpacing.xs),
      child: Center(
        child: ShopLogo(
          height: 22,
          color: context.palette.textPrimary.withValues(alpha: 0.85),
        ),
      ),
    );
  }
}

/// A photo filling its box, darkened by a gradient so text on top stays
/// readable and the bottom fades into the page background.
class PhotoBackdrop extends StatelessWidget {
  const PhotoBackdrop({
    super.key,
    required this.image,
    this.child,
    this.topShade = 0.35,
    this.midShade = 0.55,
    this.fadeToBackground = true,
    this.alignment = Alignment.center,
  });

  final String image;
  final Widget? child;
  final double topShade;
  final double midShade;
  final bool fadeToBackground;
  final Alignment alignment;

  @override
  Widget build(BuildContext context) {
    final bg = context.palette.background;
    return Stack(
      fit: StackFit.expand,
      children: [
        ColoredBox(color: bg),
        AppImages.image(
          image,
          alignment: alignment,
          fallback: const SizedBox(),
        ),
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              stops: const [0, 0.45, 1],
              colors: [
                Colors.black.withValues(alpha: topShade),
                Colors.black.withValues(alpha: midShade),
                fadeToBackground ? bg : Colors.black.withValues(alpha: 0.75),
              ],
            ),
          ),
        ),
        ?child,
      ],
    );
  }
}
