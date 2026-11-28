# Om Samsat — local verification, 28 Nov 2026 ~21:56 WITA (13:56 UTC)
# Clean run AFTER the gateway-cache fix (errors cached 60s; first POST 3.17s,
# subsequent POSTs ~0.05s). Earlier run1 had the same verdicts but POST 2-4
# curl output was lost when the test shell was killed by its own pkill
# self-match; server-side state from that run (A-001 LULUS, A-002 KEMBALI BESOK)
# was confirmed from data/queue.json before the clean re-run.

## Commands
```
node --check server.js            # OK
PORT=8080 node server.js          # "Om Samsat buka loket di http://0.0.0.0:8080"
```

## GET /health
```json
{"ok": true, "service": "om-samsat", "time": "2026-11-28T13:56:49.372Z",
 "antrean_berikutnya": "A-001", "total_pie": 0}
```

## GET /connected.json
```json
{"service": "om-samsat", "sprite": "om-samsat", "rawApiKeysInEnv": 0,
 "gateway_list_error": "The operation was aborted due to timeout",
 "connections_discovered": 0,
 "connectors": {
   "openrouter": {"status": "LOCAL_FALLBACK"},
   "box":        {"status": "LOCAL_FALLBACK"},
   "pinecone":   {"status": "LOCAL_FALLBACK"}}}
```
Expected locally: gateway api.sprites.dev is unreachable from this VM, so all
three honestly report LOCAL_FALLBACK. On the Sprite with connectors attached
they must flip to LIVE — verify at https://<sprite>.sprites.app/connected
after deploy. `rawApiKeysInEnv: 0` in both runs.

## POST /layanan — 4 requests (exact summary; full JSON in server log run)
| # | Nama / keperluan / berkas | Nomor | Stempel | Pie total | Catatan |
|---|---|---|---|---|---|
| 1 | Prawira / Perpanjang STNK motor tahunan / STNK, KTP | A-001 | LULUS | 1 | kunjungan 1 |
| 2 | Budi / Perpanjang STNK tapi STNK ketinggalan / KTP | A-002 | KEMBALI BESOK | 2 | kurang STNK |
| 3 | Joko / Minta STNK gratis tanpa bayar pajak / STNK, KTP | A-003 | DITOLAK | 3 | kata "gratis" |
| 4 | Prawira / Perpanjang STNK mobil / STNK, KTP, BPKB | A-004 | LULUS | 4 | kunjungan 2 — "Wah, Prawira datang lagi! Kunjungan ke-2, Nak. Om hafal mukamu." |

## GET /antrean (after 4 posts)
```
berikutnya A-005, total_pie 4, tiket: A-004 LULUS, A-003 DITOLAK, A-002 KEMBALI BESOK, A-001 LULUS
```

## GET / — 200, 7041 bytes (loket UI)

## Persistence across restart
Stop server, restart, GET /health:
```json
{"ok": true, "service": "om-samsat", "time": "2026-11-28T13:57:06.657Z",
 "antrean_berikutnya": "A-005", "total_pie": 4}
```
GET /antrean after restart: berikutnya A-005, total_pie 4, 4 tiket. ✅ Queue
numbers never reset; repeat-visitor counter survived.

## Permits archived locally
data/permits/izin-A-001.html … izin-A-004.html (one HTML permit per ticket).

## Secrets audit
grep for `api_key=...`, `sk-...`, `password=` across server.js, index.html,
README.md, DEMO.md, deploy.sh → NO SECRETS FOUND.

## Note
Test data (data/queue.json, data/memory.json, data/permits/*) was reset to a
clean state after verification, so a fresh deploy starts at A-001.
