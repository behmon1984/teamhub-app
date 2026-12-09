import 'dart:async';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../api/api_exception.dart';
import '../../../api/models.dart';
import '../../../ui/l10n.dart';
import '../data/auth_controller.dart';
import '../data/auth_providers.dart';
import '../data/phone_input.dart';
import 'auth_errors.dart';

enum LoginStep { identifier, code }

class LoginState {
  const LoginState({
    this.methods,
    this.method = AuthMethod.phone,
    this.step = LoginStep.identifier,
    this.identifier,
    this.busy = false,
    this.error,
    this.secondsLeft = 0,
    this.rateLimited = false,
  });

  /// Enabled login methods in server order; null while they are loading.
  final List<AuthMethod>? methods;

  /// The selected method.
  final AuthMethod method;
  final LoginStep step;

  /// Normalised phone or email, set once a code was requested.
  final String? identifier;
  final bool busy;

  /// Error message, null when there is none.
  final String? error;

  /// Countdown: resend cooldown, or the 429 retry time.
  final int secondsLeft;

  /// [secondsLeft] comes from a 429 (blocks verify as well as resend).
  final bool rateLimited;

  LoginState copyWith({
    List<AuthMethod>? methods,
    AuthMethod? method,
    LoginStep? step,
    String? identifier,
    bool? busy,
    String? error,
    bool clearError = false,
    int? secondsLeft,
    bool? rateLimited,
  }) => LoginState(
    methods: methods ?? this.methods,
    method: method ?? this.method,
    step: step ?? this.step,
    identifier: identifier ?? this.identifier,
    busy: busy ?? this.busy,
    error: clearError ? null : (error ?? this.error),
    secondsLeft: secondsLeft ?? this.secondsLeft,
    rateLimited: rateLimited ?? this.rateLimited,
  );
}

String defaultDeviceName() => kIsWeb ? 'TeamHub Web' : 'TeamHub Android';

final loginControllerProvider =
    NotifierProvider.autoDispose<LoginController, LoginState>(
      LoginController.new,
    );

class LoginController extends Notifier<LoginState> {
  Timer? _timer;

  /// Used when a 429 carries no `Retry-After`.
  static const defaultRetrySeconds = 60;

  /// Client-side wait before "resend".
  static const resendCooldownSeconds = 60;

  @override
  LoginState build() {
    ref.onDispose(() => _timer?.cancel());
    unawaited(Future.microtask(_loadMethods));
    return const LoginState();
  }

  /// GET /v1/auth/methods. If the first load fails, phone is offered (older
  /// servers have no such endpoint); a failed reload changes nothing.
  Future<void> _loadMethods() async {
    if (!ref.mounted) return;
    var found = const <AuthMethod>[];
    try {
      found = await ref.read(authRepositoryProvider).authMethods();
    } catch (_) {
      // handled below, like an empty list
    }
    if (!ref.mounted) return;
    final current = state.methods;
    if (found.isEmpty) {
      if (current != null) return;
      found = const [AuthMethod.phone];
    }
    if (current != null && found.contains(state.method)) {
      state = state.copyWith(methods: found);
      return;
    }
    // First load, or the selected method was switched off on the server. A
    // resend cooldown does not carry over; a 429 lock does.
    if (!state.rateLimited) _timer?.cancel();
    state = LoginState(
      methods: found,
      method: found.first,
      error: state.error,
      secondsLeft: state.rateLimited ? state.secondsLeft : 0,
      rateLimited: state.rateLimited,
    );
  }

  /// Switches between email and phone on the first step.
  void selectMethod(AuthMethod method) {
    if (state.busy || state.step != LoginStep.identifier) return;
    state = state.copyWith(method: method, clearError: true);
  }

  void _startCountdown(int seconds, {bool rateLimited = false}) {
    _timer?.cancel();
    state = state.copyWith(secondsLeft: seconds, rateLimited: rateLimited);
    if (seconds <= 0) return;
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      final left = state.secondsLeft - 1;
      if (left <= 0) {
        t.cancel();
        state = state.copyWith(secondsLeft: 0, rateLimited: false);
      } else {
        state = state.copyWith(secondsLeft: left);
      }
    });
  }

  void _fail(ApiException e) {
    final limited =
        e.code == ErrorCode.otpRateLimited || e.code == ErrorCode.rateLimited;
    state = state.copyWith(busy: false, error: apiErrorMessage(e));
    if (limited) {
      _startCountdown(
        e.retryAfterSeconds ?? defaultRetrySeconds,
        rateLimited: true,
      );
    }
    if (e.code == ErrorCode.authMethodDisabled) unawaited(_loadMethods());
  }

  /// Step 1 (and "resend"): POST /v1/auth/otp/send.
  /// Returns false when the input is invalid or the call failed.
  Future<bool> sendCode(String input) async {
    if (state.busy || state.secondsLeft > 0) return false;
    final method = state.method;
    final identifier = switch (method) {
      AuthMethod.email => normalizeEmail(input),
      AuthMethod.phone => normalizePhone(input),
    };
    if (identifier == null) {
      state = state.copyWith(
        error: switch (method) {
          AuthMethod.email => l10n.loginInvalidEmail,
          AuthMethod.phone => l10n.loginInvalidPhone,
        },
      );
      return false;
    }
    state = state.copyWith(busy: true, clearError: true);
    try {
      await ref.read(authRepositoryProvider).sendOtp(method, identifier);
      state = state.copyWith(
        step: LoginStep.code,
        identifier: identifier,
        busy: false,
        clearError: true,
      );
      _startCountdown(resendCooldownSeconds);
      return true;
    } on ApiException catch (e) {
      _fail(e);
      return false;
    } catch (_) {
      _failUnexpected();
      return false;
    }
  }

  /// Step 2: POST /v1/auth/otp/verify. On success the auth controller becomes
  /// signed-in and the router leaves /login.
  Future<void> verify(String rawCode) async {
    final identifier = state.identifier;
    if (identifier == null || state.busy || state.rateLimited) return;
    final code = normalizeCode(rawCode);
    if (code == null) {
      state = state.copyWith(error: l10n.loginCodeLength);
      return;
    }
    state = state.copyWith(busy: true, clearError: true);
    try {
      await ref
          .read(authControllerProvider.notifier)
          .verifyOtp(
            state.method,
            identifier,
            code,
            deviceName: defaultDeviceName(),
          );
      state = state.copyWith(busy: false);
    } on ApiException catch (e) {
      _fail(e);
    } catch (_) {
      _failUnexpected();
    }
  }

  /// Anything that is not an [ApiException]: never leave the spinner on.
  void _failUnexpected() {
    state = state.copyWith(busy: false, error: l10n.unexpectedErrorRetry);
  }

  /// "Change number / email": back to step 1 (a 429 lock is kept).
  void changeIdentifier() {
    if (!state.rateLimited) {
      _timer?.cancel();
    }
    state = LoginState(
      methods: state.methods,
      method: state.method,
      secondsLeft: state.rateLimited ? state.secondsLeft : 0,
      rateLimited: state.rateLimited,
    );
  }
}
