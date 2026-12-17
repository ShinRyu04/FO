# fucking-opencode — binary release

This package contains a single compiled executable with the Bun runtime and
gateway embedded. No Node/Bun installation or `node_modules` is required.

## Start

```bash
# Linux / macOS
chmod +x fucking-opencode
./fucking-opencode

# Windows
fucking-opencode.exe
```

The gateway listens on `http://127.0.0.1:20134` by default. Set `PORT` and
`HOST` to change it:

```bash
PORT=8080 HOST=0.0.0.0 ./fucking-opencode
```

On Windows you can also double-click `MULAI.cmd`.

## Data directory

Configuration, API keys, and usage logs live in `~/.fucking-opencode`
(`%USERPROFILE%\.fucking-opencode` on Windows). Override it with
`FUCKING_OPENCODE_STATE_DIR`. To start from the example configuration:

```bash
mkdir -p ~/.fucking-opencode
cp config.example.json ~/.fucking-opencode/config.json
```

## Expose safely

```bash
PANEL_PASSWORD='change-me' ./fucking-opencode
```

Add downstream API keys from the panel (`/`). Each key supports `rpm`, `daily`,
`burst`, `concurrency`, `models`, and an optional expiry (`expiresAt`, epoch
milliseconds). If no key is configured, inference is open on the local
listener; use `FUCKING_OPENCODE_API_KEYS` or the panel to enable key checks.
Keys expire with `401 key_expired`.

The panel and `/api/*` routes are administrative. Keep the gateway bound to
loopback. If you put it behind a reverse proxy, list the accepted hostnames in
`PANEL_ALLOWED_HOSTS` and protect the panel. Do not expose it publicly.

## Check it

```bash
curl -s http://127.0.0.1:20134/health
curl -s http://127.0.0.1:20134/v1/models
curl -s -X POST http://127.0.0.1:20134/v1/chat/completions \
  -H 'Authorization: Bearer <key>' -H 'Content-Type: application/json' \
  -d '{"model":"<model-from-v1-models>","messages":[{"role":"user","content":"hi"}]}'
```

Read model IDs from `/v1/models`; upstream names change over time.

## Notes

- `config.example.json` has `autoUpdate` disabled. Compiled binaries cannot
  safely self-update; replace the executable when upgrading.
- These public builds do not include the WARP farm sidecar.
- License: AGPL-3.0-or-later. See `LICENSE`.
