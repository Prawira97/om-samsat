#!/usr/bin/env bash
# Om Samsat — deploy to a Fly.io Sprite.
# SAFETY: the Sprite CLI install script is downloaded to a FILE and inspected
# first. NEVER curl|bash blind. Read install-sprite-cli.sh before running it.
# Requires: a Fly.io account + `sprite login` (interactive, in your browser).
set -euo pipefail
cd "$(dirname "$0")"

if ! command -v sprite >/dev/null 2>&1; then
  echo "== 1. Downloading Sprite CLI installer to a file (not piping to bash) =="
  curl -fsSL https://sprites.dev/install.sh -o install-sprite-cli.sh
  echo "== Inspect it now (less install-sprite-cli.sh), then press Enter to run, or Ctrl-C to abort =="
  wc -l install-sprite-cli.sh; head -20 install-sprite-cli.sh
  read -r -p "Run install-sprite-cli.sh? [y/N] " ans
  [ "$ans" = "y" ] || { echo "Aborted. Installer left at install-sprite-cli.sh for review."; exit 1; }
  bash install-sprite-cli.sh
  export PATH="$HOME/.local/bin:$PATH"
fi

echo "== 2. Login (browser) =="
sprite login

echo "== 3. Create Sprite =="
sprite create om-samsat || echo "(sprite om-samsat may already exist — continuing)"

echo "== 4. Copy files into the Sprite =="
# sprite exec --file uploads a local file into the Sprite (verified pattern in
# Fly docs/skills). Adjust paths if your sprite CLI version differs.
sprite exec -s om-samsat -- mkdir -p /home/sprite/om-samsat/public /home/sprite/om-samsat/data
for f in server.js; do
  sprite exec -s om-samsat --file "./$f:/home/sprite/om-samsat/$f" -- true
done
sprite exec -s om-samsat --file "./public/index.html:/home/sprite/om-samsat/public/index.html" -- true

echo "== 5. Register wake-on-HTTP service (verified syntax, docs.fly.io/sprites/concepts/services) =="
sprite exec -s om-samsat -- sprite-env services create om-samsat --cmd node --args server.js --dir /home/sprite/om-samsat --http-port 8080

echo "== 6. Make the URL public =="
sprite config update --url-auth public || sprite url update --auth public || echo "TODO: set URL auth to public in the Sprites dashboard (see README)."

echo "== 7. Attach connectors in the dashboard =="
echo "   Sprites dashboard > your org > Connectors > Add connection:"
echo "   - OpenRouter (managed connector, 1 click) — access: name prefix om-samsat"
echo "   - Box — access: name prefix om-samsat"
echo "   - Pinecone — access: name prefix om-samsat (create an index first; set PINECONE_INDEX env on the service if you want vector upsert)"
echo "   Until then the app runs on honest LOCAL_FALLBACK — see /connected."

echo "== 8. Smoke test =="
sprite exec -s om-samsat -- curl -s http://localhost:8080/health || true
echo "Done. Public URL will be https://om-samsat-<id>.sprites.app — run 'sprite url -s om-samsat' to get the exact URL."
