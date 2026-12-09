import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:teamhub_app/api/realtime/realtime_client.dart';
import 'package:teamhub_app/app.dart';
import 'package:teamhub_app/features/messages/data/mentions.dart';
import 'package:teamhub_app/features/messages/data/messages_providers.dart';
import 'package:teamhub_app/features/messages/data/models.dart';
import 'package:teamhub_app/features/messages/ui/channel_page.dart';
import 'package:teamhub_app/features/messages/ui/channels_page.dart';
import 'package:teamhub_app/features/messages/ui/messages_strings.dart';
import 'package:teamhub_app/router.dart';

import '../../support/fakes.dart';
import '../../support/spaces_fakes.dart';

const _ch = 'c0000000-0000-0000-0000-000000000001';
const _me = '11111111-1111-1111-1111-111111111111';

class Rt extends FakeRealtime {
  final subscribed = <String>[];
  @override
  void subscribe(Iterable<String> channelIds) => subscribed.addAll(channelIds);
  final unsubscribed = <String>[];
  @override
  void unsubscribe(Iterable<String> channelIds) =>
      unsubscribed.addAll(channelIds);

  void send(String type, Map<String, dynamic> data) => eventsCtl.add(
    RealtimeEvent(
      type: type,
      id: 'e-$type-${data['id']}',
      ts: DateTime.utc(2030, 1, 1, 12),
      data: data,
    ),
  );
}

Map<String, dynamic> msg(
  String id,
  String body, {
  String at = '2030-01-01T10:00:00Z',
  String author = 'u2',
  bool deleted = false,
}) => {
  'id': id,
  'channel_id': _ch,
  'author': {'id': author, 'name': 'علی'},
  'kind': 'chat',
  'body': body,
  'created_at': at,
  'deleted': deleted,
};

Map<String, dynamic> chan(
  String id,
  String name,
  int unread, [
  String kind = 'project',
]) => {
  'id': id,
  'space_id': 's1',
  'kind': kind,
  'name': name,
  'unread_count': unread,
};

class Env {
  Env({this.channels = const []});
  final List<Map<String, dynamic>> channels;
  final posts = <Map<String, dynamic>>[];
  final reads = <Map<String, dynamic>>[];

  /// Overrides one request kind: return null to fall through.
  ResponseBody? Function(RequestOptions o)? override;

  late final adapter = FakeAdapter((o) {
    final x = override?.call(o);
    if (x != null) return x;
    final p = o.path;
    if (p == '/v1/spaces') return jsonBody(pageJson([spaceJson('s1', 'ف')]));
    if (p == '/v1/unread') return jsonBody({'total': 0, 'channels': []});
    if (p == '/v1/spaces/s1/members') return jsonBody(pageJson([]));
    if (p == '/v1/spaces/s1/channels') return jsonBody(pageJson(channels));
    if (p == '/v1/channels/$_ch/read') {
      reads.add(o.data as Map<String, dynamic>);
      return jsonBody({'channel_id': _ch, 'unread_count': 0});
    }
    if (p == '/v1/channels/$_ch/messages') {
      if (o.method == 'POST') {
        final data = o.data as Map<String, dynamic>;
        posts.add(data);
        return jsonBody(
          msg(
            'new',
            data['body'] as String,
            at: '2030-01-01T11:00:00Z',
            author: _me,
          ),
          201,
        );
      }
      if (o.queryParameters['cursor'] == 'c2') {
        return jsonBody(
          pageJson([msg('m1', 'قدیمی', at: '2029-12-30T10:00:00Z')]),
        );
      }
      return jsonBody(
        pageJson([
          msg('m3', 'سوم', at: '2030-01-01T10:02:00Z'),
          msg('m2', 'دوم', at: '2030-01-01T10:01:00Z'),
        ], 'c2'),
      );
    }
    return jsonBody({}, 404);
  });
}

ResponseBody notFound() => jsonBody({'status': 404, 'code': 'not_found'}, 404);

List<Override> _overrides(Env e, Rt rt) => [
  ...shellOverrides(adapter: e.adapter, realtime: rt),
  readMarkerDebounceProvider.overrideWithValue(
    const Duration(milliseconds: 10),
  ),
];

