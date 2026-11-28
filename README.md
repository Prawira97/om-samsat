# 🛵🥧 Om Samsat

**A personal agent on a Fly.io Sprite that treats EVERY request like an Indonesian vehicle-tax renewal at Samsat.** Give it a task, get a queue number, show your STNK (documents), get stamped **LULUS / DITOLAK / KEMBALI BESOK**, pay 1 slice of pie as tax — and Om remembers you next time, Nak.

Built for **Fly.io Hacksgiving 2026** — chasing the **Weird Uncle Award ($1,000 for the strangest agent)**.

- Live demo: **https://om-samsat-b64ee.sprites.app** — LIVE on a Sprite since 28 Nov 2026 ~22:16 WITA, public URL (auth: public), `/health` returns `{"ok": true}`
- Hacksgiving: https://fly.io/hacksgiving/ — submissions close midnight PST Sun 29 Nov 2026 (= Mon 30 Nov 15:59 WITA)

## Hacksgiving checklist

| Requirement | Status |
|---|---|
| Runs on a Sprite | ✅ `sprite-env services create om-samsat --cmd node --args server.js --http-port 8080` (verified syntax, [Sprites services docs](https://docs.fly.io/sprites/concepts/services)) |
| Uses ≥1 Sprites connector | ✅ **Fly.io Machines — LIVE** via Sprite Gateway (see `/connected.json`: `connections_discovered: 1`, `flymachines.status: LIVE`). OpenRouter/Box/Pinecone are wired with honest LOCAL_FALLBACK until attached. All discovered dynamically via `GET https://api.sprites.dev/v1/gateway/list`, zero API keys in code/env (see `/connected`) |
| Built during Hacksgiving week | ✅ 28 Nov 2026 |
| Demo + code + description | ✅ This repo + `DEMO.md` + LinkedIn post 28 Nov 2026: https://www.linkedin.com/feed/update/urn:li:activity:7532452690073858049/ (text includes @flydotio; LinkedIn did not offer a linked Fly.io mention) |

## How it works

1. You submit `{nama, keperluan, berkas}` to `POST /layanan`.
2. **Cek Mesin:** before stamping, Om checks his own Fly garage via the LIVE Fly.io Machines connector — read-only `GET {gateway_base_url}/v1/apps?org_slug=prawira-official` through the Sprites gateway. The ticket carries `cek_mesin: {live, total_apps, app_names, note}`. (Verified live: `total_apps: 0` — the Sprite itself is the only thing running.)
3. Om checks the berkas like a Samsat officer: STNK + KTP = **LULUS**; one missing = **KEMBALI BESOK**; asking for free/forged stuff = **DITOLAK**.
3. You get a queue number (`A-001`, never resets — persisted in `data/queue.json`), a pie tax (1 slice, counter in `data/queue.json`), and next steps.
4. Repeat visitors are recognised (`data/memory.json` — "Wah, Prawira datang lagi! Kunjungan ke-2").
5. Every stamped permit is archived as HTML in `data/permits/` (and to Box `/Permits` when the Box connector is live).
6. When the OpenRouter connector is live, Om adds one playful sentence via the gateway (`POST {gateway_base_url}/v1/chat/completions`, model `openai/gpt-oss-20b:free`). The **verdict is always deterministic local logic** — the LLM only decorates it, so the demo never flips randomly.

## Connectors — honest status

`GET /connected` (human page) and `GET /connected.json` show each connector as **LIVE (Sprite Gateway)** or **LOCAL_FALLBACK**, plus `rawApiKeysInEnv: 0`. No connector attached? The app still works fully on local disk — it just says so. That's the SnoreCenter pattern.

| Connector | Role | Gateway route | Status on live Sprite (28 Nov 22:24 WITA) |
|---|---|---|---|
| **Fly.io Machines** | Cek Mesin — read-only list of Fly apps in the org | `GET {base}/v1/apps?org_slug=prawira-official` | 🟢 **LIVE** — `connections_discovered: 1`, `total_apps: 0`, called on every `POST /layanan` |
| OpenRouter | One playful stamp sentence | `POST {base}/v1/chat/completions` | 🟡 LOCAL_FALLBACK — not attached |
| Box | Archive permit HTML | `POST {base}/2.0/files/content` (multipart) | 🟡 LOCAL_FALLBACK — not attached |
| Pinecone | Remember applicants | `POST {base}/indexes/<name>/vectors/upsert` — needs `PINECONE_INDEX` (index **name** only, not a secret); without it, memory stays local and `/connected` says so | 🟡 LOCAL_FALLBACK — not attached |

**How the Fly.io Machines connector was found (verified, not assumed):** `GET https://api.sprites.dev/v1/gateway/list` from inside the Sprite returns `connections: [{id: "_qu3hZW2a7u32UNeQ7ir3w", provider: "custom_api", display_name: "Fly.io Machines", gateway_base_url: "https://api.sprites.dev/v1/gateway/custom_api/_qu3hZW2a7u32UNeQ7ir3w", base_api_url: "https://api.machines.dev", access_policy: {name_prefix: "om-samsat"}}]`. Note the provider is generic `custom_api`, so the code matches on `display_name` ("fly.io machines"), not on the provider. The provider path is appended to `gateway_base_url` (per the connection's own `usage_snippet`), and the read-only test endpoint is the `provider_info.test_url` (`/v1/apps?org_slug=prawira-official`). Verified from inside the Sprite before wiring: `{"total_apps":0,"apps":[]}`. No mutating Machines endpoint is ever called.

**Assumptions (honest):** gateway discovery shape follows the documented pattern (`GET /v1/gateway/list` → `connections[].gateway_base_url`, [Connectors docs](https://docs.fly.io/sprites/concepts/connectors)). OpenRouter/Box/Pinecone provider paths are best-effort attempts with local fallback — if the gateway shape differs on the live Sprite, the fallback keeps the demo working and `/connected` records the attempt.

Attach connectors in the Fly dashboard: **Sprites → your org → Connectors → Add connection**, then grant access to sprite `om-samsat` (name-prefix policy). Correction 28 Nov: the OpenRouter connector does **not** have a 1-click managed option — it asks for an `sk-or-` API key, which this repo deliberately does not ship. That is why Fly.io Machines (Fly-generated read-only token, no key entered) is the live connector.

## Run locally

```bash
node server.js          # Node stdlib only, no npm install, port 8080
curl http://localhost:8080/health
curl http://localhost:8080/connected.json
curl -X POST http://localhost:8080/layanan -H 'Content-Type: application/json' \
  -d '{"nama":"Prawira","keperluan":"Perpanjang STNK motor tahunan","berkas":"STNK, KTP"}'
curl http://localhost:8080/antrean
```

Or open http://localhost:8080 in a browser and use the loket UI (three one-click examples give the three different stamps).

## Demo script — 3 requests, 3 verdicts

```bash
# 1. LULUS — berkas lengkap
curl -X POST localhost:8080/layanan -H 'Content-Type: application/json' \
  -d '{"nama":"Prawira","keperluan":"Perpanjang STNK motor tahunan","berkas":"STNK, KTP"}'
# 2. KEMBALI BESOK — STNK ketinggalan
curl -X POST localhost:8080/layanan -H 'Content-Type: application/json' \
  -d '{"nama":"Budi","keperluan":"Perpanjang STNK tapi STNK ketinggalan","berkas":"KTP"}'
# 3. DITOLAK — minta gratis
curl -X POST localhost:8080/layanan -H 'Content-Type: application/json' \
  -d '{"nama":"Joko","keperluan":"Minta STNK gratis tanpa bayar pajak","berkas":"STNK, KTP"}'
```

Full 60-second video script: see `DEMO.md`.

## Deploy to a Sprite

```bash
bash deploy.sh
# 1. Downloads https://sprites.dev/install.sh to a FILE, you inspect it, then run it
# 2. sprite login        (browser — Fly.io account required)
# 3. sprite create om-samsat
# 4. Copies server.js + public/index.html into the Sprite
# 5. sprite-env services create om-samsat --cmd node --args server.js --http-port 8080
# 6. sprite config update --url-auth public
```

Then attach connectors in the dashboard (above) and verify at `https://om-samsat-b64ee.sprites.app/connected` — the Fly.io Machines connector is already live, no extra step needed for the ≥1-connector rule.

## Live verification (28 Nov 2026 ~22:16 WITA, after deploy)

- `GET /health` → `{"ok": true, "service": "om-samsat", "antrean_berikutnya": "A-001", "total_pie": 0}` (HTTP 200)
- `POST /layanan` `{nama: Prawira, keperluan: Perpanjang STNK motor tahunan, berkas: STNK, KTP}` → **A-001, LULUS**, pie tax 1, archived to `data/permits/izin-A-001.html` on the Sprite disk
- After that POST, `/health` shows `antrean_berikutnya: A-002, total_pie: 1` — persistence confirmed
- `GET /connected.json` → `rawApiKeysInEnv: 0`, `gateway_list_error: null`, 0 connections discovered; OpenRouter/Box/Pinecone all honestly **LOCAL_FALLBACK** (connectors not attached yet — separate dashboard step, no card/payment involved)

## Live verification — connector LIVE (28 Nov 2026 ~22:24 WITA, after redeploy)

- Gateway list from **inside** the Sprite: `connections: 1` — Fly.io Machines, `provider: custom_api`, `display_name: Fly.io Machines`, `gateway_base_url: https://api.sprites.dev/v1/gateway/custom_api/_qu3hZW2a7u32UNeQ7ir3w`, `base_api_url: https://api.machines.dev`, `access_policy.name_prefix: om-samsat`. Direct gateway test from inside the Sprite: `GET {base}/v1/apps?org_slug=prawira-official` → `{"total_apps":0,"apps":[]}` (HTTP 200).
- Redeploy: uploaded new `server.js` (21,040 B), `node --check` OK, `sprite-env services restart om-samsat` → log "Om Samsat buka loket … nomor antrean mulai A-002" (existing queue preserved, no data reset).
- `GET /health` → `{"ok": true, "antrean_berikutnya": "A-002", "total_pie": 1}` (HTTP 200)
- `GET /connected.json` → `connections_discovered: 1`, **flymachines: LIVE** (`mode: Sprite Gateway`, route `GET …/custom_api/_qu3hZW2a7u32UNeQ7ir3w/v1/apps?org_slug=prawira-official`); OpenRouter/Box/Pinecone still honestly LOCAL_FALLBACK.
- `POST /layanan` `{nama: Prawira, keperluan: Perpanjang STNK motor tahunan, berkas: STNK, KTP}` → **A-002, LULUS**, `kunjungan: 2`, `cek_mesin: {live: true, total_apps: 0, app_names: [], note: "Garasi Fly kosong, Nak — tidak ada Machines app di org prawira-official. Sprite Om ini satu-satunya yang jalan, dan itu sudah cukup."}`, `total_pie: 2`, archived to `data/permits/izin-A-002.html`.

## Endpoints

| Endpoint | What it does |
|---|---|
| `GET /` | Loket UI (queue ticket, stamp animation, queue board, pie counter) |
| `POST /layanan` | `{nama, keperluan, berkas}` → ticket with nomor, stempel, alasan, langkah, pajak pie |
| `GET /antrean` | Queue board JSON (next number, total pie, last 20 tickets) |
| `GET /connected` / `/connected.json` | Connector status (human page / JSON) |
| `GET /health` | `{ok:true, service:"om-samsat", ...}` |

## Files

```
server.js            Node stdlib only (http, fs, fetch) — verdicts, gateway discovery, persistence
public/index.html    Single-file loket UI, no CDN/fonts, stamp animation
data/                queue.json + memory.json + permits/*.html (gitignored, persists on Sprite disk)
deploy.sh            Safe Sprite CLI install (inspect-before-run) + create + service register
DEMO.md              60-second demo script + X post text
evidence/            Local test logs
```

No secrets anywhere. No API keys, no passwords, no `.env`. The Sprite never holds a provider token — the gateway does.
