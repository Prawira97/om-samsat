# SUBMIT.md — Hacksgiving 2026 submission pack (Om Samsat)

> Post link is now live (LinkedIn, 28 Nov 2026 22:37 WITA). Ready to submit the Google Form.

## Agent name

Om Samsat

## What does it do? (1–2 sentences)

Om Samsat is a personal agent that lives on a Fly.io Sprite and treats every
request like an Indonesian vehicle-tax renewal at Samsat: it hands you a queue
number, demands your STNK, stamps your request LULUS / DITOLAK / KEMBALI
BESOK, and charges 1 slice of pie as tax — while remembering repeat visitors
and archiving the stamped permit.

## Connector used

**Fly.io Machines — LIVE**, via the Sprites gateway (read-only).
`GET /connected.json` on the live Sprite shows `connections_discovered: 1`
and `flymachines.status: LIVE`. On every `POST /layanan` Om runs a "Cek
Mesin" step: read-only `GET {gateway_base_url}/v1/apps?org_slug=prawira-official`
through the gateway. No API keys anywhere in code or env
(`rawApiKeysInEnv: 0`). OpenRouter / Box / Pinecone are wired with honest
LOCAL_FALLBACK until attached — the OpenRouter connector has no 1-click
managed option (it asks for an `sk-or-` key), which is why Fly.io Machines
(Fly-generated read-only token, no key entered) is the live connector.

## Code link

https://github.com/Prawira97/om-samsat

## Demo link

- Live demo (interactive loket): https://om-samsat-b64ee.sprites.app
- Live connector proof: https://om-samsat-b64ee.sprites.app/connected.json
- Fresh curl transcript (28 Nov 2026 22:28 WITA): `evidence/demo-transcript-2026-11-28.md`
  in the repo — `GET /health`, `GET /connected.json`, `POST /layanan`
  (Budi, test ticket A-003, LULUS, `cek_mesin.live: true`), `GET /`.
- Demo script (60 seconds): `DEMO.md`
- Note: no video file was produced — headless Chrome on this VM cannot reach
  the public internet (egress proxy: `ERR_TUNNEL_CONNECTION_FAILED` /
  `ERR_SSL_PROTOCOL_ERROR`, 2 attempts). The live Sprite URL is the demo:
  open it, click a one-click example, watch the stamp.

## Post link (X / Bluesky / LinkedIn / Reddit, tagging @flydotio)

https://www.linkedin.com/feed/update/urn:li:activity:7532452690073858049/ — LinkedIn post by Yudhi Prawira, 28 Nov 2026 22:37 WITA, text includes "@flydotio" (LinkedIn did not offer a linked Fly.io mention, so it appears as plain text) and #Hacksgiving, with live demo + code links.

## Submit form

https://docs.google.com/forms/d/e/1FAIpQLSfZ_xearoDOSRXI3VjAbM4BJlObUdxSFO0SDwyZ8G6M2lapRQ/viewform

Deadline: 11:59 PM Pacific, Sunday 29 Nov 2026 (= Mon 30 Nov 2026 15:59 WITA).
Winners announced Tue 1 Dec 2026.

## Checklist

- [x] Runs on a Sprite (https://om-samsat-b64ee.sprites.app, public)
- [x] Uses ≥1 Sprites connector (Fly.io Machines, LIVE)
- [x] Code public on GitHub
- [x] Demo: live URL + transcript
- [x] Post tagging @flydotio (LinkedIn, see above)
- [x] Google Form submitted 28 Nov 2026 22:45 WITA — confirmation "Jawaban Anda telah direkam", formResponse URL https://docs.google.com/forms/u/0/d/e/1FAIpQLSfZ_xearoDOSRXI3VjAbM4BJlObUdxSFO0SDwyZ8G6M2lapRQ/formResponse
