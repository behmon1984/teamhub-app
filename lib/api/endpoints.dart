/// The ONLY place API paths live. Every operation the app calls is listed here
/// and is checked against `contract/openapi.yaml` by `test/contract_test.dart`.
/// Later sub-tasks add their endpoints to [Endpoints.all].
class Endpoint {
  const Endpoint(this.method, this.path, {this.requiresAuth = true});

  /// Upper-case HTTP method.
  final String method;

  /// Path template exactly as in the contract, e.g. `/v1/channels/{channel_id}`.
  final String path;

  /// False for the public auth endpoints (no `Authorization` header).
  final bool requiresAuth;

  /// Fills `{name}` placeholders (values are URL-encoded).
  String resolve([Map<String, String> params = const {}]) {
    return path.replaceAllMapped(RegExp(r'\{(\w+)\}'), (m) {
      final v = params[m[1]];
      if (v == null) {
        throw ArgumentError('Missing path parameter ${m[1]} for $path');
      }
      return Uri.encodeComponent(v);
    });
  }

  @override
  String toString() => '$method $path';
}

abstract final class Endpoints {
  /// Contract 1.1. Joins [all] once `contract/openapi.yaml` is re-vendored
  /// (`test/contract_test.dart` fails until it does).
  static const authMethods = Endpoint(
    'GET',
    '/v1/auth/methods',
    requiresAuth: false,
  );
  static const otpSend = Endpoint(
    'POST',
    '/v1/auth/otp/send',
    requiresAuth: false,
  );
  static const otpVerify = Endpoint(
    'POST',
    '/v1/auth/otp/verify',
    requiresAuth: false,
  );
  static const refresh = Endpoint(
    'POST',
    '/v1/auth/refresh',
    requiresAuth: false,
  );
  static const logout = Endpoint('POST', '/v1/auth/logout');
  static const me = Endpoint('GET', '/v1/me');
  static const updateMe = Endpoint('PATCH', '/v1/me');
  static const listSessions = Endpoint('GET', '/v1/me/sessions');
  static const revokeSession = Endpoint(
    'DELETE',
    '/v1/me/sessions/{session_id}',
  );

  // Spaces / projects / members / unread (F3).
  static const spaces = Endpoint('GET', '/v1/spaces');
  static const space = Endpoint('GET', '/v1/spaces/{space_id}');
  static const spaceProjects = Endpoint(
    'GET',
    '/v1/spaces/{space_id}/projects',
  );
  static const spaceMembers = Endpoint('GET', '/v1/spaces/{space_id}/members');
  static const project = Endpoint('GET', '/v1/projects/{project_id}');
  static const projectMembers = Endpoint(
    'GET',
    '/v1/projects/{project_id}/members',
  );
  static const unread = Endpoint('GET', '/v1/unread');
  // Project management (superadmin only; `/v1/admin` is hidden from others).
  static const adminSpaces = Endpoint('GET', '/v1/admin/spaces');
  static const adminSpaceMembers = Endpoint(
    'GET',
    '/v1/admin/spaces/{space_id}/members',
  );
  static const adminProjects = Endpoint(
    'GET',
    '/v1/admin/spaces/{space_id}/projects',
  );
  static const adminCreateProject = Endpoint(
    'POST',
    '/v1/admin/spaces/{space_id}/projects',
  );
  static const adminUpdateProject = Endpoint(
    'PATCH',
    '/v1/admin/projects/{project_id}',
  );
  static const adminDeleteProject = Endpoint(
    'DELETE',
    '/v1/admin/projects/{project_id}',
  );
  // Media (F6)
  static const uploadAttachment = Endpoint('POST', '/v1/uploads');
  static const attachment = Endpoint('GET', '/v1/attachments/{attachment_id}');
  static const uploadVoice = Endpoint('POST', '/v1/voice');
  static const voice = Endpoint('GET', '/v1/voice/{voice_id}');
  static const retryVoice = Endpoint('POST', '/v1/voice/{voice_id}/retry');
  // Bug/task report form (F7)
  static const createBugReport = Endpoint(
    'POST',
    '/v1/projects/{project_id}/bug-reports',
  );
  // AI / MCP tokens (F9)
  static const mcpTokens = Endpoint('GET', '/v1/me/mcp-tokens');
  static const createMcpToken = Endpoint('POST', '/v1/me/mcp-tokens');
  static const revokeMcpToken = Endpoint(
    'DELETE',
    '/v1/me/mcp-tokens/{token_id}',
  );
  // Reports (F9)
  static const digest = Endpoint('GET', '/v1/spaces/{space_id}/digest');
  static const spaceEvents = Endpoint('GET', '/v1/spaces/{space_id}/events');

