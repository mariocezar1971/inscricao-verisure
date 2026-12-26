/* Service Worker do Workshop Verisure — funcionamento offline (PWA).
   Faz cache das páginas e abre tudo sem internet. Só o "salvar na nuvem"
   (POST para o Supabase) continua precisando de rede. */
var CACHE = "verisure-v27";

/* Páginas públicas do app (as locais — central/admin/painel — ficam de fora de propósito).
   O cache é resiliente: se algum arquivo faltar, o resto é guardado mesmo assim. */
var CORE = [
  "./", "index.html", "ferramentas.html", "roteiro.html", "fundamentacao.html", "recepcao.html", "conducao.html", "conduzir.html", "inscricao.html",
  "ferramenta-pareto.html", "ferramenta-ishikawa.html", "ferramenta-5w1h.html", "ferramenta-folha.html",
  "ferramenta-controle.html", "ferramenta-brainstorming.html", "ferramenta-5s.html", "ferramenta-pmcanvas.html",
  "ferramenta-persona.html", "ferramenta-spin.html", "ferramenta-persuasao.html", "ferramenta-storytelling.html",
  "ferramenta-storytelling-video.html", "ferramenta-lua.html", "ferramenta-rota.html", "ferramenta-linha.html",
  "ferramenta-defeito.html", "ferramenta-alvo.html", "ferramenta-contrato.html", "ferramenta-expectativas.html",
  "ferramenta-plano.html", "ferramenta-avaliacao.html", "questionario-satisfacao.html", "ferramenta-pitch.html",
  "manifest.webmanifest", "icon.svg", "grupos.js", "cadastro-grupos.html",
  "quiz-persuasao.html", "quiz-90-segundos.html", "quiz-arte-guerra.html",
  "quiz-estudo.html", "quizzes-estudo.js", "grupos-apresentacao.html",
  "https://cdnjs.cloudflare.com/ajax/libs/qrcodejs/1.0.0/qrcode.min.js"
];

self.addEventListener("install", function (e) {
  e.waitUntil((async function () {
    var c = await caches.open(CACHE);
    await Promise.allSettled(CORE.map(function (u) { return c.add(new Request(u, { cache: "reload" })); }));
    await self.skipWaiting();
  })());
});

self.addEventListener("activate", function (e) {
  e.waitUntil((async function () {
    var keys = await caches.keys();
    await Promise.all(keys.map(function (k) { return k === CACHE ? null : caches.delete(k); }));
    await self.clients.claim();
  })());
});

/* permite forçar atualização a partir da página: postMessage({type:"skip-waiting"}) */
self.addEventListener("message", function (e) {
  if (e.data && e.data.type === "skip-waiting") self.skipWaiting();
});

self.addEventListener("fetch", function (e) {
  var req = e.request;
  if (req.method !== "GET") return;              // POST (salvar na nuvem) vai direto para a rede
  if (req.headers.has("range")) return;          // áudio/vídeo por partes vai direto para a rede
  var url;
  try { url = new URL(req.url); } catch (_) { return; }
  if (url.hostname.indexOf("supabase.co") >= 0) return;   // API: sempre rede
  if (url.protocol !== "http:" && url.protocol !== "https:") return;

  e.respondWith((async function () {
    var cached = await caches.match(req, { ignoreSearch: true });
    var net = fetch(req).then(function (res) {
      try {
        var sameOrigin = url.origin === self.location.origin;
        var allowCDN = /cdnjs\.cloudflare\.com|fonts\.(googleapis|gstatic)\.com/.test(url.hostname);
        if (res && (res.ok || res.type === "opaque") && (sameOrigin || allowCDN)) {
          var copy = res.clone();
          caches.open(CACHE).then(function (c) { c.put(req, copy); });
        }
      } catch (_) {}
      return res;
    }).catch(async function () {
      if (cached) return cached;
      if (req.mode === "navigate") {
        return (await caches.match("ferramentas.html", { ignoreSearch: true })) ||
               (await caches.match("./", { ignoreSearch: true })) ||
               new Response("Offline — reconecte para carregar esta página.", { status: 503, headers: { "content-type": "text/plain; charset=utf-8" } });
      }
      return new Response("", { status: 504 });
    });
    return cached || net;
  })());
});
