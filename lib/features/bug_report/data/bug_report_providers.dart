import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../api/api_client.dart' show kInvalidResponseMessage;
import '../../../api/api_exception.dart';
import '../../../api/models.dart' show ErrorCode;
import '../../auth/data/auth_providers.dart';
import 'bug_report_models.dart';
import 'bug_report_repository.dart';

final bugReportRepositoryProvider = Provider<BugReportRepository>((ref) {
  // Reading the auth repository installs the auth interceptor on the client.
  ref.watch(authRepositoryProvider);
  return BugReportRepository(ref.watch(apiClientProvider));
});

/// The text fields of an unsent report, kept in memory while the user moves
/// between tabs. Attachments, voice notes, kind and priority are not kept.
class BugDraft {
  const BugDraft({
    this.title = '',
    this.description = '',
    this.reproSteps = '',
  });

  final String title;
  final String description;
  final String reproSteps;

  bool get isEmpty =>
      title.isEmpty && description.isEmpty && reproSteps.isEmpty;
}

class BugDraftController extends Notifier<BugDraft> {
  @override
  BugDraft build() => const BugDraft();

  void update(BugDraft draft) => state = draft;

  void clear() => state = const BugDraft();
}

/// Not auto-disposed: the draft lives as long as the app scope.
final bugDraftProvider = NotifierProvider<BugDraftController, BugDraft>(
  BugDraftController.new,
);

enum BugSubmitStatus { idle, sending, success, error }

class BugSubmitState {
  const BugSubmitState({
    this.status = BugSubmitStatus.idle,
    this.created,
    this.error,
  });

  final BugSubmitStatus status;
  final CreatedWorkItem? created;
  final ApiException? error;

  bool get isSending => status == BugSubmitStatus.sending;
}

/// Sends one report. Failures keep the form input (the widget decides what to
/// clear); success is shown once and then [acknowledge]d.
class BugSubmitController extends Notifier<BugSubmitState> {
  @override
  BugSubmitState build() => const BugSubmitState();

  Future<void> submit(String projectId, BugReportCreate body) async {
    if (state.isSending) return;
    state = const BugSubmitState(status: BugSubmitStatus.sending);
    try {
      final created = await ref
          .read(bugReportRepositoryProvider)
          .submit(projectId, body);
      state = BugSubmitState(status: BugSubmitStatus.success, created: created);
    } on ApiException catch (e) {
      state = BugSubmitState(status: BugSubmitStatus.error, error: e);
    } catch (_) {
      // Never leave the form stuck in `sending`.
      state = const BugSubmitState(
        status: BugSubmitStatus.error,
        error: ApiException(
          status: null,
          code: ErrorCode.unknown,
          message: kInvalidResponseMessage,
        ),
      );
    }
  }

  /// Dismisses the success/error banner.
  void acknowledge() => state = const BugSubmitState();
}

final bugSubmitProvider = NotifierProvider<BugSubmitController, BugSubmitState>(
  BugSubmitController.new,
);
