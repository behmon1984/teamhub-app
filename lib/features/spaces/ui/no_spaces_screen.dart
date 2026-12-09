import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../../../ui/theme.dart';
import '../../auth/data/auth_controller.dart';
import 'state_views.dart';

/// Full-screen state for a user who belongs to no space.
class NoSpacesScreen extends ConsumerWidget {
  const NoSpacesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.appColors;
    return Scaffold(
      backgroundColor: colors.background,
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Symbols.groups, size: 48, color: colors.brand),
                const SizedBox(height: AppSpacing.base),
                Text(
                  SpacesStrings.noSpaces,
                  textAlign: TextAlign.center,
                  style: AppText.bodyLg.copyWith(color: colors.textPrimary),
                ),
                const SizedBox(height: AppSpacing.lg),
                OutlinedButton.icon(
                  onPressed: () =>
                      ref.read(authControllerProvider.notifier).signOut(),
                  icon: const Icon(Symbols.logout),
                  label: Text(SpacesStrings.logout),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
