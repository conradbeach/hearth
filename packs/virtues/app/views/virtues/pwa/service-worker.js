// A new version takes over at once, since an installed app rarely closes all its windows. It caches nothing.
self.addEventListener("install", () => self.skipWaiting())
self.addEventListener("activate", (event) => event.waitUntil(self.clients.claim()))

self.addEventListener("push", (event) => {
  const { title, options } = event.data.json()
  event.waitUntil(self.registration.showNotification(title, options))
})

// Loads the page even in a window that's already open, which may still show yesterday's report.
self.addEventListener("notificationclick", (event) => {
  event.notification.close()
  const path = event.notification.data.path

  event.waitUntil(
    clients.matchAll({ type: "window" }).then(([client]) =>
      client ? client.focus().then(() => client.navigate(path)) : clients.openWindow(path)
    )
  )
})
