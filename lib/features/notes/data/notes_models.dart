// Wire models of the notes / to-dos part of the contract (`Note`, `NoteWrite`,
// `NoteToWorkItem`, `Todo`, `TodoWrite`). Field names are exactly the
// contract's. Dates of to-dos are Gregorian `yyyy-MM-dd` strings; Jalali is a
// display concern (see `week_utils.dart`).
import 'package:json_annotation/json_annotation.dart';

import '../../media/data/media_models.dart';

part 'notes_models.g.dart';

/// `components.schemas.Note`.
@JsonSerializable(fieldRename: FieldRename.snake)
class Note {
  const Note({
    required this.id,
    required this.body,
    required this.createdAt,
    this.title,
    this.voice,
    this.updatedAt,
  });

  factory Note.fromJson(Map<String, dynamic> json) => _$NoteFromJson(json);

  final String id;
  final String? title;
  final String body;
  final VoiceNote? voice;
  final DateTime createdAt;
  final DateTime? updatedAt;

  Map<String, dynamic> toJson() => _$NoteToJson(this);
}

/// `components.schemas.NoteWrite`; only non-null fields are sent (PATCH).
@JsonSerializable(fieldRename: FieldRename.snake, includeIfNull: false)
class NoteWrite {
  const NoteWrite({this.title, this.body, this.voiceId});

  factory NoteWrite.fromJson(Map<String, dynamic> json) =>
      _$NoteWriteFromJson(json);

  final String? title;
  final String? body;
  final String? voiceId;

  Map<String, dynamic> toJson() => _$NoteWriteToJson(this);
}

/// `NoteToWorkItem.kind`.
@JsonEnum()
enum NoteWorkItemKind { task, bug }

/// `components.schemas.NoteToWorkItem` (priority / assignee are optional and
/// left to the server defaults).
@JsonSerializable(fieldRename: FieldRename.snake, includeIfNull: false)
class NoteToWorkItem {
  const NoteToWorkItem({
    required this.projectId,
    required this.kind,
    this.assigneeId,
    this.createInPlane,
  });

  factory NoteToWorkItem.fromJson(Map<String, dynamic> json) =>
      _$NoteToWorkItemFromJson(json);

  final String projectId;
  final NoteWorkItemKind kind;
  final String? assigneeId;
  final bool? createInPlane;

  Map<String, dynamic> toJson() => _$NoteToWorkItemToJson(this);
}

/// The part of `WorkItem` (response of `POST /v1/notes/{id}/to-work-item`)
/// this feature shows: a reference with a link to `/work-items/:id`.
@JsonSerializable(fieldRename: FieldRename.snake)
class WorkItemRef {
  const WorkItemRef({
    required this.id,
    required this.title,
    this.kind,
    this.stateGroup,
  });

  factory WorkItemRef.fromJson(Map<String, dynamic> json) =>
      _$WorkItemRefFromJson(json);

  final String id;
  final String title;
  final NoteWorkItemKind? kind;
  final String? stateGroup;

  /// In-app path of the work item.
  String get path => '/work-items/$id';

  Map<String, dynamic> toJson() => _$WorkItemRefToJson(this);
}

/// `components.schemas.Todo`.
@JsonSerializable(fieldRename: FieldRename.snake)
class Todo {
  const Todo({
    required this.id,
    required this.text,
    required this.date,
    required this.done,
    this.voice,
    this.createdAt,
  });

  factory Todo.fromJson(Map<String, dynamic> json) => _$TodoFromJson(json);

  final String id;
  final String text;

  /// Gregorian `yyyy-MM-dd`.
  final String date;
  final bool done;
  final VoiceNote? voice;
  final DateTime? createdAt;

  Map<String, dynamic> toJson() => _$TodoToJson(this);
}

/// `components.schemas.TodoWrite`; only non-null fields are sent (PATCH).
@JsonSerializable(fieldRename: FieldRename.snake, includeIfNull: false)
class TodoWrite {
  const TodoWrite({this.text, this.date, this.done, this.voiceId});

  factory TodoWrite.fromJson(Map<String, dynamic> json) =>
      _$TodoWriteFromJson(json);

  final String? text;

  /// Gregorian `yyyy-MM-dd`.
  final String? date;
  final bool? done;
  final String? voiceId;

  Map<String, dynamic> toJson() => _$TodoWriteToJson(this);
}
