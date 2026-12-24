// Cloudflare Worker "mercusuar": menyajikan versi web dari branch web-rilis di GitHub.
// Branch itu diisi oleh .github/terbit_web.sh, jadi pembaruan game tidak perlu mengubah Worker ini.
const SUMBER = "https://raw.githubusercontent.com/gotenbitrade-ux/Robloxgame/web-rilis";
const JENIS = { html: "text/html; charset=utf-8", js: "text/javascript; charset=utf-8", json: "application/json; charset=utf-8", bin: "application/octet-stream" };

export default {
  async fetch(req) {
    if (req.method !== "GET" && req.method !== "HEAD") return new Response("Tidak didukung", { status: 405 });
    let { pathname } = new URL(req.url);
    if (pathname === "/") pathname = "/index.html";
    const halaman = pathname === "/index.html";
    // hanya halaman utama dan berkas di folder versi
    if (!halaman && !/^\/[0-9a-f]{10}\/[a-z-]+\.(js|json|bin)$/.test(pathname)) return new Response("Tidak ditemukan", { status: 404 });
    const asal = await fetch(SUMBER + pathname, {
      cf: { cacheEverything: true, cacheTtlByStatus: { "200-299": halaman ? 60 : 31536000, "300-599": 0 } },
    });
    if (!asal.ok) return new Response("Game sedang tidak bisa dimuat. Coba lagi sebentar.", { status: asal.status === 404 ? 404 : 502, headers: { "cache-control": "no-store" } });
    return new Response(asal.body, {
      headers: {
        "content-type": JENIS[pathname.split(".").pop()],
        "cache-control": halaman ? "public, max-age=60" : "public, max-age=31536000, immutable",
        "x-content-type-options": "nosniff",
      },
    });
  },
};
