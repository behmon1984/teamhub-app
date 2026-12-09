import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/data/auth_controller.dart';
import '../../auth/data/auth_providers.dart';
import 'notes_models.dart';
import 'notes_repository.dart';

/// API failures are shown with a retry button, not retried silently.
Duration? _noRetry(int retryCount, Object error) => null;

final notesRepositoryProvider = Provider<NotesRepository>(
  (ref) => NotesRepository(ref.watch(apiClientProvider)),
);

final todosRepositoryProvider = Provider<TodosRepository>(
  (ref) => TodosRepository(ref.watch(apiClientProvider)),
);

/// Signed-in user id; the providers below watch it so private data is
/// dropped on sign-out / user switch.
final _userIdProvider = Provider<String?>((ref) {
  final auth = ref.watch(authControllerProvider);
  return auth is AuthSignedIn ? auth.me.id : null;
});

/// To-dos of the week whose Saturday is the Gregorian `yyyy-MM-dd` argument.
/// Refresh with `ref.invalidate(todosWeekProvider)` (all weeks).
final todosWeekProvider = FutureProvider.family<List<Todo>, String>((
  ref,
  weekStartDate,
) {
  ref.watch(_userIdProvider);
  return ref.watch(todosRepositoryProvider).list(weekOf: weekStartDate);
}, retry: _noRetry);

/// The loaded part of the notes list.
class NotesState {
  const NotesState({
    required this.items,
    this.nextCursor,
    this.loadingMore = false,
  });

  final List<Note> items;
  final String? nextCursor;
  final bool loadingMore;

  bool get hasMore => nextCursor != null;

  NotesState copyWith({
    List<Note>? items,
    String? nextCursor,
    bool clearCursor = false,
    bool? loadingMore,
  }) => NotesState(
    items: items ?? this.items,
    nextCursor: clearCursor ? null : (nextCursor ?? this.nextCursor),
    loadingMore: loadingMore ?? this.loadingMore,
  );
}

final notesProvider = AsyncNotifierProvider<NotesController, NotesState>(
  NotesController.new,
  retry: _noRetry,
);

/// My notes with local create / update / delete (the list is patched in place,
/// no refetch). Mutations throw `ApiException` to the caller.
class NotesController extends AsyncNotifier<NotesState> {
  @override
  Future<NotesState> build() async {
    ref.watch(_userIdProvider);
    final page = await ref.watch(notesRepositoryProvider).listPage();
    return NotesState(items: page.items, nextCursor: page.nextCursor);
  }

  Future<void> loadMore() async {
    final s = state.value;
    if (s == null || !s.hasMore || s.loadingMore) return;
    state = AsyncData(s.copyWith(loadingMore: true));
    try {
      final page = await ref
          .read(notesRepositoryProvider)
          .listPage(cursor: s.nextCursor);
      final cur = state.value ?? s;
      final known = {for (final n in cur.items) n.id};
      state = AsyncData(
        NotesState(
          items: [
            ...cur.items,
            for (final n in page.items)
              if (!known.contains(n.id)) n,
          ],
          nextCursor: page.nextCursor,
        ),
      );
    } catch (_) {
      state = AsyncData((state.value ?? s).copyWith(loadingMore: false));
      rethrow;
    }
  }

  Future<Note> create(NoteWrite body) async {
    final note = await ref.read(notesRepositoryProvider).create(body);
    final s = state.value ?? const NotesState(items: []);
    state = AsyncData(s.copyWith(items: [note, ...s.items]));
    return note;
  }

  Future<Note> updateNote(String id, NoteWrite body) async {
    final note = await ref.read(notesRepositoryProvider).update(id, body);
    final s = state.value;
    if (s != null) {
      state = AsyncData(
        s.copyWith(items: [for (final n in s.items) n.id == id ? note : n]),
      );
    }
    return note;
  }

  Future<void> deleteNote(String id) async {
    await ref.read(notesRepositoryProvider).delete(id);
    final s = state.value;
    if (s != null) {
      state = AsyncData(
        s.copyWith(
          items: [
            for (final n in s.items)
              if (n.id != id) n,
          ],
        ),
      );
    }
  }
}
