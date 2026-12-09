import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../features/spaces/data/spaces_providers.dart';
import 'strings.dart';
import 'theme.dart';

/// Placeholder body for a tab/route that has no feature yet. The title uses
/// the mockup's header style (`headline-lg-mobile`, bold, primary text colour).
///
/// [embedded] = inside the app shell: the shell draws the header, so only the
/// title and the current space name are shown in the body.
class PlaceholderPage extends ConsumerWidget {
  const PlaceholderPage({
    super.key,
    required this.title,
    this.icon,
    this.embedded = false,
  });

  final String title;
  final IconData? icon;
  final bool embedded;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.appColors;
    final titleStyle = AppText.headlineLgMobile.copyWith(
      color: colors.textPrimary,
    );
    final spaceName = embedded
        ? ref.watch(currentSpaceProvider).value?.name
        : null;
    return Scaffold(
      backgroundColor: colors.background,
      appBar: embedded
          ? null
          : AppBar(
              toolbarHeight: 64,
              titleSpacing: AppSpacing.base,
              title: Text(title, style: titleStyle),
            ),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (embedded) Text(title, style: titleStyle),
            if (spaceName != null)
              Text(
                spaceName,
                style: AppText.bodyMd.copyWith(color: colors.textSecondary),
              ),
            if (icon != null) ...[
              const SizedBox(height: AppSpacing.sm),
              Icon(icon, size: 40, color: colors.brand),
            ],
            const SizedBox(height: AppSpacing.sm),
            Text(
              Strings.comingSoon,
              style: AppText.bodyMd.copyWith(color: colors.textSecondary),
            ),
          ],
        ),
      ),
    );
  }
}
