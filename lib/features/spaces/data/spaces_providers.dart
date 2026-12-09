import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../api/realtime/realtime_client.dart';
import '../../auth/data/auth_controller.dart';
import '../../auth/data/auth_providers.dart';
import 'models.dart';
import 'spaces_repository.dart';

/// API failures are shown with a retry button, not retried silently.
Duration? _noRetry(int retryCount, Object error) => null;

final spacesRepositoryProvider = Provider<SpacesRepository>(
  (ref) => SpacesRepository(ref.watch(apiClientProvider)),
);

/// Id of the signed-in user, null otherwise. Every provider below watches it,
/// so all cached data is dropped on sign-out / user switch.
final _userIdProvider = Provider<String?>((ref) {
  final auth = ref.watch(authControllerProvider);
  return auth is AuthSignedIn ? auth.me.id : null;
});

/// Local persistence of the selected space id.
abstract class SelectedSpaceStore {
  Future<String?> read();
  Future<void> write(String spaceId);
}

class PrefsSelectedSpaceStore implements SelectedSpaceStore {
  static const _key = 'current_space_id';
  final _prefs = SharedPreferencesAsync();

  @override
  Future<String?> read() => _prefs.getString(_key);

  @override
  Future<void> write(String spaceId) => _prefs.setString(_key, spaceId);
}

final selectedSpaceStoreProvider = Provider<SelectedSpaceStore>(
  (ref) => PrefsSelectedSpaceStore(),
);

/// Spaces the user belongs to. Refresh: `ref.invalidate(spacesProvider)` or
/// `await ref.refresh(spacesProvider.future)`.
final spacesProvider = FutureProvider<List<Space>>((ref) {
  if (ref.watch(_userIdProvider) == null) return const <Space>[];
  return ref.watch(spacesRepositoryProvider).listSpaces();
}, retry: _noRetry);

/// The space every tab works in: the persisted selection, else the first
/// space. A stored id that GET /v1/spaces no longer returns falls back to the
/// first space. Data is null when the user has no space (show the empty
/// state). Switch with `ref.read(currentSpaceProvider.notifier).select(space)`.
final currentSpaceProvider = AsyncNotifierProvider<CurrentSpace, Space?>(
  CurrentSpace.new,
  retry: _noRetry,
);

class CurrentSpace extends AsyncNotifier<Space?> {
  @override
  Future<Space?> build() async {
    final spaces = await ref.watch(spacesProvider.future);
    if (spaces.isEmpty) return null;
    final storedId = await ref.read(selectedSpaceStoreProvider).read();
    for (final s in spaces) {
      if (s.id == storedId) return s;
    }
    return spaces.first;
  }

  /// Makes [space] the current one and persists the choice.
  Future<void> select(Space space) async {
    await ref.read(selectedSpaceStoreProvider).write(space.id);
    state = AsyncData(space);
  }
}

/// Projects of a space visible to me. Refresh: `ref.invalidate(...)` or
/// `await ref.refresh(projectsProvider(id).future)`.
final projectsProvider = FutureProvider.family<List<Project>, String>((
  ref,
  spaceId,
) {
  ref.watch(_userIdProvider);
  return ref.watch(spacesRepositoryProvider).listProjects(spaceId);
}, retry: _noRetry);

/// Members of a space (phone only for admins). Refresh as [projectsProvider].
final membersProvider = FutureProvider.family<List<Member>, String>((
  ref,
  spaceId,
) {
  ref.watch(_userIdProvider);
  return ref.watch(spacesRepositoryProvider).listMembers(spaceId);
}, retry: _noRetry);

/// Members of one project. Refresh as [projectsProvider].
final projectMembersProvider = FutureProvider.family<List<Member>, String>((
  ref,
  projectId,
) {
  ref.watch(_userIdProvider);
  return ref.watch(spacesRepositoryProvider).listProjectMembers(projectId);
}, retry: _noRetry);

/// Unread counts across my channels. Read `ref.watch(unreadProvider).value`
/// (keeps the previous value while reloading). Refreshed by
/// [unreadSyncProvider]; manual: `ref.invalidate(unreadProvider)`.
final unreadProvider = FutureProvider<UnreadCounts>((ref) {
  if (ref.watch(_userIdProvider) == null) return UnreadCounts.empty;
  return ref.watch(spacesRepositoryProvider).unread();
}, retry: _noRetry);

/// Realtime events that change unread counts or notifications.
const unreadEventTypes = {
  'message.created',
  'read.updated',
  'notification.created',
};

/// Delay that merges a burst of events into one GET /v1/unread.
final unreadDebounceProvider = Provider<Duration>(
  (ref) => const Duration(milliseconds: 300),
);

/// Keeps [unreadProvider] fresh: refetches on app resume, on realtime resync
/// and on [unreadEventTypes] events. Watched once by the app shell. Does not
/// start/stop the realtime client or subscribe channels.
final unreadSyncProvider = Provider<void>((ref) {
  final RealtimeClient client = ref.watch(realtimeClientProvider);
  final debounce = ref.watch(unreadDebounceProvider);
  Timer? timer;

  void refresh() {
    timer?.cancel();
    timer = Timer(debounce, () => ref.invalidate(unreadProvider));
  }

  final eventSub = client.events
      .where((e) => unreadEventTypes.contains(e.type))
      .listen((_) => refresh());
  final resyncSub = client.onResync.listen((_) => refresh());
  final lifecycle = AppLifecycleListener(onResume: refresh);

  ref.onDispose(() {
    timer?.cancel();
    eventSub.cancel();
    resyncSub.cancel();
    lifecycle.dispose();
  });
});
