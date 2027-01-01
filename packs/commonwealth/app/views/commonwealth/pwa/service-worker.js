// Commonwealth sends no notifications and needs the server to play. A new version takes over at once.
self.addEventListener("install", () => self.skipWaiting())
self.addEventListener("activate", (event) => event.waitUntil(self.clients.claim()))
