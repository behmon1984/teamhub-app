// Web Locks API implementation. The only JS interop file of the refresh lock.
import 'dart:async';
import 'dart:js_interop';
import 'dart:js_interop_unsafe';

import 'package:web/web.dart' as web;

import 'refresh_lock.dart';

RefreshLock? createWebRefreshLock() =>
    web.window.navigator.has('locks') ? _WebLocksRefreshLock() : null;

class _WebLocksRefreshLock implements RefreshLock {
  static const _name = 'teamhub-token-refresh';

  @override
  Future<T> run<T>(Future<T> Function() body) {
    final result = Completer<T>();
    final granted = ((JSAny? _) {
      // The lock is held until the promise returned here settles.
      return (() async {
        try {
          result.complete(await body());
        } on Object catch (e, st) {
          result.completeError(e, st);
        }
        return null;
      }()).toJS;
    }).toJS;
    unawaited(
      web.window.navigator.locks
          .request(_name, granted)
          .toDart
          .then<void>(
            (_) {},
            onError: (Object e, StackTrace st) {
              if (!result.isCompleted) result.completeError(e, st);
            },
          ),
    );
    return result.future;
  }
}
