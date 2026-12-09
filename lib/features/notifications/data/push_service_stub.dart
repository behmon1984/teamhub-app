import 'notifications_models.dart';
import 'push_service.dart';

WebPushService createWebPushService() => const _UnsupportedWebPush();

class _UnsupportedWebPush implements WebPushService {
  const _UnsupportedWebPush();

  @override
  bool get isSupported => false;

  @override
  Future<PushSubscriptionIn?> subscribe(String vapidPublicKey) async =>
      throw UnsupportedError('Web Push is only available in the browser');
}
