import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../../../api/models.dart';
import '../../../ui/brand.dart';
import '../../../ui/format.dart';
import '../../../ui/l10n.dart';
import '../../../ui/strings.dart';
import '../../../ui/theme.dart';
import 'login_controller.dart';

/// /login: email or phone -> OTP code (header, card, input and button styles
/// follow the design tokens in lib/ui/theme.dart).
class LoginPage extends ConsumerStatefulWidget {
  const LoginPage({super.key});

  @override
  ConsumerState<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends ConsumerState<LoginPage> {
  final _phone = TextEditingController();
  final _email = TextEditingController();
  final _code = TextEditingController();

  @override
  void dispose() {
    _phone.dispose();
    _email.dispose();
    _code.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final state = ref.watch(loginControllerProvider);
    final ctrl = ref.read(loginControllerProvider.notifier);
    final inCode = state.step == LoginStep.code;
    final methods = state.methods;

    return Scaffold(
      backgroundColor: colors.background,
      appBar: AppBar(
        toolbarHeight: 64,
        titleSpacing: AppSpacing.base,
        title: Row(
          children: [
            const BrandBadge(size: 38),
            const SizedBox(width: AppSpacing.sm),
            Text(
              Strings.appName,
              style: AppText.headlineSm.copyWith(
                color: colors.textPrimary,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.base),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Container(
                padding: const EdgeInsets.all(AppSpacing.lg),
                decoration: BoxDecoration(
                  color: colors.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(AppRadii.xl),
                  border: Border.all(color: colors.borderSubtle),
                ),
                child: AutofillGroup(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        Strings.loginTitle,
                        style: AppText.headlineLgMobile.copyWith(
                          color: colors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      if (methods != null)
                        Text(
                          _subtitle(state),
                          style: AppText.bodyMd.copyWith(
                            color: colors.textSecondary,
                          ),
                        ),
                      const SizedBox(height: AppSpacing.lg),
                      if (methods == null)
                        const Center(child: CircularProgressIndicator())
                      else if (inCode)
                        ..._codeStep(context, state, ctrl)
                      else ...[
                        if (methods.length > 1) ...[
                          _methodSwitch(methods, state, ctrl),
                          const SizedBox(height: AppSpacing.base),
                        ],
                        ...state.method == AuthMethod.email
                            ? _emailStep(context, state, ctrl)
                            : _phoneStep(context, state, ctrl),
                      ],
                      if (state.error != null) ...[
                        const SizedBox(height: AppSpacing.md),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(
                              Symbols.error,
                              size: 18,
                              color: colors.statusCritical,
                            ),
                            const SizedBox(width: AppSpacing.xs),
                            Expanded(
                              child: Text(
                                state.error!,
                                key: const Key('login-error'),
                                style: AppText.bodySm.copyWith(
                                  color: colors.statusCritical,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                      const SizedBox(height: AppSpacing.lg),
                      Text(
                        l10n.loginInviteOnly,
                        textAlign: TextAlign.center,
                        style: AppText.badgeLabel.copyWith(
                          color: colors.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  String _subtitle(LoginState state) {
    final byEmail = state.method == AuthMethod.email;
    if (state.step == LoginStep.identifier) {
      return byEmail ? l10n.loginEnterEmail : l10n.loginEnterPhone;
    }
    final to = state.identifier ?? '';
    // The address is isolated as left-to-right inside the (maybe RTL) sentence.
    final isolated =
        '${String.fromCharCode(0x2066)}$to${String.fromCharCode(0x2069)}';
    return byEmail
        ? l10n.loginCodeSentEmail(isolated)
        : l10n.loginCodeSentPhone(localizeDigits(to));
  }

  Widget _methodSwitch(
    List<AuthMethod> methods,
    LoginState state,
    LoginController ctrl,
  ) {
    return SegmentedButton<AuthMethod>(
      key: const Key('method-switch'),
      showSelectedIcon: false,
      segments: [
        for (final m in methods)
          ButtonSegment(
            value: m,
            label: Text(
              m == AuthMethod.email
                  ? l10n.loginEmailLabel
                  : l10n.loginPhoneLabel,
              key: Key('method-${m.name}'),
            ),
          ),
      ],
      selected: {state.method},
      onSelectionChanged: state.busy
          ? null
          : (v) => ctrl.selectMethod(v.single),
    );
  }

  Widget _sendButton(LoginState state, VoidCallback onPressed) => _submit(
    label: state.secondsLeft > 0
        ? l10n.loginSendCodeCountdown(localizeDigits(state.secondsLeft))
        : l10n.loginSendCode,
    enabled: state.secondsLeft == 0,
    busy: state.busy,
    onPressed: onPressed,
  );

  List<Widget> _emailStep(
    BuildContext context,
    LoginState state,
    LoginController ctrl,
  ) {
    return [
      _label(context, Symbols.mail, l10n.loginEmailLabel),
      TextField(
        key: const Key('email-field'),
        controller: _email,
        keyboardType: TextInputType.emailAddress,
        textDirection: TextDirection.ltr,
        textAlign: TextAlign.left,
        autocorrect: false,
        enableSuggestions: false,
        autofillHints: const [AutofillHints.email],
        onSubmitted: (v) => ctrl.sendCode(v),
        decoration: const InputDecoration(hintText: 'name@example.com'),
      ),
      const SizedBox(height: AppSpacing.base),
      _sendButton(state, () => ctrl.sendCode(_email.text)),
    ];
  }

  Widget _label(BuildContext context, IconData icon, String text) {
    final colors = context.appColors;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.xs),
      child: Row(
        children: [
          Icon(icon, size: 18, color: colors.brand),
          const SizedBox(width: 6),
          Text(
            text,
            style: AppText.headlineSm.copyWith(color: colors.textPrimary),
          ),
        ],
      ),
    );
  }

  Widget _submit({
    required String label,
    required bool enabled,
    required bool busy,
    required VoidCallback onPressed,
  }) {
    return SizedBox(
      height: 48,
      child: FilledButton(
        key: const Key('login-submit'),
        onPressed: enabled && !busy ? onPressed : null,
        child: busy
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : Text(label),
      ),
    );
  }

  List<Widget> _phoneStep(
    BuildContext context,
    LoginState state,
    LoginController ctrl,
  ) {
    return [
      _label(context, Symbols.smartphone, l10n.loginPhoneLabel),
      TextField(
        key: const Key('phone-field'),
        controller: _phone,
        keyboardType: TextInputType.phone,
        textDirection: TextDirection.ltr,
        textAlign: TextAlign.left,
        autofillHints: const [AutofillHints.telephoneNumber],
        inputFormatters: [
          // ASCII, Persian and Arabic-Indic digits.
          FilteringTextInputFormatter.allow(RegExp(r'[0-9۰-۹٠-٩+\s\-]')),
        ],
        onSubmitted: (v) => ctrl.sendCode(v),
        decoration: InputDecoration(hintText: l10n.loginPhoneHint),
      ),
      const SizedBox(height: AppSpacing.base),
      _sendButton(state, () => ctrl.sendCode(_phone.text)),
    ];
  }

  List<Widget> _codeStep(
    BuildContext context,
    LoginState state,
    LoginController ctrl,
  ) {
    final colors = context.appColors;
    return [
      _label(context, Symbols.password, l10n.loginCodeLabel),
      TextField(
        key: const Key('code-field'),
        controller: _code,
        keyboardType: TextInputType.number,
        textDirection: TextDirection.ltr,
        textAlign: TextAlign.center,
        autofillHints: const [AutofillHints.oneTimeCode],
        maxLength: 8,
        inputFormatters: [
          FilteringTextInputFormatter.allow(RegExp(r'[0-9۰-۹٠-٩]')),
        ],
        onSubmitted: (v) => ctrl.verify(v),
        style: AppText.headlineMd.copyWith(letterSpacing: 6),
        decoration: const InputDecoration(counterText: '', hintText: '------'),
      ),
      const SizedBox(height: AppSpacing.base),
      _submit(
        label: l10n.loginSubmit,
        enabled: !state.rateLimited,
        busy: state.busy,
        onPressed: () => ctrl.verify(_code.text),
      ),
      const SizedBox(height: AppSpacing.sm),
      Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          TextButton(
            key: const Key('change-identifier'),
            onPressed: state.busy
                ? null
                : () {
                    _code.clear();
                    ctrl.changeIdentifier();
                  },
            child: Text(
              state.method == AuthMethod.email
                  ? l10n.loginChangeEmail
                  : l10n.loginChangePhone,
              style: AppText.bodySm.copyWith(color: colors.textSecondary),
            ),
          ),
          TextButton(
            key: const Key('resend'),
            onPressed: state.secondsLeft > 0 || state.busy
                ? null
                : () => ctrl.sendCode(state.identifier ?? ''),
            child: Text(
              state.secondsLeft > 0
                  ? l10n.loginResendCountdown(localizeDigits(state.secondsLeft))
                  : l10n.loginResend,
              style: AppText.bodySm.copyWith(
                color: state.secondsLeft > 0 ? colors.textMuted : colors.brand,
              ),
            ),
          ),
        ],
      ),
    ];
  }
}
