// Wire models of the superadmin project management endpoints. Hand-written
// (no codegen): the request bodies need "absent" vs "null" semantics.

/// `components.schemas.AdminSpace` (GET /v1/admin/spaces).
class AdminSpace {
  const AdminSpace({
    required this.id,
    required this.name,
    this.memberCount,
    this.projectCount,
  });

  factory AdminSpace.fromJson(Map<String, dynamic> json) => AdminSpace(
    id: json['id'] as String,
    name: json['name'] as String,
    memberCount: json['member_count'] as int?,
    projectCount: json['project_count'] as int?,
  );

  final String id;
  final String name;
  final int? memberCount;
  final int? projectCount;
}

/// `components.schemas.ProjectCreate`.
class ProjectCreate {
  const ProjectCreate({
    required this.name,
    this.description,
    this.hidden = false,
    this.planeProjectId,
    this.memberIds = const [],
  });

  final String name;
  final String? description;
  final bool hidden;
  final String? planeProjectId;
  final List<String> memberIds;

  Map<String, dynamic> toJson() => <String, dynamic>{
    'name': name,
    if (description != null) 'description': description,
    'hidden': hidden,
    if (planeProjectId != null) 'plane_project_id': planeProjectId,
    'member_ids': memberIds,
  };
}

/// `components.schemas.ProjectUpdate`: only the fields set here are sent.
/// [clearPlaneProjectId] sends an explicit `null` (unlink from Plane).
class ProjectUpdate {
  const ProjectUpdate({
    this.name,
    this.description,
    this.hidden,
    this.planeProjectId,
    this.clearPlaneProjectId = false,
    this.memberIds,
  });

  final String? name;
  final String? description;
  final bool? hidden;
  final String? planeProjectId;
  final bool clearPlaneProjectId;
  final List<String>? memberIds;

  Map<String, dynamic> toJson() => <String, dynamic>{
    'name': ?name,
    'description': ?description,
    'hidden': ?hidden,
    if (clearPlaneProjectId)
      'plane_project_id': null
    else
      'plane_project_id': ?planeProjectId,
    'member_ids': ?memberIds,
  };
}
