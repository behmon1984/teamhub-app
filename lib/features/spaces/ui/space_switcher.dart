import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../../../ui/strings.dart';
import '../../../ui/theme.dart';
import '../data/models.dart';
import '../data/spaces_providers.dart';
import 'state_views.dart';

/// Header title: the current space name; tap opens the switch sheet.
class SpaceSwitcher extends ConsumerWidget {
  const SpaceSwitcher({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.appColors;
    final name = ref.watch(currentSpaceProvider).value?.name;
    return Semantics(
      button: true,
      label: SpacesStrings.switchSpace,
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadii.lg),
        onTap: name == null ? null : () => showSpaceSheet(context),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Flexible(
                child: Text(
                  name ?? Strings.appName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.headlineSm.copyWith(
                    color: colors.textPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              if (name != null)
                Icon(
                  Symbols.expand_more,
                  size: 20,
                  color: colors.textSecondary,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Bottom sheet listing my spaces with my role in each.
Future<void> showSpaceSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    builder: (_) => const _SpaceSheet(),
  );
}

class _SpaceSheet extends ConsumerWidget {
  const _SpaceSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.appColors;
    final spaces = ref.watch(spacesProvider).value ?? const <Space>[];
    final current = ref.watch(currentSpaceProvider).value;
    return SafeArea(
      child: ListView(
        shrinkWrap: true,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.base,
              vertical: AppSpacing.sm,
            ),
            child: Text(
              SpacesStrings.spaceSheetTitle,
              style: AppText.headlineSm.copyWith(color: colors.textPrimary),
            ),
          ),
          for (final space in spaces)
            ListTile(
              selected: space.id == current?.id,
              selectedColor: colors.brand,
              title: Text(space.name),
              subtitle: Text(roleLabel(space.myRole)),
              trailing: space.id == current?.id
                  ? const Icon(Symbols.check)
                  : null,
              onTap: () async {
                await ref.read(currentSpaceProvider.notifier).select(space);
                if (context.mounted) Navigator.of(context).pop();
              },
            ),
        ],
      ),
    );
  }
}
