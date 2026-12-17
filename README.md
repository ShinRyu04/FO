# Fucking Opencode

Free, OpenAI-compatible gateway for OpenCode free-tier models. This repository
hosts the documentation and prebuilt binary releases only; the source code is
not published here.

- Panel and API: `http://127.0.0.1:20134`
- API base URL: `http://127.0.0.1:20134/v1`
- Health check: `http://127.0.0.1:20134/health`

The gateway supports OpenAI Chat Completions, Anthropic Messages, and the
OpenAI Responses API, and includes a local admin panel for API keys, usage,
logs, and proxy settings.

## Download

Grab the latest release from
[Releases](https://github.com/ShinRyu04/FO/releases/latest), choose your
platform, and verify the download with its matching `.sha256` file.

| Platform | Archive |
| --- | --- |
| Linux x86_64 | `fucking-opencode_v<version>_linux_amd64.tar.gz` |
| Linux arm64 | `fucking-opencode_v<version>_linux_arm64.tar.gz` |
| macOS Intel | `fucking-opencode_v<version>_darwin_amd64.tar.gz` |
| macOS Apple silicon | `fucking-opencode_v<version>_darwin_arm64.tar.gz` |
| Windows x86_64 | `fucking-opencode_v<version>_windows_amd64.zip` |
| Windows arm64 | `fucking-opencode_v<version>_windows_arm64.zip` |

Every archive has a standalone compiled binary with the runtime embedded, plus
`README-RELEASE.md`, `config.example.json`, and `LICENSE`. No Bun or Node.js
installation is required.

Verify before extracting:

```bash
# Linux
sha256sum -c fucking-opencode_v<version>_linux_amd64.tar.gz.sha256

# macOS
shasum -a 256 -c fucking-opencode_v<version>_darwin_arm64.tar.gz.sha256
```

On Windows, compare `Get-FileHash .\fucking-opencode_v<version>_windows_amd64.zip -Algorithm SHA256`
against the `.sha256` file.

## Quick start

### Linux / macOS

```bash
tar -xzf fucking-opencode_v<version>_linux_amd64.tar.gz
cd fucking-opencode-<version>
chmod +x fucking-opencode
./fucking-opencode
```

### Windows

Extract the whole ZIP to a permanent folder, then run `MULAI.cmd` or
`fucking-opencode.exe`. Do not copy only the `.exe`; keep the other files next
to it.

The gateway listens on `http://127.0.0.1:20134` by default. Change the address
with environment variables:

```bash
PORT=8080 HOST=127.0.0.1 ./fucking-opencode
```

Open `http://127.0.0.1:20134/` for the panel. Use the panel to configure API
keys, or set `FUCKING_OPENCODE_API_KEYS` before starting. If no key is
configured, inference is open on the local listener.

## Configuration

State files are stored in `~/.fucking-opencode`
(`%USERPROFILE%\.fucking-opencode` on Windows):

- `config.json` — runtime configuration
- `settings.json` — saved API keys and panel password
- `models.json` — last discovered model catalog
- `usage.jsonl` — request history

Start from the example config:

```bash
mkdir -p ~/.fucking-opencode
cp config.example.json ~/.fucking-opencode/config.json
```

Common environment variables:

| Variable | Default | Purpose |
| --- | --- | --- |
| `PORT` / `HOST` | `20134` / `127.0.0.1` | Listen address |
| `PANEL_PASSWORD` | *(empty)* | Password for the web panel |
| `FUCKING_OPENCODE_API_KEYS` | *(empty)* | Fallback downstream API keys |
| `FUCKING_OPENCODE_STATE_DIR` | `~/.fucking-opencode` | State directory |
| `FUCKING_OPENCODE_DEFAULT_MODEL` | *(empty)* | Default model for chat requests |
| `UPSTREAM_TIMEOUT_MS` | `120000` | Upstream request timeout |
| `UPSTREAM_PROXY_URL` | *(unset)* | Lock egress to one HTTP/HTTPS proxy |
| `PANEL_ALLOWED_HOSTS` | *(empty)* | Extra hostnames allowed for panel/admin routes |

The gateway is meant to run on loopback. If you expose it through a reverse
proxy, set a panel password, restrict `PANEL_ALLOWED_HOSTS`, and add your own
access controls. For direct LAN access, bind carefully and set a panel
password first.

## Verify it works

```bash
curl -s http://127.0.0.1:20134/health
curl -s http://127.0.0.1:20134/v1/models
```

Model IDs change upstream. Always read the current list from `/v1/models`
instead of hardcoding a name. A chat completion request looks like:

```bash
curl -s -X POST http://127.0.0.1:20134/v1/chat/completions \
  -H 'Authorization: Bearer your-key' \
  -H 'Content-Type: application/json' \
  -d '{"model":"<model-id-from-v1-models>","messages":[{"role":"user","content":"hello"}]}'
```

OpenAI-compatible clients use:

```text
Base URL: http://127.0.0.1:20134/v1
API key:  the key from the panel (or any value if no key is configured)
```

Anthropic-compatible clients use:

```bash
export ANTHROPIC_BASE_URL=http://127.0.0.1:20134
export ANTHROPIC_AUTH_TOKEN=your-key
```

## Notes

- Compiled binaries cannot safely self-update. Replace the executable when a
  new release is published.
- Public release assets contain only the gateway archives and `.sha256`
  checksums.
- License: AGPL-3.0-or-later. See [LICENSE](LICENSE).
