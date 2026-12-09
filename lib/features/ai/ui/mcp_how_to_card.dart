import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../../../ui/theme.dart';
import '../data/mcp_info.dart';
import 'ai_strings.dart';

/// Connection facts from the contract's `x-mcp` plus the steps to add the
/// server as a custom connector in Claude.
class McpHowToCard extends StatelessWidget {
  const McpHowToCard({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surfaceContainer,
        borderRadius: BorderRadius.circular(AppRadii.xl),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.2),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.base),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Symbols.hub, color: colors.brand),
                const SizedBox(width: AppSpacing.sm),
                Text(
                  AiStrings.howToTitle,
                  style: AppText.headlineSm.copyWith(color: colors.textPrimary),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            _CopyRow(
              label: AiStrings.serverUrl,
              value: McpInfo.url,
              tooltip: AiStrings.copyUrl,
            ),
            const SizedBox(height: AppSpacing.sm),
            _InfoRow(label: AiStrings.transport, value: McpInfo.transport),
            const SizedBox(height: AppSpacing.sm),
            _CopyRow(
              label: AiStrings.authHeader,
              value: McpInfo.headerTemplate,
              tooltip: AiStrings.copyHeader,
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              AiStrings.stepsTitle,
              style: AppText.bodyMd.copyWith(
                color: colors.textSecondary,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            _Step(number: 1, text: AiStrings.step1),
            _Step(number: 2, text: AiStrings.step2),
            _Step(number: 3, text: AiStrings.step3),
            _Step(number: 4, text: AiStrings.step4),
            const SizedBox(height: AppSpacing.md),
            Text(
              AiStrings.toolsTitle,
              style: AppText.bodyMd.copyWith(
                color: colors.textSecondary,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Wrap(
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xs,
              children: [
                for (final tool in McpInfo.tools)
                  _ToolChip(
                    name: tool,
                    isWrite: McpInfo.writeTools.contains(tool),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              AiStrings.writeToolsNote,
              style: AppText.bodySm.copyWith(color: colors.textMuted),
            ),
          ],
        ),
      ),
    );
  }
}

class _CopyRow extends StatelessWidget {
  const _CopyRow({
    required this.label,
    required this.value,
    required this.tooltip,
  });

  final String label;
  final String value;
  final String tooltip;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: AppText.bodySm.copyWith(color: colors.textMuted),
              ),
              // Technical values stay left-to-right inside the RTL layout.
              SelectableText(
                value,
                textDirection: TextDirection.ltr,
                style: AppText.labelCode.copyWith(color: colors.textPrimary),
              ),
            ],
          ),
        ),
        IconButton(
          tooltip: tooltip,
          icon: const Icon(Symbols.content_copy),
          onPressed: () async {
            await Clipboard.setData(ClipboardData(text: value));
            if (!context.mounted) return;
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(SnackBar(content: Text(AiStrings.copied)));
          },
        ),
      ],
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppText.bodySm.copyWith(color: colors.textMuted)),
        Text(
          value,
          textDirection: TextDirection.ltr,
          style: AppText.labelCode.copyWith(color: colors.textPrimary),
        ),
      ],
    );
  }
}

class _Step extends StatelessWidget {
  const _Step({required this.number, required this.text});

  final int number;
  final String text;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.xs),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '$number.',
            style: AppText.bodySm.copyWith(
              color: colors.brand,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              text,
              style: AppText.bodySm.copyWith(color: colors.textSecondary),
            ),
          ),
        ],
      ),
    );
  }
}

class _ToolChip extends StatelessWidget {
  const _ToolChip({required this.name, required this.isWrite});

  final String name;
  final bool isWrite;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(AppRadii.base),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        child: Text(
          name,
          textDirection: TextDirection.ltr,
          style: AppText.labelCode.copyWith(
            fontSize: 10,
            color: isWrite ? colors.brand : colors.textMuted,
          ),
        ),
      ),
    );
  }
}
