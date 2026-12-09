import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:teamhub_app/api/api_client.dart';
import 'package:teamhub_app/api/realtime/realtime_client.dart';
import 'package:teamhub_app/features/notifications/data/notifications_models.dart';
import 'package:teamhub_app/features/notifications/data/notifications_repository.dart';
import 'package:teamhub_app/features/notifications/ui/notifications_action.dart';
import 'package:teamhub_app/features/notifications/ui/notifications_screen.dart';
import 'package:teamhub_app/features/notifications/ui/preferences_screen.dart';
import 'package:teamhub_app/ui/theme.dart';

import '../../support/fakes.dart';
import '../../support/spaces_fakes.dart';

Map<String, dynamic> notifJson(
  String id,
  String title, {
  bool read = false,
  Map<String, dynamic>? target,
}) => {
  'id': id,
  'type': 'assigned',
  'title': title,
  'read': read,
  'target': ?target,
  'created_at': '2030-01-01T00:00:00Z',
};

void main() {
  test('NotificationPrefs round trip and defaults', () {
    final p = NotificationPrefs.fromJson({});
    expect(p.inApp, isTrue);
    expect(p.events, notificationEventTypes);
    expect(
      const NotificationPrefs(webPush: true, events: ['mention']).toJson(),
      {
        'in_app': true,
        'email': false,
        'web_push': true,
        'events': ['mention'],
      },
    );
  });

  test('unknown type / target kind do not break parsing', () {
    final n = AppNotification.fromJson(
      notifJson('1', 'x', target: {'kind': 'galaxy', 'id': 'i'})
        ..['type'] = 'brand_new',
    );
    expect(n.type, NotificationType.unknown);
    expect(n.target!.kind, NotificationTargetKind.unknown);
    expect(notificationRoute(n), isNull);
  });

  test('routes', () {
    AppNotification n(Map<String, dynamic> t) =>
        AppNotification.fromJson(notifJson('1', 'x', target: t));
    expect(
      notificationRoute(n({'kind': 'work_item', 'id': 'w1'})),
      '/work-items/w1',
    );
    expect(notificationRoute(n({'kind': 'message', 'id': 'm'})), '/messages');
    expect(notificationRoute(n({'kind': 'space', 'id': 's'})), isNull);
    expect(
      notificationRoute(AppNotification.fromJson(notifJson('1', 'x'))),
      isNull,
    );
  });

  test('repository calls', () async {
    final a = FakeAdapter((o) {
      if (o.path == '/v1/notifications/unread-count') {
        return jsonBody({'count': 4});
      }
      if (o.path == '/v1/notifications/preferences') {
        return jsonBody({'in_app': false});
      }
      if (o.path == '/v1/push/vapid-key') return jsonBody({'public_key': 'K'});
      if (o.path == '/v1/notifications') return jsonBody(pageJson([]));
      return ResponseBody.fromString('', 204);
    });
    final api = ApiClient(baseUrl: 'https://api.test')
      ..dio.httpClientAdapter = a;
    final r = NotificationsRepository(api);
    expect(await r.unreadCount(), 4);
    await r.markRead('n1');
    expect(a.requests.last.path, '/v1/notifications/n1/read');
    await r.markAllRead();
    expect(a.requests.last.path, '/v1/notifications/read-all');
    expect((await r.getPrefs()).inApp, isFalse);
    await r.setPrefs(const NotificationPrefs());
    expect(a.requests.last.method, 'PUT');
    expect(await r.vapidKey(), 'K');
    await r.listPage(unreadOnly: true);
    expect(a.requests.last.queryParameters['unread_only'], true);
  });

  group('screens', () {
    late FakeRealtime rt;

    Future<FakeAdapter> pump(
      WidgetTester tester,
      Widget home, {
      List<Map<String, dynamic>> items = const [],
      int unread = 0,
      bool fail = false,
    }) async {
      rt = FakeRealtime();
      final adapter = FakeAdapter((o) {
        if (fail && o.path != '/v1/spaces') {
          return jsonBody(problem(500, 'internal'), 500);
        }
        switch (o.path) {
          case '/v1/notifications':
            return jsonBody(pageJson(items));
          case '/v1/notifications/unread-count':
            return jsonBody({'count': unread});
          case '/v1/notifications/preferences':
            return o.method == 'PUT'
                ? jsonBody(o.data as Map<String, dynamic>)
                : jsonBody({
                    'in_app': true,
                    'email': false,
                    'web_push': false,
                    'events': ['mention', 'comment'],
                  });
        }
        if (o.path.endsWith('/read') || o.path.endsWith('read-all')) {
          return ResponseBody.fromString('', 204);
        }
        return jsonBody(pageJson([]));
      });
      final router = GoRouter(
        routes: [
          GoRoute(path: '/', builder: (_, _) => home),
          GoRoute(
            path: '/notifications',
            builder: (_, _) => const NotificationsScreen(),
          ),
          GoRoute(
            path: '/work-items/:id',
            builder: (_, s) => Text('wi ${s.pathParameters['id']}'),
          ),
        ],
      );
      await tester.pumpWidget(
        ProviderScope(
          overrides: shellOverrides(adapter: adapter, realtime: rt),
          child: MaterialApp.router(theme: AppTheme.dark, routerConfig: router),
        ),
      );
      await tester.pumpAndSettle();
      return adapter;
    }

    void emit(Map<String, dynamic> data) => rt.eventsCtl.add(
      RealtimeEvent(
        type: 'notification.created',
        id: null,
        ts: DateTime.now(),
        data: data,
      ),
    );

    testWidgets('list renders', (t) async {
      await pump(
        t,
        const NotificationsScreen(),
        items: [notifJson('1', 'اولی')],
      );
      expect(find.text('اولی'), findsOneWidget);
    });

    testWidgets('empty state', (t) async {
      await pump(t, const NotificationsScreen());
      expect(find.text('اعلانی ندارید'), findsOneWidget);
    });

    testWidgets('error state', (t) async {
      await pump(t, const NotificationsScreen(), fail: true);
      expect(find.text('تلاش دوباره'), findsOneWidget);
    });

    testWidgets('tap marks read and navigates to the work item', (t) async {
      final a = await pump(
        t,
        const NotificationsScreen(),
        unread: 1,
        items: [
          notifJson('1', 'ارجاع', target: {'kind': 'work_item', 'id': 'w7'}),
        ],
      );
      await t.tap(find.text('ارجاع'));
      await t.pumpAndSettle();
      expect(
        a.requests.any((r) => r.path == '/v1/notifications/1/read'),
        isTrue,
      );
      expect(find.text('wi w7'), findsOneWidget);
    });

    testWidgets('unknown target only marks read', (t) async {
      final a = await pump(
        t,
        const NotificationsScreen(),
        items: [notifJson('1', 'بی‌مقصد')],
      );
      await t.tap(find.text('بی‌مقصد'));
      await t.pumpAndSettle();
      expect(
        a.requests.any((r) => r.path == '/v1/notifications/1/read'),
        isTrue,
      );
      expect(find.byType(NotificationsScreen), findsOneWidget);
      expect(find.byKey(const Key('notification-unread-dot')), findsNothing);
    });

    testWidgets('mark all read', (t) async {
      final a = await pump(
        t,
        const NotificationsScreen(),
        unread: 2,
        items: [notifJson('1', 'a'), notifJson('2', 'b')],
      );
      await t.tap(find.byKey(const Key('notifications-mark-all')));
      await t.pumpAndSettle();
      expect(a.count('/v1/notifications/read-all'), 1);
      expect(find.byKey(const Key('notification-unread-dot')), findsNothing);
    });

    testWidgets('realtime notification.created prepends and bumps badge', (
      t,
    ) async {
      await pump(
        t,
        const Scaffold(body: Center(child: NotificationsAction())),
        unread: 2,
      );
      Badge badge() =>
          t.widget<Badge>(find.byKey(const Key('notifications-badge')));
      expect((badge().label! as Text).data, '۲');
      emit(notifJson('9', 'تازه'));
      await t.pumpAndSettle();
      expect((badge().label! as Text).data, '۳');
    });

    testWidgets('list prepends a realtime notification', (t) async {
      await pump(
        t,
        const NotificationsScreen(),
        items: [notifJson('1', 'قدیمی')],
      );
      emit(notifJson('9', 'تازه'));
      await t.pumpAndSettle();
      expect(find.text('تازه'), findsOneWidget);
      expect(
        t.getTopLeft(find.text('تازه')).dy <
            t.getTopLeft(find.text('قدیمی')).dy,
        isTrue,
      );
    });

    testWidgets('preferences render, toggle and save with PUT', (t) async {
      t.view.physicalSize = const Size(800, 3200);
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.reset);
      final a = await pump(t, const PreferencesScreen());
      expect(find.byKey(const Key('pref-in-app')), findsOneWidget);
      for (final e in notificationEventTypes) {
        expect(find.byKey(Key('pref-event-$e')), findsOneWidget);
      }
      await t.tap(find.byKey(const Key('pref-email')));
      await t.ensureVisible(find.byKey(const Key('pref-event-digest')));
      await t.tap(find.byKey(const Key('pref-event-digest')));
      await t.ensureVisible(find.byKey(const Key('pref-save')));
      await t.tap(find.byKey(const Key('pref-save')));
      await t.pumpAndSettle();
      final put = a.requests.firstWhere((r) => r.method == 'PUT');
      expect(put.data['email'], true);
      expect(put.data['events'], ['mention', 'comment', 'digest']);
    });

    testWidgets('preferences error state', (t) async {
      await pump(t, const PreferencesScreen(), fail: true);
      expect(find.text('تلاش دوباره'), findsOneWidget);
    });
  });
}
