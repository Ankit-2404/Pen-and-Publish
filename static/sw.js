const CACHE_NAME = 'pp-pro-cache-v1';
const urlsToCache = [
    '/',
    '/static/css/style.css',
    '/static/css/bootstrap.min.css',
    '/static/images/favicon_pro.png'
];

self.addEventListener('install', event => {
    event.waitUntil(
        caches.open(CACHE_NAME)
            .then(cache => cache.addAll(urlsToCache))
    );
});

self.addEventListener('fetch', event => {
    event.respondWith(
        caches.match(event.request)
            .then(response => response || fetch(event.request))
    );
});