ProviderContainer container(Env e, Rt rt) {
  final c = ProviderContainer(overrides: _overrides(e, rt));
  addTearDown(c.dispose);
  return c;
}

Widget app(Env e, Rt rt, String location) => ProviderScope(
  overrides: _overrides(e, rt),
  child: TeamHubApp(router: buildRouter(initialLocation: location)),
);

void main() {
  const key = (channelId: _ch, parentId: null);

  test('closing the last screen of a channel unsubscribes', () async {
    final e = Env();
    final rt = Rt();
    final c = container(e, rt);
    const thread = (channelId: _ch, parentId: 'p1');
    final s1 = c.listen(messageListProvider(key), (_, _) {});
    final s2 = c.listen(messageListProvider(thread), (_, _) {});
    await c.read(messageListProvider(key).future);
    await c.read(messageListProvider(thread).future);
    s2.close();
    await Future<void>.delayed(Duration.zero);
    expect(rt.unsubscribed, isEmpty, reason: 'channel screen still open');
    s1.close();
    await Future<void>.delayed(Duration.zero);
    expect(rt.unsubscribed, [_ch]);
  });

  test('POST response and message.created event are deduplicated', () async {
    final e = Env();
    final rt = Rt();
    final c = container(e, rt);
    final sub = c.listen(messageListProvider(key), (_, _) {});
    addTearDown(sub.close);
    await c.read(messageListProvider(key).future);
    expect(rt.subscribed, contains(_ch));

    await c
        .read(messageListProvider(key).notifier)
        .send(const MessageCreate(body: 'سلام'));
    rt.send(
      'message.created',
      msg('new', 'سلام', at: '2030-01-01T11:00:00Z', author: _me),
    );
    await Future<void>.delayed(Duration.zero);
    expect(
      c
          .read(messageListProvider(key))
          .value!
          .messages
          .where((m) => m.id == 'new'),
      hasLength(1),
    );
    expect(e.posts.single['client_id'], isNotEmpty);

    // Event arriving before / without a POST adds the message once.
    rt.send('message.created', msg('ev', 'x', at: '2030-01-01T12:00:00Z'));
    await Future<void>.delayed(Duration.zero);
    final ids = c
        .read(messageListProvider(key))
        .value!
        .messages
        .map((m) => m.id)
        .toList();
    expect(ids.where((i) => i == 'ev'), hasLength(1));
    expect(ids.first, 'ev'); // newest first
  });

  test('realtime update / delete apply without refetch', () async {
    final e = Env();
    final rt = Rt();
    final c = container(e, rt);
    final sub = c.listen(messageListProvider(key), (_, _) {});
    addTearDown(sub.close);
    await c.read(messageListProvider(key).future);
    final before = e.adapter.requests.length;
    rt.send('message.updated', {
      ...msg('m3', 'ویرایش'),
      'edited_at': '2030-01-01T10:05:00Z',
    });
    rt.send('message.deleted', {'id': 'm2', 'channel_id': _ch});
    await Future<void>.delayed(Duration.zero);
    final l = c.read(messageListProvider(key)).value!.messages;
    expect(l.firstWhere((m) => m.id == 'm3').body, 'ویرایش');
    expect(l.firstWhere((m) => m.id == 'm3').isEdited, isTrue);
    expect(l.firstWhere((m) => m.id == 'm2').deleted, isTrue);
    expect(e.adapter.requests.length, before);
  });

  test('older page is loaded with the cursor', () async {
    final e = Env();
    final c = container(e, Rt());
    final sub = c.listen(messageListProvider(key), (_, _) {});
    addTearDown(sub.close);
    final s0 = await c.read(messageListProvider(key).future);
    expect(s0.nextCursor, 'c2');
    await c.read(messageListProvider(key).notifier).loadOlder();
    final s1 = c.read(messageListProvider(key)).value!;
    expect(s1.messages.map((m) => m.id), ['m3', 'm2', 'm1']);
    expect(s1.hasOlder, isFalse);
    expect(
      e.adapter.requests.any((r) => r.queryParameters['cursor'] == 'c2'),
      isTrue,
    );
  });

  test('read marker is sent for the newest message, debounced', () async {
    final e = Env();
    final c = container(e, Rt());
    final sub = c.listen(messageListProvider(key), (_, _) {});
    addTearDown(sub.close);
    await c.read(messageListProvider(key).future);
    final n = c.read(messageListProvider(key).notifier);
    n.newestVisible();
    n.newestVisible();
    await Future<void>.delayed(const Duration(milliseconds: 60));
    expect(e.reads, [
      {'last_read_message_id': 'm3'},
    ]);
  });

  test('mention helpers', () {
    final m = resolveMentions('سلام @علی خوبی', [
      const PickedMention(userId: 'u2', token: '@علی'),
    ]);
    expect(m.single.offset, 5);
    expect(m.single.length, 4);
    expect(activeMentionQuery('hi @al', 6)?.query, 'al');
    expect(activeMentionQuery('a@b', 3), isNull);
  });

  testWidgets('channel list renders unread badge', (tester) async {
    final e = Env(
      channels: [chan('c1', 'عمومی', 3, 'general'), chan('c2', 'پروژه', 0)],
    );
    await tester.pumpWidget(app(e, Rt(), AppRoutes.messages));
    await tester.pumpAndSettle();
    expect(find.byType(ChannelTile), findsNWidgets(2));
    expect(find.text('۳'), findsWidgets);
  });

  testWidgets('channel list empty state', (tester) async {
    await tester.pumpWidget(app(Env(), Rt(), AppRoutes.messages));
    await tester.pumpAndSettle();
    expect(find.text(MessagesStrings.noChannels), findsOneWidget);
  });

  testWidgets('channel list error state', (tester) async {
    final e = Env()
      ..override = (o) =>
          o.path == '/v1/spaces/s1/channels' ? notFound() : null;
    await tester.pumpWidget(app(e, Rt(), AppRoutes.messages));
    await tester.pumpAndSettle();
    expect(find.text('پیدا نشد یا دسترسی ندارید'), findsOneWidget);
  });

  testWidgets('channel screen shows messages, day separator, sends', (
    tester,
  ) async {
    final e = Env(channels: [chan(_ch, 'عمومی', 0, 'general')]);
    await tester.pumpWidget(app(e, Rt(), '/channels/$_ch'));
    Future<void> settle() async {
      // Dio needs real async time; pumps run the frame callbacks.
      for (var i = 0; i < 3; i++) {
        await tester.pump(const Duration(milliseconds: 100));
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 100)),
        );
      }
      await tester.pump(const Duration(milliseconds: 100));
    }

    await settle();
    expect(find.text('سوم'), findsOneWidget);
    expect(find.text('دوم'), findsOneWidget);
    // The older page loads on its own (short list = top is visible).
    expect(find.text('قدیمی'), findsOneWidget);
    expect(find.byType(DaySeparator), findsWidgets);
    expect(find.byKey(const Key('composer-field')), findsOneWidget);
    await tester.enterText(
      find.byKey(const Key('composer-field')),
      'پیام تازه',
    );
    await tester.tap(find.byKey(const Key('composer-send')));
    await settle();
    expect(e.posts.single['body'], 'پیام تازه');
    expect(find.text('پیام تازه'), findsOneWidget);
  });

  testWidgets('channel screen empty state', (tester) async {
    final e = Env()
      ..override = (o) => o.path.endsWith('/messages') && o.method == 'GET'
          ? jsonBody(pageJson([]))
          : null;
    await tester.pumpWidget(app(e, Rt(), '/channels/$_ch'));
    await tester.pumpAndSettle();
    expect(find.text(MessagesStrings.noMessagesYet), findsOneWidget);
  });

  testWidgets('channel screen error state', (tester) async {
    final e = Env()
      ..override = (o) => o.path.endsWith('/messages') ? notFound() : null;
    await tester.pumpWidget(app(e, Rt(), '/channels/$_ch'));
    await tester.pumpAndSettle();
    expect(find.text('پیدا نشد یا دسترسی ندارید'), findsOneWidget);
    expect(find.byType(ChannelPage), findsOneWidget);
  });
}
