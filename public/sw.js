const CACHE_NAME = 'importa-angola-shell-v6';
const APP_SHELL = [
  './',
  './index.html',
  './manifest.webmanifest',
  './app-config.js',
  './icons/icon-192.svg',
  './icons/icon-512.svg',
  './importa-ai.svg'
];

self.addEventListener('install', event => {
  event.waitUntil(
    caches.open(CACHE_NAME)
      .then(cache => cache.addAll(APP_SHELL))
      .catch(error => console.warn('Não foi possível guardar toda a aplicação offline:', error))
  );
  self.skipWaiting();
});

self.addEventListener('activate', event => {
  event.waitUntil(
    caches.keys().then(keys =>
      Promise.all(
        keys.filter(key => key.startsWith('importa-angola-') && key !== CACHE_NAME)
          .map(key => caches.delete(key))
      )
    )
  );
  self.clients.claim();
});

self.addEventListener('fetch', event => {
  const request = event.request;
  if (request.method !== 'GET') return;

  const url = new URL(request.url);
  if (url.origin !== self.location.origin) return;

  // Navegação: prioriza sempre a versão online; usa apenas a estrutura da aplicação como fallback.
  if (request.mode === 'navigate') {
    event.respondWith(
      fetch(request).then(response => response)
        .catch(async () => (await caches.match('./index.html')) || Response.error())
    );
    return;
  }

  // Só os recursos estáticos conhecidos são servidos da cache. Dados de conta e pedidos nunca são guardados aqui.
  if (APP_SHELL.some(path => url.pathname === new URL(path, self.registration.scope).pathname)) {
    event.respondWith(
      caches.match(request).then(cached => cached || fetch(request).then(response => {
        if (response.ok) {
          const copy = response.clone();
          caches.open(CACHE_NAME).then(cache => cache.put(request, copy));
        }
        return response;
      }))
    );
  }
});
