// Web Push service worker (TeamHub). Registered by the app with its own scope
// (./push-scope/) so it never replaces Flutter's service worker. It only shows
// the notification the server pushes and opens the app when it is clicked.
self.addEventListener('install', () => self.skipWaiting());
self.addEventListener('activate', (event) => event.waitUntil(self.clients.claim()));

self.addEventListener('push', (event) => {
  let data = {};
  try {
    data = event.data ? event.data.json() : {};
  } catch (_) {
    data = { body: event.data ? event.data.text() : '' };
  }
  const title = data.title || 'TeamHub';
  event.waitUntil(
    self.registration.showNotification(title, {
      body: data.body || '',
      // The server's text may be in either language: follow its direction.
      dir: 'auto',
      icon: '/icons/Icon-192.png',
    }),
  );
});

self.addEventListener('notificationclick', (event) => {
  event.notification.close();
  event.waitUntil(
    self.clients.matchAll({ type: 'window', includeUncontrolled: true }).then((list) => {
      for (const c of list) {
        if ('focus' in c) return c.focus();
      }
      return self.clients.openWindow('/');
    }),
  );
});
