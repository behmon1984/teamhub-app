import 'dart:async';

import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:teamhub_app/api/api_client.dart';
import 'package:teamhub_app/api/models.dart';
import 'package:teamhub_app/api/realtime/realtime_client.dart';
import 'package:teamhub_app/features/auth/data/auth_controller.dart';
import 'package:teamhub_app/features/auth/data/auth_providers.dart';
import 'package:teamhub_app/features/spaces/data/spaces_providers.dart';

import 'fakes.dart';

class MemorySpaceStore implements SelectedSpaceStore {
  MemorySpaceStore([this.id]);
  String? id;

  @override
  Future<String?> read() async => id;

  @override
  Future<void> write(String spaceId) async => id = spaceId;
}

class FakeAuth extends AuthController {
  FakeAuth(this.initial);
  final AuthState initial;
  int signOuts = 0;

  @override
  AuthState build() => initial;

  @override
  Future<void> signOut() async {
    signOuts++;
    state = const AuthSignedOut();
  }
}

AuthState signedIn() => AuthSignedIn(Me.fromJson(meJson()));

/// Realtime client double: events/resync are driven by the test.
class FakeRealtime extends Fake implements RealtimeClient {
  final eventsCtl = StreamController<RealtimeEvent>.broadcast();
  final resyncCtl = StreamController<void>.broadcast();

  @override
  Stream<RealtimeEvent> get events => eventsCtl.stream;
  @override
  Stream<void> get onResync => resyncCtl.stream;
  @override
  void start() {}
  @override
  void stop() {}
  @override
  Future<void> dispose() async {}

  void emit(String type) => eventsCtl.add(
    RealtimeEvent(type: type, id: null, ts: DateTime.now(), data: const {}),
  );
}

Map<String, dynamic> spaceJson(
  String id,
  String name, [
  String role = 'admin',
]) => {'id': id, 'name': name, 'my_role': role};

Map<String, dynamic> pageJson(List<Object> items, [String? next]) => {
  'items': items,
  'next_cursor': next,
};

/// Overrides that make the app shell run without network.
List<Override> shellOverrides({
  required FakeAdapter adapter,
  required FakeRealtime realtime,
  AuthState? auth,
  SelectedSpaceStore? store,
  FakeAuth? fakeAuth,
}) {
  final a = fakeAuth ?? FakeAuth(auth ?? signedIn());
  return [
    authControllerProvider.overrideWith(() => a),
    realtimeClientProvider.overrideWithValue(realtime),
    selectedSpaceStoreProvider.overrideWithValue(store ?? MemorySpaceStore()),
    apiClientProvider.overrideWithValue(
      ApiClient(baseUrl: 'https://api.test')..dio.httpClientAdapter = adapter,
    ),
    unreadDebounceProvider.overrideWithValue(const Duration(milliseconds: 10)),
  ];
}
