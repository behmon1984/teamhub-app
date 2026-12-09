import 'package:flutter/material.dart';

import '../../../api/api_exception.dart';
import '../../../api/models.dart';
import '../../../ui/l10n.dart';
import '../../../ui/theme.dart';
import '../data/models.dart';

/// Strings of the shell / spaces feature.
abstract final class SpacesStrings {
  static String get noSpaces => l10n.spacesNoSpaces;
  static String get logout => l10n.spacesLogout;
  static String get retry => l10n.spacesRetry;
  static String get switchSpace => l10n.spacesSwitchSpace;
  static String get spaceSheetTitle => l10n.spacesSpaceSheetTitle;
  static String get notFound => l10n.spacesNotFound;
  static String get forbidden => l10n.spacesForbidden;
  static String get network => l10n.spacesNetwork;
  static String get generic => l10n.spacesGeneric;
  static String get roleAdmin => l10n.spacesRoleAdmin;
  static String get roleMember => l10n.spacesRoleMember;
  static String get roleViewer => l10n.spacesRoleViewer;
}

/// Message for any error thrown by the API layer.
String apiErrorMessage(Object error) {
  if (error is ApiException) {
    if (error.isNetwork) return SpacesStrings.network;
    if (error.status == 404 || error.code == ErrorCode.notFound) {
      return SpacesStrings.notFound;
    }
    if (error.code == ErrorCode.forbiddenRole || error.status == 403) {
      return SpacesStrings.forbidden;
    }
  }
  return SpacesStrings.generic;
}

/// Centred spinner for a loading list/screen.
class LoadingView extends StatelessWidget {
  const LoadingView({super.key});

  @override
  Widget build(BuildContext context) =>
      const Center(child: CircularProgressIndicator());
}

/// Error message with a retry button.
class ErrorView extends StatelessWidget {
  const ErrorView({super.key, required this.error, required this.onRetry});

  final Object error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.error_outline, size: 40, color: colors.statusCritical),
            const SizedBox(height: AppSpacing.md),
            Text(
              apiErrorMessage(error),
              textAlign: TextAlign.center,
              style: AppText.bodyMd.copyWith(color: colors.textSecondary),
            ),
            const SizedBox(height: AppSpacing.base),
            FilledButton(onPressed: onRetry, child: Text(SpacesStrings.retry)),
          ],
        ),
      ),
    );
  }
}

/// Role label.
String roleLabel(Role role) => switch (role) {
  Role.admin => SpacesStrings.roleAdmin,
  Role.member => SpacesStrings.roleMember,
  Role.viewer => SpacesStrings.roleViewer,
};
