import 'package:flutter_test/flutter_test.dart';
import 'package:teamhub_app/api/api_client.dart';
import 'package:teamhub_app/api/api_exception.dart';
import 'package:teamhub_app/api/endpoints.dart';
import 'package:teamhub_app/api/models.dart';
import 'package:teamhub_app/features/account/data/account_repository.dart';
import 'package:teamhub_app/features/ai/data/mcp_tokens_repository.dart';
import 'package:teamhub_app/features/bug_report/data/bug_report_models.dart';
import 'package:teamhub_app/features/bug_report/data/bug_report_repository.dart';
import 'package:teamhub_app/features/messages/data/messages_repository.dart';
import 'package:teamhub_app/features/notes/data/notes_repository.dart';
import 'package:teamhub_app/features/spaces/data/spaces_repository.dart';

import 'support/fakes.dart';

const _id = '00000000-0000-0000-0000-000000000001';

ApiClient _api(Object body) {
  final a = FakeAdapter((o) => jsonBody(body));
  return ApiClient(baseUrl: 'https://api.test')..dio.httpClientAdapter = a;
}

Matcher get _parseFailure => throwsA(
  isA<ApiException>()
      .having((e) => e.code, 'code', ErrorCode.unknown)
      .having((e) => e.message, 'message', kInvalidResponseMessage),
);

void main() {
  test('OtpSendAccepted defaults retry_after_seconds to 120', () {
    expect(OtpSendAccepted.fromJson({'message': 'x'}).retryAfterSeconds, 120);
    expect(
      OtpSendAccepted.fromJson({'retry_after_seconds': 30}).retryAfterSeconds,
      30,
    );
  });

  test(
    'TokenPair without session_id still fails (as ApiException via sendFor)',
    () async {
      final api = _api({'access_token': 'a', 'refresh_token': 'r'});
      await expectLater(
        api.sendFor(Endpoints.otpVerify, TokenPair.fromJson),
        _parseFailure,
      );
    },
  );

  test('guardParse maps TypeError / FormatException to ApiException', () {
    expect(() => guardParse<int>(() => 'x' as int), _parseFailure);
    expect(() => guardParse<int>(() => int.parse('x')), _parseFailure);
  });

  test('guardParse keeps an ApiException as is', () {
    const e = ApiException.network();
    expect(() => guardParse<int>(() => throw e), throwsA(same(e)));
  });

  test('repositories turn a parse error into ApiException', () async {
    // A body of the right shape (object) but wrong field types.
    final bad = {
      'id': 1,
      'items': [1],
      'name': 5,
    };
    await expectLater(SpacesRepository(_api(bad)).getSpace(_id), _parseFailure);
    await expectLater(SpacesRepository(_api(bad)).listSpaces(), _parseFailure);
    await expectLater(SpacesRepository(_api(bad)).unread(), _parseFailure);
    await expectLater(AccountRepository(_api(bad)).getMe(), _parseFailure);
    await expectLater(
      AccountRepository(_api(bad)).listSessions(),
      _parseFailure,
    );
    await expectLater(NotesRepository(_api(bad)).get(_id), _parseFailure);
    await expectLater(
      MessagesRepository(_api(bad)).listChannels(_id),
      _parseFailure,
    );
    await expectLater(McpTokensRepository(_api(bad)).list(), _parseFailure);
    await expectLater(
      BugReportRepository(
        _api(bad),
      ).submit(_id, const BugReportCreate(title: 't')),
      _parseFailure,
    );
  });
}
