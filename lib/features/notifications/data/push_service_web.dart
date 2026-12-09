// Browser implementation of Web Push registration. The only JS interop file
// of the feature; the service worker is `web/push_sw.js`.
import 'dart:async';
import 'dart:convert';
import 'dart:js_interop';
import 'dart:js_interop_unsafe';
import 'dart:typed_data';

import 'package:web/web.dart' as web;

import 'notifications_models.dart';
import 'push_service.dart';

WebPushService createWebPushService() => _BrowserWebPush();

/// Own scope so the worker never replaces Flutter's (root-scoped) one.
const _workerScript = 'push_sw.js';
const _workerScope = './push-scope/';

class _BrowserWebPush implements WebPushService {
  @override
  bool get isSupported =>
      globalContext.has('PushManager') &&
      globalContext.has('Notification') &&
      web.window.navigator.has('serviceWorker');

  @override
  Future<PushSubscriptionIn?> subscribe(String vapidPublicKey) async {
    final permission =
        (await web.Notification.requestPermission().toDart).toDart;
    if (permission != 'granted') return null;

    final reg = await web.window.navigator.serviceWorker
        .register(
          _workerScript.toJS,
          web.RegistrationOptions(scope: _workerScope),
        )
        .toDart;
    await _waitActive(reg);

    final sub = await reg.pushManager
        .subscribe(
          web.PushSubscriptionOptionsInit(
            userVisibleOnly: true,
            applicationServerKey: _decode(vapidPublicKey).toJS,
          ),
        )
        .toDart;
    final p256dh = sub.getKey('p256dh');
    final auth = sub.getKey('auth');
    if (p256dh == null || auth == null) {
      throw StateError('push subscription has no keys');
    }
    return PushSubscriptionIn(
      endpoint: sub.endpoint,
      keys: PushKeys(
        p256dh: _encode(p256dh.toDart.asUint8List()),
        auth: _encode(auth.toDart.asUint8List()),
      ),
      userAgent: web.window.navigator.userAgent,
    );
  }

  Future<void> _waitActive(web.ServiceWorkerRegistration reg) async {
    final worker = reg.installing ?? reg.waiting ?? reg.active;
    if (worker == null || worker.state == 'activated') return;
    final done = Completer<void>();
    worker.addEventListener(
      'statechange',
      ((web.Event _) {
        if (worker.state == 'activated' && !done.isCompleted) done.complete();
      }).toJS,
    );
    await done.future.timeout(const Duration(seconds: 15));
  }

  Uint8List _decode(String key) => base64.decode(
    base64.normalize(key.replaceAll('-', '+').replaceAll('_', '/')),
  );

  String _encode(Uint8List bytes) =>
      base64Url.encode(bytes).replaceAll('=', '');
}
