import '../../../api/api_client.dart';
import '../../../api/endpoints.dart';
import '../../../api/pagination.dart';
import 'notes_models.dart';

/// My private notes. Every failure is an `ApiException`.
class NotesRepository {
  NotesRepository(this._api);

  final ApiClient _api;

  /// One page of notes (newest first as the server orders them).
  Future<CursorPage<Note>> listPage({String? cursor, int limit = 30}) {
    return _api.sendFor(
      Endpoints.notes,
      (json) => CursorPage.fromJson(json, Note.fromJson),
      query: <String, dynamic>{'limit': limit, 'cursor': ?cursor},
    );
  }

  Future<Note> get(String id) =>
      _api.sendFor(Endpoints.note, Note.fromJson, pathParams: {'note_id': id});

  Future<Note> create(NoteWrite body) =>
      _api.sendFor(Endpoints.createNote, Note.fromJson, data: body.toJson());

  Future<Note> update(String id, NoteWrite body) => _api.sendFor(
    Endpoints.updateNote,
    Note.fromJson,
    pathParams: {'note_id': id},
    data: body.toJson(),
  );

  Future<void> delete(String id) async {
    await _api.send(Endpoints.deleteNote, pathParams: {'note_id': id});
  }

  /// Moves the note to a task / bug of [body.projectId]'s project.
  Future<WorkItemRef> toWorkItem(String id, NoteToWorkItem body) =>
      _api.sendFor(
        Endpoints.noteToWorkItem,
        WorkItemRef.fromJson,
        pathParams: {'note_id': id},
        data: body.toJson(),
      );
}

/// My to-dos.
class TodosRepository {
  TodosRepository(this._api, {this.pageSize = 100});

  final ApiClient _api;
  final int pageSize;

  /// To-dos of the Saturday–Friday week containing [weekOf] and/or exactly on
  /// [date] (both Gregorian `yyyy-MM-dd`); follows `next_cursor` to the end.
  Future<List<Todo>> list({String? weekOf, String? date}) {
    return fetchAllPages<Todo>((cursor) async {
      return _api.sendFor(
        Endpoints.todos,
        (json) => CursorPage.fromJson(json, Todo.fromJson),
        query: <String, dynamic>{
          'limit': pageSize,
          'cursor': ?cursor,
          'week_of': ?weekOf,
          'date': ?date,
        },
      );
    });
  }

  Future<Todo> create(TodoWrite body) =>
      _api.sendFor(Endpoints.createTodo, Todo.fromJson, data: body.toJson());

  Future<Todo> update(String id, TodoWrite body) => _api.sendFor(
    Endpoints.updateTodo,
    Todo.fromJson,
    pathParams: {'todo_id': id},
    data: body.toJson(),
  );

  Future<void> delete(String id) async {
    await _api.send(Endpoints.deleteTodo, pathParams: {'todo_id': id});
  }
}
