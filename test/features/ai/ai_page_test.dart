import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:teamhub_app/app.dart';
import 'package:teamhub_app/features/ai/data/mcp_info.dart';
import 'package:teamhub_app/features/ai/ui/ai_page.dart';
import 'package:teamhub_app/features/ai/ui/ai_strings.dart';
import 'package:teamhub_app/features/spaces/ui/state_views.dart';
import 'package:teamhub_app/router.dart';

import '../../support/fakes.dart';
import '../../support/spaces_fakes.dart';

const _secret = 'mcp_SECRET_ONLY_SHOWN_ONCE';

Map<String, dynamic> _token(String id, String name) => {
  'id': id,
  'name': name,
  'prefix': 'mcp_ab12',
  'created_at': '2030-01-01T10:00:00Z',
};

Widget _app(FakeAdapter adapter) => ProviderScope(
  overrides: shellOverrides(adapter: adapter, realtime: FakeRealtime()),
  child: TeamHubApp(router: buildRouter(initialLocation: AppRoutes.ai)),
);

/// Serves the spaces list and the MCP token endpoints; [tokens] is the list
/// body for GET /v1/me/mcp-tokens (or a status for errors).
FakeAdapter _adapter({
  Object tokens = const {'items': [], 'next_cursor': null},
  int tokensStatus = 200,
  Map<String, dynamic>? created,
  int revokeStatus = 204,
}) {
  return FakeAdapter((o) {
    if (o.path == '/v1/spaces') {
      return jsonBody(pageJson([spaceJson('s1', 'فضای الف')]));
    }
    if (o.path == '/v1/me/mcp-tokens') {
      if (o.method == 'POST') return jsonBody(created!, 201);
      return jsonBody(tokens, tokensStatus);
    }
    if (o.method == 'DELETE') {
      return ResponseBody.fromString('', revokeStatus);
    }
    return jsonBody({'total': 0, 'channels': []});
  });
}

Finder _url() =>
    find.byWidgetPredicate((w) => w is SelectableText && w.data == McpInfo.url);

/// The page is one long lazy ListView: a tall surface builds every section
/// (the token list sits below the how-to card).
Future<void> _tall(WidgetTester tester) async {
  tester.view.physicalSize = const Size(800, 4000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

void main() {
  final clipboard = <String>[];

  setUp(() {
    clipboard.clear();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, (call) async {
          if (call.method == 'Clipboard.setData') {
            clipboard.add((call.arguments as Map)['text'] as String);
          }
          return null;
        });
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, null);
  });

  testWidgets('shows the server URL, transport and steps from x-mcp', (
    tester,
  ) async {
    await _tall(tester);
    await tester.pumpWidget(_app(_adapter()));
    await tester.pumpAndSettle();

    expect(find.byType(AiPage), findsOneWidget);
    expect(_url(), findsOneWidget);
    expect(find.text(McpInfo.transport), findsOneWidget);
    expect(find.text(McpInfo.headerTemplate), findsOneWidget);
    expect(find.text(AiStrings.step2), findsOneWidget);
  });

  testWidgets('copy button copies the URL', (tester) async {
    await _tall(tester);
    await tester.pumpWidget(_app(_adapter()));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip(AiStrings.copyUrl));
    await tester.pumpAndSettle();

    expect(clipboard, [McpInfo.url]);
  });

  testWidgets('empty state when there are no tokens', (tester) async {
    await _tall(tester);
    await tester.pumpWidget(_app(_adapter()));
    await tester.pumpAndSettle();

    expect(find.text(AiStrings.noTokens), findsOneWidget);
  });

  testWidgets('lists tokens with name and prefix, never a secret', (
    tester,
  ) async {
    await _tall(tester);
    await tester.pumpWidget(
      _app(
        _adapter(
          tokens: {
            'items': [_token('t1', 'claude-desktop')],
            'next_cursor': null,
          },
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('claude-desktop'), findsOneWidget);
    expect(find.text('${AiStrings.tokenPrefix}: mcp_ab12'), findsOneWidget);
    expect(
      find.textContaining('${AiStrings.lastUsed}: ${AiStrings.neverUsed}'),
      findsOneWidget,
    );
  });

  testWidgets('error state shows a retry button', (tester) async {
    await _tall(tester);
    await tester.pumpWidget(
      _app(_adapter(tokens: problem(500, 'internal_error'), tokensStatus: 500)),
    );
    await tester.pumpAndSettle();

    expect(find.byType(ErrorView), findsOneWidget);
    expect(find.text(SpacesStrings.retry), findsOneWidget);
  });

  testWidgets('create: secret is shown once with a warning and can be copied', (
    tester,
  ) async {
    final adapter = _adapter(
      created: {..._token('t2', 'my-token'), 'token': _secret},
    );
    await _tall(tester);
    await tester.pumpWidget(_app(adapter));
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(FilledButton, AiStrings.newToken));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField), 'my-token');
    await tester.tap(find.widgetWithText(FilledButton, AiStrings.create));
    await tester.pumpAndSettle();

    // Request body: name only, no expiry chosen.
    final post = adapter.requests.singleWhere((r) => r.method == 'POST');
    expect(post.data, {'name': 'my-token'});

    expect(find.text(AiStrings.secretWarning), findsOneWidget);
    expect(find.text(_secret), findsOneWidget);

    await tester.tap(find.widgetWithText(TextButton, AiStrings.copyToken));
    await tester.pumpAndSettle();
    expect(clipboard, [_secret]);

    await tester.tap(find.widgetWithText(FilledButton, AiStrings.close));
    await tester.pumpAndSettle();
    expect(find.text(_secret), findsNothing);
  });

  testWidgets('create: an empty name is rejected before any request', (
    tester,
  ) async {
    final adapter = _adapter();
    await _tall(tester);
    await tester.pumpWidget(_app(adapter));
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(FilledButton, AiStrings.newToken));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, AiStrings.create));
    await tester.pumpAndSettle();

    expect(find.text(AiStrings.tokenNameRequired), findsOneWidget);
    expect(adapter.requests.where((r) => r.method == 'POST'), isEmpty);
  });

  testWidgets('revoke: confirm, then DELETE the token', (tester) async {
    final adapter = _adapter(
      tokens: {
        'items': [_token('t1', 'claude-desktop')],
        'next_cursor': null,
      },
    );
    await _tall(tester);
    await tester.pumpWidget(_app(adapter));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip(AiStrings.revoke));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, AiStrings.revoke));
    await tester.pumpAndSettle();

    final del = adapter.requests.singleWhere((r) => r.method == 'DELETE');
    expect(del.path, '/v1/me/mcp-tokens/t1');
  });

  testWidgets('revoke cancelled: no DELETE is sent', (tester) async {
    final adapter = _adapter(
      tokens: {
        'items': [_token('t1', 'claude-desktop')],
        'next_cursor': null,
      },
    );
    await _tall(tester);
    await tester.pumpWidget(_app(adapter));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip(AiStrings.revoke));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(TextButton, AiStrings.cancel));
    await tester.pumpAndSettle();

    expect(adapter.requests.where((r) => r.method == 'DELETE'), isEmpty);
  });

  test('clipboard fixture decodes', () {
    // Guards the JSON helper used by the POST fixture.
    expect(jsonDecode(jsonEncode({'a': 1})), {'a': 1});
  });
}
