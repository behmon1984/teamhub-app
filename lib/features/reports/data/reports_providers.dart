import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../api/pagination.dart';
import '../../auth/data/auth_controller.dart';
import '../../auth/data/auth_providers.dart';
import 'reports_models.dart';
import 'reports_repository.dart';

/// API failures are shown with a retry button, not retried silently.
Duration? _noRetry(int retryCount, Object error) => null;

final reportsRepositoryProvider = Provider<ReportsRepository>(
  (ref) => ReportsRepository(ref.watch(apiClientProvider)),
);

/// The weekly digest of [spaceId]. Refresh: `ref.invalidate(digestProvider(id))`.
final digestProvider = FutureProvider.family<Digest, String>((ref, spaceId) {
  if (ref.watch(authControllerProvider) is! AuthSignedIn) {
    throw const SignedOutException();
  }
  return ref.watch(reportsRepositoryProvider).digest(spaceId);
}, retry: _noRetry);

/// Progress of [spaceId] (all visible projects, KPIs and sync health).
final spaceProgressProvider = FutureProvider.family<SpaceProgress, String>((
  ref,
  spaceId,
) {
  if (ref.watch(authControllerProvider) is! AuthSignedIn) {
    throw const SignedOutException();
  }
  return ref.watch(reportsRepositoryProvider).progress(spaceId);
}, retry: _noRetry);

/// Raised when a report is read without a signed-in user.
class SignedOutException implements Exception {
  const SignedOutException();
  @override
  String toString() => 'SignedOutException';
}

/// The event feed of one space, loaded page by page. [SpaceEvents.loadMore]
/// appends the next page; a failed page keeps the items already shown.
final spaceEventsProvider =
    AsyncNotifierProvider.family<SpaceEvents, CursorPage<Event>, String>(
      SpaceEvents.new,
      retry: _noRetry,
    );

class SpaceEvents extends AsyncNotifier<CursorPage<Event>> {
  SpaceEvents(this.spaceId);

  final String spaceId;

  @override
  Future<CursorPage<Event>> build() {
    if (ref.watch(authControllerProvider) is! AuthSignedIn) {
      throw const SignedOutException();
    }
    return ref.watch(reportsRepositoryProvider).events(spaceId);
  }

  /// Fetches the next page and appends it. Throws [ApiException] on failure,
  /// leaving the current items in place.
  Future<void> loadMore() async {
    final current = state.value;
    if (current == null || !current.hasMore) return;
    final page = await ref
        .read(reportsRepositoryProvider)
        .events(spaceId, cursor: current.nextCursor);
    state = AsyncData(
      CursorPage<Event>(
        items: [...current.items, ...page.items],
        nextCursor: page.nextCursor,
      ),
    );
  }
}
