import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../../../ui/theme.dart';
import '../data/mcp_models.dart';
import 'ai_strings.dart';

/// Expiry choices of the create dialog. [days] null = no expiry.
enum McpExpiry {
  none(null),
  days30(30),
  days90(90),
  year(365);

  const McpExpiry(this.days);
  final int? days;

  String get label => switch (this) {
    McpExpiry.none => AiStrings.noExpiry,
    McpExpiry.days30 => AiStrings.expiry30,
    McpExpiry.days90 => AiStrings.expiry90,
    McpExpiry.year => AiStrings.expiry365,
  };
}

/// "New token": name and optional expiry. Pops a [McpTokenCreate] or null.
class CreateTokenDialog extends StatefulWidget {
  const CreateTokenDialog({super.key});

  @override
  State<CreateTokenDialog> createState() => _CreateTokenDialogState();
}

class _CreateTokenDialogState extends State<CreateTokenDialog> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  McpExpiry _expiry = McpExpiry.none;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final days = _expiry.days;
    Navigator.of(context).pop(
      McpTokenCreate(
        name: _name.text.trim(),
        expiresAt: days == null
            ? null
            : DateTime.now().toUtc().add(Duration(days: days)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(AiStrings.newToken),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: _name,
              autofocus: true,
              maxLength: 80,
              decoration: InputDecoration(
                labelText: AiStrings.tokenNameLabel,
                hintText: AiStrings.tokenNameHint,
              ),
              validator: (value) => (value ?? '').trim().isEmpty
                  ? AiStrings.tokenNameRequired
                  : null,
              onFieldSubmitted: (_) => _submit(),
            ),
            const SizedBox(height: AppSpacing.md),
            DropdownButtonFormField<McpExpiry>(
              initialValue: _expiry,
              decoration: InputDecoration(labelText: AiStrings.expiryLabel),
              items: [
                for (final e in McpExpiry.values)
                  DropdownMenuItem(value: e, child: Text(e.label)),
              ],
              onChanged: (value) {
                if (value != null) setState(() => _expiry = value);
              },
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(AiStrings.cancel),
        ),
        FilledButton(onPressed: _submit, child: Text(AiStrings.create)),
      ],
    );
  }
}

/// Shows a freshly created secret once, with a copy button. The secret lives
/// only in this widget; it is not logged, stored or passed to providers.
class SecretTokenDialog extends StatefulWidget {
  const SecretTokenDialog({super.key, required this.secret});

  final String secret;

  @override
  State<SecretTokenDialog> createState() => _SecretTokenDialogState();
}

class _SecretTokenDialogState extends State<SecretTokenDialog> {
  bool _copied = false;

  Future<void> _copy() async {
    await Clipboard.setData(ClipboardData(text: widget.secret));
    if (mounted) setState(() => _copied = true);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return AlertDialog(
      title: Text(AiStrings.tokenCreatedTitle),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(Symbols.warning, color: colors.statusInProgress, size: 20),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  AiStrings.secretWarning,
                  style: AppText.bodyMd.copyWith(
                    color: colors.statusInProgress,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          DecoratedBox(
            decoration: BoxDecoration(
              color: colors.surfaceContainerLowest,
              borderRadius: BorderRadius.circular(AppRadii.lg),
            ),
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: SelectableText(
                widget.secret,
                textDirection: TextDirection.ltr,
                style: AppText.labelCode.copyWith(color: colors.textPrimary),
              ),
            ),
          ),
        ],
      ),
      actions: [
        TextButton.icon(
          onPressed: _copy,
          icon: Icon(_copied ? Symbols.check : Symbols.content_copy),
          label: Text(_copied ? AiStrings.copied : AiStrings.copyToken),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(AiStrings.close),
        ),
      ],
    );
  }
}

/// Confirmation before revoking [token]. Pops true on confirm.
class RevokeTokenDialog extends StatelessWidget {
  const RevokeTokenDialog({super.key, required this.token});

  final McpToken token;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(AiStrings.revokeTitle),
      content: Text('${AiStrings.revokeConfirm}\n${token.name}'),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(AiStrings.cancel),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(true),
          child: Text(AiStrings.revoke),
        ),
      ],
    );
  }
}
