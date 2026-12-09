import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../api/api_exception.dart';
import '../../../api/models.dart';
import 'auth_providers.dart';

sealed class AuthState {
  const AuthState();
}

/// Startup: tokens not yet checked.
class AuthUnknown extends AuthState {
  const AuthUnknown();
}

class AuthSignedIn extends AuthState {
  const AuthSignedIn(this.me);
  final Me me;
}

class AuthSignedOut extends AuthState {
  const AuthSignedOut();
}

final authControllerProvider = NotifierProvider<AuthController, AuthState>(
  AuthController.new,
);

class AuthController extends Notifier<AuthState> {
  @override
  AuthState build() {
    final repo = ref.read(authRepositoryProvider);
    final sub = repo.sessionEnded.listen((_) => state = const AuthSignedOut());
    ref.onDispose(sub.cancel);
    unawaited(Future.microtask(_restore));
    return const AuthUnknown();
  }

  /// Tokens present -> GET /v1/me (the interceptor refreshes if needed).
  Future<void> _restore() async {
    final repo = ref.read(authRepositoryProvider);
    final tokens = await repo.tokens.read();
    if (tokens == null) {
      state = const AuthSignedOut();
      return;
    }
    try {
      state = AuthSignedIn(await repo.me());
    } on ApiException catch (e) {
      if (e.isNetwork) {
        // Offline at startup: keep the tokens, but we cannot show a user.
        state = const AuthSignedOut();
      } else {
        await repo.expireSession();
        state = const AuthSignedOut();
      }
    }
  }

  /// Called by the login flow (F2) after a successful verify.
  Future<void> verifyOtp(
    AuthMethod method,
    String identifier,
    String code, {
    String? deviceName,
  }) async {
    final me = await ref
        .read(authRepositoryProvider)
        .verifyOtp(method, identifier, code, deviceName: deviceName);
    state = AuthSignedIn(me);
  }

  /// Replaces the Me held in [AuthSignedIn] (e.g. after PATCH /v1/me).
  /// No-op unless signed in.
  void updateMe(Me me) {
    if (state is AuthSignedIn) state = AuthSignedIn(me);
  }

  Future<void> signOut() async {
    await ref.read(authRepositoryProvider).logout();
    state = const AuthSignedOut();
  }
}
