# Demo transcript — Om Samsat (live Sprite)

Date: Saturday, 28 November 2026 22:28 WITA — 2026-11-28 14:28 UTC
Live URL: https://om-samsat-b64ee.sprites.app
Code: https://github.com/Prawira97/om-samsat

## 1. GET /health
```
{
  "ok": true,
  "service": "om-samsat",
  "time": "2026-11-28T14:28:12.304Z",
  "antrean_berikutnya": "A-003",
  "total_pie": 2
}
```

## 2. GET /connected.json
```
{
  "service": "om-samsat",
  "sprite": "om-samsat",
  "rawApiKeysInEnv": 0,
  "gateway_list_error": null,
  "connections_discovered": 1,
  "connectors": {
    "openrouter": {
      "label": "OpenRouter",
      "role": "Otak Om — kalimat stempel (chat completions, model :free)",
      "status": "LOCAL_FALLBACK",
      "mode": "local (disk JSON, no connector attached)",
      "gateway_base_url": null,
      "display_name": null,
      "route": "POST {base}/v1/chat/completions",
      "last_attempt": "fallback: no connector discovered",
      "note": "Attach in Fly dashboard: Sprites > Connectors > Add connection, grant access to sprite om-samsat."
    },
    "box": {
      "label": "Box",
      "role": "Arsip — surat izin yang sudah distempel ke /Permits",
      "status": "LOCAL_FALLBACK",
      "mode": "local (disk JSON, no connector attached)",
      "gateway_base_url": null,
      "display_name": null,
      "route": "POST {base}/2.0/files/content",
      "last_attempt": "fallback: no connector discovered",
      "note": "Attach in Fly dashboard: Sprites > Connectors > Add connection, grant access to sprite om-samsat."
    },
    "pinecone": {
      "label": "Pinecone",
      "role": "Ingatan — pemohon yang pernah datang (vector upsert/query)",
      "status": "LOCAL_FALLBACK",
      "mode": "local (disk JSON, no connector attached)",
      "gateway_base_url": null,
      "display_name": null,
      "route": "POST {base}/indexes/<name>/vectors/upsert",
      "last_attempt": "fallback: no connector discovered",
      "note": "Attach in Fly dashboard: Sprites > Connectors > Add connection, grant access to sprite om-samsat."
    },
    "flymachines": {
      "label": "Fly.io Machines",
      "role": "Cek Mesin — Om memeriksa garasi Fly sendiri via Machines API (read-only, list apps)",
      "status": "LIVE",
      "mode": "Sprite Gateway",
      "gateway_base_url": "https://api.sprites.dev/v1/gateway/custom_api/_qu3hZW2a7u32UNeQ7ir3w",
      "display_name": "Fly.io Machines",
      "route": "GET https://api.sprites.dev/v1/gateway/custom_api/_qu3hZW2a7u32UNeQ7ir3w/v1/apps?org_slug=prawira-official",
      "last_attempt": "live: listed 0 Fly Machines app(s) via gateway",
      "note": null
    }
  }
}
```

## 3. POST /layanan — Budi, perpanjang STNK (test, bukan STNK asli Prawira)
```json
{"nama":"Budi","keperluan":"Perpanjang STNK motor tahunan","berkas":"STNK, KTP"}
```
```
{
  "nomor": "A-003",
  "nama": "Budi",
  "keperluan": "Perpanjang STNK motor tahunan",
  "berkas": "STNK, KTP",
  "stempel": "LULUS",
  "alasan": "Berkas lengkap, antrean tertib, pie dibayar. STNK boleh pulang, Nak — Om stempel dengan bangga.",
  "langkah": [
    "Simpan surat izin ini baik-baik",
    "Bayar pajak tahun depan tepat waktu",
    "Boleh ambil satu potong pie lagi, tapi jangan rakus"
  ],
  "pajak_pie": 1,
  "total_pie": 3,
  "kunjungan": 1,
  "sapaan": "Selamat datang di Loket Om Samsat, Budi. Ambil nomor antreanmu, Nak.",
  "waktu": "2026-11-28T14:28:21.604Z",
  "cek_mesin": {
    "live": true,
    "total_apps": 0,
    "app_names": [],
    "note": "Garasi Fly kosong, Nak — tidak ada Machines app di org prawira-official. Sprite Om ini satu-satunya yang jalan, dan itu sudah cukup."
  },
  "arsip_lokal": "data/permits/izin-A-003.html",
  "arsip_box": false,
  "ingatan_pinecone": false
}
```

## 4. GET / (loket HTML, first 500 bytes)
```
<!doctype html>
<html lang="id">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>Om Samsat — Loket Pajak Pie 🛵🥧</title>
<style>
  *{box-sizing:border-box} body{font-family:system-ui,-apple-system,Segoe UI,sans-serif;background:#fff8e6;color:#2b2118;margin:0;padding:0 16px 40px}
  header{max-width:720px;margin:24px auto 0;text-align:center}
  h1{font-size:34px;margin:4px 0} .sub{color:#6b4d1f}
  .card{max-width:720px;margin:16px au
```