  // Progress / work items (F4)
  static const spaceProgress = Endpoint(
    'GET',
    '/v1/spaces/{space_id}/progress',
  );
  static const projectProgress = Endpoint(
    'GET',
    '/v1/projects/{project_id}/progress',
  );
  static const workItems = Endpoint(
    'GET',
    '/v1/projects/{project_id}/work-items',
  );
  static const workItem = Endpoint('GET', '/v1/work-items/{work_item_id}');
  static const updateWorkItem = Endpoint(
    'PATCH',
    '/v1/work-items/{work_item_id}',
  );
  static const comments = Endpoint(
    'GET',
    '/v1/work-items/{work_item_id}/comments',
  );
  static const createComment = Endpoint(
    'POST',
    '/v1/work-items/{work_item_id}/comments',
  );
  static const addRelation = Endpoint(
    'POST',
    '/v1/work-items/{work_item_id}/relations',
  );
  static const removeRelation = Endpoint(
    'DELETE',
    '/v1/work-items/{work_item_id}/relations/{related_id}',
  );

  // Messages (F5)
  static const spaceChannels = Endpoint(
    'GET',
    '/v1/spaces/{space_id}/channels',
  );
  static const listMessages = Endpoint(
    'GET',
    '/v1/channels/{channel_id}/messages',
  );
  static const postMessage = Endpoint(
    'POST',
    '/v1/channels/{channel_id}/messages',
  );
  static const markChannelRead = Endpoint(
    'POST',
    '/v1/channels/{channel_id}/read',
  );
  static const editMessage = Endpoint('PATCH', '/v1/messages/{message_id}');
  static const deleteMessage = Endpoint('DELETE', '/v1/messages/{message_id}');
  static const messageToWorkItem = Endpoint(
    'POST',
    '/v1/messages/{message_id}/work-item',
  );

  // Notes, to-dos, notifications, push (F8).
  static const notes = Endpoint('GET', '/v1/notes');
  static const createNote = Endpoint('POST', '/v1/notes');
  static const note = Endpoint('GET', '/v1/notes/{note_id}');
  static const updateNote = Endpoint('PATCH', '/v1/notes/{note_id}');
  static const deleteNote = Endpoint('DELETE', '/v1/notes/{note_id}');
  static const noteToWorkItem = Endpoint(
    'POST',
    '/v1/notes/{note_id}/to-work-item',
  );
  static const todos = Endpoint('GET', '/v1/todos');
  static const createTodo = Endpoint('POST', '/v1/todos');
  static const updateTodo = Endpoint('PATCH', '/v1/todos/{todo_id}');
  static const deleteTodo = Endpoint('DELETE', '/v1/todos/{todo_id}');
  static const notifications = Endpoint('GET', '/v1/notifications');
  static const notificationsUnreadCount = Endpoint(
    'GET',
    '/v1/notifications/unread-count',
  );
  static const notificationRead = Endpoint(
    'POST',
    '/v1/notifications/{notification_id}/read',
  );
  static const notificationsReadAll = Endpoint(
    'POST',
    '/v1/notifications/read-all',
  );
  static const notificationPrefs = Endpoint(
    'GET',
    '/v1/notifications/preferences',
  );
  static const setNotificationPrefs = Endpoint(
    'PUT',
    '/v1/notifications/preferences',
  );
  static const vapidKey = Endpoint('GET', '/v1/push/vapid-key');
  static const createPushSubscription = Endpoint(
    'POST',
    '/v1/push/subscriptions',
  );

  static const all = <Endpoint>[
    otpSend,
    otpVerify,
    authMethods,
    refresh,
    logout,
    me,
    updateMe,
    listSessions,
    revokeSession,
    spaces,
    space,
    spaceProjects,
    spaceMembers,
    project,
    projectMembers,
    unread,
    adminSpaces,
    adminSpaceMembers,
    adminProjects,
    adminCreateProject,
    adminUpdateProject,
    adminDeleteProject,
    uploadAttachment,
    attachment,
    uploadVoice,
    voice,
    retryVoice,
    // F4
    spaceProgress,
    projectProgress,
    workItems,
    workItem,
    updateWorkItem,
    comments,
    createComment,
    addRelation,
    removeRelation,
    createBugReport, // F7
    // F5
    spaceChannels,
    listMessages,
    postMessage,
    markChannelRead,
    editMessage,
    deleteMessage,
    messageToWorkItem,
    // F8
    notes,
    createNote,
    note,
    updateNote,
    deleteNote,
    noteToWorkItem,
    todos,
    createTodo,
    updateTodo,
    deleteTodo,
    notifications,
    notificationsUnreadCount,
    notificationRead,
    notificationsReadAll,
    notificationPrefs,
    setNotificationPrefs,
    vapidKey,
    createPushSubscription,
    // F9
    mcpTokens,
    createMcpToken,
    revokeMcpToken,
    digest,
    spaceEvents,
  ];
}
