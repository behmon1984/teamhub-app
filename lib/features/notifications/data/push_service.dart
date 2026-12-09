import 'notifications_models.dart';
import 'push_service_stub.dart'
    if (dart.library.js_interop) 'push_service_web.dart'
    as impl;

/// Browser Web Push registration (web build only; Android push is out of
/// scope because the backend has no FCM).
abstract class WebPushService {
  /// True in a browser that supports service workers, push and notifications.
  bool get isSupported;

  /// Asks for notification permission, registers `push_sw.js` and subscribes
  /// with [vapidPublicKey] (base64url). Returns null when the user denied the
  /// permission; throws on any other failure.
  Future<PushSubscriptionIn?> subscribe(String vapidPublicKey);
}

/// The platform implementation (a no-op stub outside the browser).
WebPushService createWebPushService() => impl.createWebPushService();
