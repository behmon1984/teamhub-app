import 'package:flutter/material.dart';

import 'l10n.dart';
import 'theme.dart';

/// The logo mark (the TH monogram) on a transparent background. It is drawn
/// for dark green surfaces, so keep it on [BrandBackdrop] or a dark scaffold.
class BrandMark extends StatelessWidget {
  const BrandMark({super.key, this.height = 32});

  final double height;

  @override
  Widget build(BuildContext context) => Image.asset(
    'assets/brand/logo_mark.png',
    height: height,
    filterQuality: FilterQuality.medium,
    semanticLabel: l10n.appName,
  );
}

/// The full lockup: company name, mark and the Persian + Latin product name.
class BrandLockup extends StatelessWidget {
  const BrandLockup({super.key, this.height = 220});

  final double height;

  @override
  Widget build(BuildContext context) => Image.asset(
    'assets/brand/logo_lockup.png',
    height: height,
    filterQuality: FilterQuality.medium,
    semanticLabel: l10n.brandLockupLabel,
  );
}

/// Brand green panel the logo is designed for (same gradient as the app icon
/// and the native splash), independent of the light/dark theme.
class BrandBackdrop extends StatelessWidget {
  const BrandBackdrop({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: const BoxDecoration(
      gradient: RadialGradient(
        center: Alignment(0, -0.2),
        radius: 1.1,
        colors: [Color(0xFF174236), Color(0xFF071A14)],
      ),
    ),
    child: child,
  );
}

/// The app icon as a small rounded tile: the mark on the brand gradient. Safe
/// on any surface, light or dark.
class BrandBadge extends StatelessWidget {
  const BrandBadge({super.key, this.size = 36});

  final double size;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(size * 0.28),
    child: SizedBox(
      width: size,
      height: size,
      child: BrandBackdrop(
        child: Padding(
          padding: EdgeInsets.all(size * 0.14),
          child: Center(child: BrandMark(height: size * 0.5)),
        ),
      ),
    ),
  );
}

/// Shown while the first space list loads: the lockup and a thin progress bar
/// on the brand backdrop, continuing the native splash without a jump.
class BrandSplash extends StatelessWidget {
  const BrandSplash({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.dark;
    return Scaffold(
      backgroundColor: colors.background,
      body: BrandBackdrop(
        child: SizedBox.expand(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const BrandLockup(height: 240),
              const SizedBox(height: AppSpacing.xl),
              SizedBox(
                width: 120,
                child: LinearProgressIndicator(
                  key: const Key('brand-splash-progress'),
                  minHeight: 3,
                  borderRadius: BorderRadius.circular(AppRadii.full),
                  color: colors.brand,
                  backgroundColor: colors.borderSubtle,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
