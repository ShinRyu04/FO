<p align="center">
  <img src="panel-avatar.png" alt="Fucking Opencode" width="160">
</p>

<h1 align="center">Fucking Opencode</h1>

<p align="center">
  OpenAI-, Anthropic-, and Responses-compatible gateway for OpenCode free-tier models,<br>
  with a self-hosted operations panel. Prebuilt standalone binaries for Linux, macOS, and Windows.
</p>

<p align="center">
  <a href="LICENSE"><img src="https://img.shields.io/badge/license-AGPL--3.0--or--later-blue" alt="AGPL-3.0-or-later license"></a>
  <a href="https://github.com/ShinRyu04/FO/releases/latest"><img src="https://img.shields.io/badge/release-v0.1.9-informational" alt="Latest release"></a>
  <img src="https://img.shields.io/badge/runtime-Bun-black" alt="Bun runtime">
</p>

Fucking Opencode is a local HTTP front end for the **OpenCode free tier**.
Point any harness that speaks OpenAI Chat Completions, Anthropic Messages, or
the OpenAI Responses API at it and calls are forwarded through the same wire
identity the official OpenCode CLI uses.

The gateway keeps the upstream transport, gate handling, proxy pool, and
self-healing engine, then adds a complete control plane: login-protected panel,
editable API key and password, health page, usage charts, request history, API
docs, playground, and agent integration snippets.

The public repository ([ShinRyu04/FO](https://github.com/ShinRyu04/FO)) is the
distribution point: releases contain standalone compiled binaries, and that
repository holds the documentation and installer files. Gateway source code is
kept private.

```text
Panel:   http://127.0.0.1:20134/
API:     http://127.0.0.1:20134/v1
Health:  http://127.0.0.1:20134/health
```

## Download

Get the latest version from
[Releases](https://github.com/ShinRyu04/FO/releases/latest). Current version:
**v0.1.9**.

| Platform | Archive |
| --- | --- |
| Linux x86_64 | `fucking-opencode_v0.1.9_linux_amd64.tar.gz` |
| Linux arm64 | `fucking-opencode_v0.1.9_linux_arm64.tar.gz` |
| macOS Intel | `fucking-opencode_v0.1.9_darwin_amd64.tar.gz` |
| macOS Apple silicon | `fucking-opencode_v0.1.9_darwin_arm64.tar.gz` |
| Windows x86_64 | `fucking-opencode_v0.1.9_windows_amd64.zip` |
| Windows arm64 | `fucking-opencode_v0.1.9_windows_arm64.zip` |

Every archive contains a standalone compiled binary with the Bun runtime
embedded, plus `config.example.json`, `README-RELEASE.md`, and `LICENSE`.
Windows archives also contain `MULAI.cmd` and `PANDUAN.md`. No Bun or Node.js
installation is required.

Verify a download before extracting:

```bash
# Linux
sha256sum -c fucking-opencode_v0.1.9_linux_amd64.tar.gz.sha256

# macOS
shasum -a 256 -c fucking-opencode_v0.1.9_darwin_arm64.tar.gz.sha256
```

On Windows:

```powershell
Get-FileHash .\fucking-opencode_v0.1.9_windows_amd64.zip -Algorithm SHA256
```

Compare the result with the matching `.sha256` file.

## Quick start

### Linux / macOS

```bash
tar -xzf fucking-opencode_v0.1.9_linux_amd64.tar.gz
cd fucking-opencode-0.1.9
chmod +x fucking-opencode
./fucking-opencode
```

### Windows

Extract the entire ZIP to a permanent folder, for example
`C:\fucking-opencode`, and run `MULAI.cmd` or `fucking-opencode.exe`. Do not
copy only the `.exe`; keep the launcher, docs, and config alongside it.

The gateway serves on `127.0.0.1:20134`. Open the panel at
`http://127.0.0.1:20134/`, then copy the Base URL and API key from the
integration section.

Change the listener with environment variables:

```bash
PORT=8080 HOST=127.0.0.1 ./fucking-opencode
```

The gateway is designed for loopback use. If you bind a public interface, put
it behind authentication and set a panel password first.

## Dashboard login

`/` and every admin API are behind a password gate when a panel password is
configured. The password is entered without a username. Panel sessions are
signed cookies valid for 12 hours and survive gateway restarts; changing the
password revokes every session, while `/api/logout` revokes only the current
token.

The panel password and downstream API keys can be set in the panel under
**Settings → Access credentials**, or via `PANEL_PASSWORD` and
`FUCKING_OPENCODE_API_KEYS`. When no panel password is set, the loopback panel
is open.

The API key gates inference routes (`/v1/chat/completions`, `/v1/messages`,
`/v1/responses`). `/v1/models` stays open so clients can discover model IDs.

<details>
<summary><b>Features</b></summary>

- `POST /v1/chat/completions` — OpenAI Chat Completions, streaming and
  non-streaming, with `reasoning_content` and tool-call name de-collision.
- `POST /v1/messages` — Anthropic Messages compatibility.
- `POST /v1/responses` — OpenAI Responses wire format, including streamed
  lifecycle events for Codex-style clients.
- Adaptive identity — derives the OpenCode CLI version, session ID recipe,
  User-Agent, gate headers, tool schemas, and inference endpoints from the
  update API, GitHub source, and provider catalog.
- Reactive self-healing — on `403`, `426`, or `404` the gateway refreshes its
  recipe and catalog, evicts stale sessions, escalates the tool profile, and
  retries once. Duplicate retries and GitHub refreshes are suppressed for 30
  seconds after a full-shape refusal.
- Gate-shape audit — an ambiguous `403 FreeTierError` is checked against the
  required anchors (`read`, the CLI User-Agent shape, session headers) before
  it is reported as an egress problem. An explicit IP abuse block is terminal
  and is never retried.
- Egress control — direct, single HTTP/HTTPS proxy, egress relay, or a proxy
  pool with per-entry health, cooldown, and persisted state.
- Usage metering — local JSONL history, six KPI cards, a 24-bucket stacked
  token chart, cached-token tracking, and per-model totals.
- Operations panel — overview, health, egress, pool, usage, history, endpoint,
  API docs, playground, and settings. Chinese, Indonesian, and English.
- Editable credentials — API key and panel password stored in
  `~/.fucking-opencode/settings.json` with mode `0600`.

</details>

<details>
<summary><b>Configuration (all environment variables)</b></summary>

| Variable | Default | Purpose |
| --- | --- | --- |
| `PORT` / `HOST` | `20134` / `127.0.0.1` | Listen address; keep loopback unless fronted by auth |
| `ADMIN_PORT` / `ADMIN_BIND` | `0` / `HOST` | Serve the panel and `/api/*` on a separate port; inference stays on `PORT` |
| `PANEL_PASSWORD` | *(empty)* | Fallback panel password when `settings.json` has none |
| `PANEL_ALLOWED_HOSTS` | *(empty)* | Extra `Host` names accepted by the panel and admin APIs |
| `FUCKING_OPENCODE_API_KEYS` | *(empty)* | Comma-separated fallback API keys; every listed key is accepted |
| `FUCKING_OPENCODE_DEFAULT_MODEL` | *(empty)* | Model used when a chat request omits `model` |
| `FUCKING_OPENCODE_STATE_DIR` | `~/.fucking-opencode` | Settings, proxy, pool health, usage, history |
| `FUCKING_OPENCODE_USAGE_FILE` | `<state>/usage.jsonl` | Override the usage ledger path (absolute or relative to state dir) |
| `FUCKING_OPENCODE_CONFIG` | `<state>/config.json` | Runtime config file, hot-reloaded on change |
| `OPENCODE_CACHE_DIR` | `<state>/cache` | Catalog cache (`off` disables disk caching) |
| `CORS_ORIGIN` | *(empty, localhost)* | Allowed CORS origins, comma-separated or `*` |
| `UPSTREAM_TIMEOUT_MS` | `120000` | Upstream fetch deadline |
| `MAX_BODY_BYTES` | `10485760` | Maximum request body (10 MiB) |
| `MAX_PROMPT_TOKENS` | `0` | Reject prompt estimates above this (HTTP 413 `prompt_budget_exceeded`); `0` disables |
| `IDENTITY_TTL_MS` | `900000` | Identity freshness window (15 minutes) |
| `UPDATE_MODE` | `reactive` | `reactive` adopts releases on `403`/`426`; `always` adopts on TTL expiry |
| `GATE_RETRY_COOLDOWN_MS` | `30000` | Duplicate full-shape retry suppression |
| `GATE_REFRESH_COOLDOWN_MS` | `30000` | Forced GitHub/catalog refresh suppression |
| `DNS_RESULT_ORDER` | `ipv4first` | `ipv4first`, `ipv6first`, or `verbatim` |
| `TOOL_PROFILE_SCOPE` | `core` | `core` sends minimal anchors then escalates; `full` always sends all tools |
| `OPENCODE_CHANNEL` | `latest` | `latest`, `beta`, or `dev` |
| `OPENCODE_MAJOR` | *(unset)* | Pin a CLI major version |
| `OPENCODE_USER_AGENT` | *(derived)* | Override the User-Agent and disable derivation |
| `OPENCODE_CATALOG_URL` | `https://models.opencode.ai/api.json` | Provider catalog |
| `OPENCODE_CHAT_URL` | *(derived)* | Upstream Chat Completions endpoint |
| `OPENCODE_RESPONSES_URL` | *(derived)* | Upstream Responses endpoint |
| `UPSTREAM_RELAY_URL` | *(unset)* | Inference egress relay (`x-relay-target` / `x-relay-path`) |
| `UPSTREAM_PROXY_URL` | *(unset)* | Lock egress to one HTTP/HTTPS proxy |
| `UPSTREAM_PROXY_POOL` | *(unset)* | Lock egress to a pool, comma- or newline-separated |
| `UPSTREAM_PROXY_STRATEGY` | `round-robin` | `round-robin`, `failover`, or `random` |
| — | — | Add `#pool` (or `pool+`) to a pool URL to mark a rotating endpoint: new IP per connection, never cooled down |
| `ALLOW_NODE` | *(unset)* | Bypass the Bun guard for offline tests only |
| `FUCKING_OPENCODE_USAGE_MAX_BYTES` | `5242880` | Usage ledger rotation threshold (64 KiB–1 GiB); rotated by halving in place |
| `MAX_INFLIGHT` | `64` | Concurrent inference cap; `0` disables the gate |
| `MAX_INFLIGHT_WAIT_MS` | `30000` | Queue wait before `429 gateway_busy`; `0` fails immediately |
| `METRICS_TOKEN` | *(unset)* | Require `Authorization: Bearer` on `/metrics` |
| `UPSTREAM_EGRESS_RETRIES` | `3` | Exit swaps per request when the upstream answers `429`, an IP-level `403`, or `5xx`; `0` disables. |
| `FIRST_EVENT_TIMEOUT_MS` | `15000` | Abort and cool an exit when a `200` upstream sends no first SSE event; `0` disables |
| `ANON_BACKOFF_THRESHOLD` | `0` | Consecutive final `429`/IP-abuse rejections before the anonymous lane pauses; `0` disables |
| `ANON_BACKOFF_BASE_HOURS` | `1` | First pause length; doubles per trip |
| `ANON_BACKOFF_MAX_HOURS` | `24` | Pause ceiling |
| `REASONING_EFFORT` | *(empty)* | Default `reasoning_effort` when the client omits it (`none`…`max`) |
| `REASONING_EFFORT_BY_MODEL` | *(empty)* | JSON object of model → level, overriding `REASONING_EFFORT` per model |
| `PANEL_TLS_CERT` / `PANEL_TLS_KEY` | *(unset)* | Serve panel, API, and inference over HTTPS on both listeners when both are set |
| `NOTIFY_WEBHOOK_URL` | *(unset)* | Discord/Telegram/generic webhook for incident alerts (deduped 5 min, max 10/min) |
| `NOTIFY_TELEGRAM_CHAT_ID` | *(unset)* | Chat id required when the webhook URL is a Telegram bot endpoint |
| `FUCKING_OPENCODE_MODEL_GROUP_WEIGHTS` | *(unset)* | JSON alias → model → weight (1..100); overrides `modelGroupWeights` in `config.json` |

Changing a credential or proxy in the panel applies immediately. Other
environment changes require a restart.

`config.json` (path overridable with `FUCKING_OPENCODE_CONFIG`) accepts
`defaultModel` (string), `upstreamTimeoutMs` (1000–600000),
`maxBodyBytes` (1024–104857600), `autoUpdate` (boolean), `modelGroups`
(alias → ordered model list, max 20), `reasoningEffort` (string level), and
`reasoningEffortByModel` (model → level). Precedence is environment > file >
built-in default. Edits apply within one second, no restart; invalid values are
rejected and the last valid snapshot stays active. `GET /api/config` returns the
effective values, their source, and the last parse error.

A request for a group alias is sent to the first candidate; a `404`/`410`/
`429`/`5xx` before any response bytes tries the next one. Failed models cool
down in `<state>/model-health.json` (`404` 5 min, `429` 1 min, `5xx` 30 s) and
are skipped by later requests until the cooldown expires.

`GET /api/diagnostics?hours=24` returns per-egress and per-model request
counts, `429`/`5xx` totals, the current success streak, active model
cooldowns, and the last gateway rejection. The panel's Routing Diagnostics
view renders it alongside pool health.

</details>

<details>
<summary><b>API reference and client examples</b></summary>

### Routes

| Route | Dialect | Notes |
| --- | --- | --- |
| `POST /v1/chat/completions` | OpenAI Chat | Streaming folded to JSON for `stream: false` |
| `POST /v1/completions` | OpenAI legacy | Translated to Chat and back to `text_completion`; `prompt` may be 1–8 strings |
| `POST /v1/embeddings` | OpenAI | `501 embeddings_not_supported` (upstream has no embeddings) |
| `POST /v1/messages` | Anthropic | Usage mapping includes cached tokens |
| `POST /v1/responses` | OpenAI Responses | Full streamed lifecycle |
| `GET /v1/models` | OpenAI | Active free models only; remains open |
| `GET /v1/models/{model}` | OpenAI | Single model entry; `404 model_not_found` when retired/unknown |
| `GET /metrics` | Prometheus | `text/plain; version=0.0.4`; optional `METRICS_TOKEN` bearer |
| `GET /openapi.json` | OpenAPI 3.1 | Minimal spec for client generators |
| `GET /health` | — | Identity, gate, egress, and runtime state |
| `POST /api/login` | — | Panel login; throttled after 10 failures per IP in 10 minutes |
| `POST /api/logout` | — | Clears the panel session |
| `GET/POST /api/settings` | — | Read masked credentials; update API key or panel password |
| `GET/POST /api/proxy` | — | Read or update egress; `toggle` enables or disables one pool entry, `coolClear` clears one entry's cooldown (or `"*"` for all) |
| `POST /api/proxy/test` | — | Probe a candidate proxy and report the exit IP; `testId` probes one pool entry by id |
| `GET /api/logs` | — | Gateway event ring (`?lines=`) |
| `GET/POST /api/config` | — | Read or rewrite `config.json` (`defaultModel`, timeouts, `modelGroups`, …); invalid values are rejected whole |
| `POST /api/model-health/reset` | — | Clear all model cooldowns |
| `GET /api/quota` | — | 24-hour `429`/failure totals, cooldown count |
| `GET /api/stats` | — | Totals, model/provider/client/key breakdowns, 24-bucket series, P50/P95/P99, TTFT average |
| `GET /api/history` | — | Request history with range filters |
| `GET /api/events` | — | Gateway log ring tail from `?after=<sequence>` |
| `GET/POST /api/backup` | — | Export or restore `settings.json`, `proxy.json`, `model-health.json`, `config.json` (panel session required) |
| `GET/POST /api/audit` | — | Read the admin audit log (`?limit=`) or clear it with `{"clear":true}` |
| `GET/POST /api/retention` | — | Read or update retention (`usageDays`, `maxUsageMb`, `auditDays`, `backupKeep`) |
| `POST /api/retention/run` | — | Prune now (skipped while retention is disabled) |
| `GET/POST /api/backups` | — | List snapshots, save schedule settings, or create one with `{"create":true}` |
| `POST /api/backups/restore` | — | Restore a listed snapshot by `{"name":"backup-…json"}` |
| `GET/POST /api/autoheal` | — | Read auto-heal state or update its settings |
| `POST /api/autoheal/run` | — | Run one auto-heal round (still honours `intervalSec`) |
| `GET/POST /api/notify` | — | Read masked notification targets or save routing (`targets`, `quietFrom`, `quietTo`, `perMinute`, `retryMax`) |
| `POST /api/notify/test` | — | Send a test notification to one target (`targetId`) or the first enabled target |
| `GET /api/models/simulate?model=` | — | Preview which model a group alias resolves to, including cooldowns |
| `GET /api/observability` | — | Ring buffer of requests, in-flight, exit scoreboard, incidents, health score |
| `POST /api/observability/clear` | — | Clear request traces (incidents/history kept) |
| `GET /api/models` | — | Online models, group candidates, catalog verdicts, cooldowns |
| `POST /api/models/test` | — | Resolve one group alias (or report a single model's verdict) |
| `GET /api/diag/payload` | — | Recorded upstream request shapes and gate anchors |
| `GET /api/diagnostics/bundle` | — | ZIP with redacted health/config/pool/usage/events |
| `GET /api/selftest` · `POST /api/selftest` | — | Run offline self-check probes |
| `GET /api/ops` | — | Safe mode, maintenance schedule, webhook status |
| `POST /api/ops/safe-mode` | — | Pin one lane and stop rotation for N minutes (auto-off) |
| `POST /api/ops/maintenance` | — | Persisted maintenance window (`intervalHours`, quiet `HH:MM`, abuse reactions) |
| `POST /api/ops/webhook-test` | — | Send one test notification |
| `GET /api/keys/usage` | — | Per-key minute/day usage and 24 h top consumers |
| `GET /api/sessions` | — | Session affinity and the egress each session last used |
| `POST /api/backup/preview` | — | Diff a backup against the current state before restoring |

### Connect anything

The examples use port `20134`. Substitute your `PORT` when different.

OpenAI wire format:

```python
from openai import OpenAI

client = OpenAI(base_url="http://127.0.0.1:20134/v1", api_key="your-secret")
response = client.chat.completions.create(
    model="mimo-v2.6-flash-free",
    messages=[{"role": "user", "content": "hello"}],
)
print(response.choices[0].message.content)
```

Anthropic wire format (Claude Code, Aider, and others):

```sh
export ANTHROPIC_BASE_URL=http://127.0.0.1:20134
export ANTHROPIC_AUTH_TOKEN=your-secret
```

curl:

```sh
curl -s http://127.0.0.1:20134/v1/chat/completions \
  -H 'Authorization: Bearer your-secret' \
  -H 'Content-Type: application/json' \
  -d '{"model":"mimo-v2.6-flash-free","messages":[{"role":"user","content":"ping"}],"stream":true}'
```

When a key exists, copy it from **Settings → Agent integration** or the
**API Docs** page. Send it as `Authorization: Bearer <key>` or
`x-api-key: <key>`.

### LiteLLM

```yaml
model_list:
  - model_name: fucking-opencode-mimo
    litellm_params:
      model: openai/mimo-v2.6-flash-free
      api_base: http://127.0.0.1:20134/v1
      api_key: your-secret
```

### 9Router

Add a custom OpenAI-compatible provider with Base URL
`http://127.0.0.1:20134/v1` and the configured key, then import models from the
`/models` endpoint. Register each gateway host as a separate connection if you
run several machines; per-IP limits then fail over.

</details>

<details>
<summary><b>Models and token budgets</b></summary>

Model IDs change upstream. Never hardcode one in a client; read the live list:

```bash
curl -s http://127.0.0.1:20134/v1/models
```

The gateway exposes only zero-cost, non-deprecated catalog entries
(`cost.input === 0`). The catalog is cached at `<cache>/catalog.json` for cold
starts and offline use.

Family shorthands accepted by the gateway include `mimo`, `beam`, `longcat`,
`big-pickle`, `nemotron-free`, `deepseek-flash`, and `glm-flash`. Retired IDs
(for example `cat-jam-free`, `muse-spark-*`, `step-5-preview-free`) return HTTP
`404` locally. Paid models also return `404` instead of being forwarded.

Reasoning models spend tokens before visible output. The gateway applies an
additive floor so a small client `max_tokens` does not return empty content:

| Request | Effective upstream budget |
| --- | --- |
| Catalog `reasoning: true`, or a request with `reasoning_effort` | `min(max(requested, 1024) + 4096, modelMaxOutput)` |
| Standard model | `min(max(requested, 512), modelMaxOutput)` |

The client's requested value is never lowered unless it exceeds the model's
catalog output limit.

</details>

<details>
<summary><b>Panel behavior</b></summary>

The panel is a server-rendered shell with a hash router, no CDN, and no build
step. Language options are 中文, ID, and EN; Indonesian is the default.

- **Overview / Ikhtisar** — KPI cards, egress card, gate state, recent requests.
- **Health check / Pemeriksaan kesehatan** — live `/health` facts and raw JSON.
  Model count comes from `discoveredModels`; proxy details from `egress.proxy`.
- **Proxy egress** — set, test, and clear a single proxy.
- **Proxy pool** — pool entries, strategy, readiness, cooldown; each entry can be
  toggled, probed by id, and have its cooldown cleared without exposing its URL
  to the browser.
- **Usage stats** — KPI cards (requests, input, cached, output, estimated
  cost), a Breakdown panel with model/provider/client/key tabs, a Traffic chart
  with requests/tokens/cache tabs, and a request table with provider, key label,
  status, tokens, TPS, TTFT, duration, plus P50/P95/P99 latency and average TTFT.
- **Request history** — paginated request log and filters.
- **Event stream** — live tail of the gateway's own log ring (`/api/events`),
  newest last, incremental by sequence number.
- **Endpoint** — base URLs, auth headers, model table.
- **API docs** — every real route, OpenAI and Anthropic examples, copyable
  headers.
- **Playground** — send a probe request from the browser.
- **Settings** — access credentials, agent integration, runtime, egress, gate,
  data, and preferences.

### Access credentials

| Value | Used for | Priority |
| --- | --- | --- |
| API key | `Authorization: Bearer` on inference routes | `settings.json` → `FUCKING_OPENCODE_API_KEYS` |
| Panel password | Panel and admin APIs | `settings.json` → `PANEL_PASSWORD` |

Both are stored in `<state dir>/settings.json` with mode `0600`. The panel
returns only a masked preview (`kamu…am`), never the full value. Changing the
panel password clears every existing session and reissues a cookie for the
acting browser.

### Egress proxy and pool

Every outbound request — inference, discovery, identity sync — uses the
configured egress. HTTP, HTTPS, and SOCKS5 proxies are supported; SOCKS5 runs
through a loopback HTTP CONNECT shim so Bun still owns TLS. Credentials persist
in `<state dir>/proxy.json` (mode `0600`) and never appear in `/health`,
`/api/proxy`, or the panel.

A pool keeps per-entry health with exponential cooldown persisted to
`<state dir>/pool-health.json` (mode `0600`). Records are keyed by a hash of the
egress identity, never the credentials. Strategies: `round-robin`, `failover`,
weighted `random`. `/health` reports each entry's host, state, cooldown, and
failure count.

### Usage and history

Requests append to `<state dir>/usage.jsonl`. Each record carries the model,
protocol, stream flag, status, tokens (input, cached, output), duration, the
first-token time for streamed calls (`ttft_ms`), the egress label, plus the
provider, client address, and API-key label (`default` / `none`). Message
content is never stored.

Admin actions append to `<state dir>/audit.jsonl` (mode `0600`, rotated to
`audit.jsonl.1` at 2 MiB) with sensitive keys redacted. Retention settings live
in `<state dir>/retention.json` (disabled by default) and prune `usage.jsonl`,
the audit log, and old snapshots. Scheduled snapshots are written to
`<state dir>/backups/backup-<iso>.json`; restore only accepts names returned by
the list endpoint. Auto-heal state lives in `<state dir>/autoheal.json` and
notification routing in `<state dir>/notify.json` (both `0600`).

The Usage view aggregates that file: totals, a 24-bucket series with a
per-bucket request count, faceted breakdowns by model, provider, client, and
key, P50/P95/P99 latency over successful requests only, and the average TTFT
over streamed requests. Old records without the newer fields show as unknown
instead of fabricated values. History reads the same file with range filters.

</details>

<details>
<summary><b>Self-healing, gate rules, and errors</b></summary>

```text
Client ──▶ Gateway (:20134, Bun) ──▶ https://opencode.ai/inference/...
                 │
                 ├─ 1. Handshake: opencode.ai/update/api/latest/cli/npm
                 │     → CLI version, minimum floor, GitHub commit SHA
                 ├─ 2. Source parse: raw.githubusercontent.com/anomalyco/opencode/<sha>/...
                 │     → session ID recipe, User-Agent, gate headers, tool schemas
                 ├─ 3. Catalog: models.opencode.ai/api.json (disk cached)
                 │     → endpoints, free models, aliases, reasoning limits
                 └─ 4. On 403 / 426 / 404:
                       refresh recipe and catalog, evict stale session ID,
                       mint a fresh ID, escalate tools, retry once
                       (suppressed for 30 s after a full-shape refusal)
```

- A second `403 FreeTierError` within 30 seconds does not trigger another
  GitHub refresh or full-shape retry, so an IP penalty is not amplified.
- An explicit abuse block (`abusive traffic` / `Detect Abuse Traffic`) is
  terminal. The gateway returns it verbatim with
  `X-OpenCode-Gate: ip-abuse` and performs no refresh or retry.
- A shape bug is reported separately: the outgoing request is audited against
  the gate anchors and the missing anchors are named.
- The upstream `x-opencode-log-id` is recorded and exposed at
  `identity.gate.lastRejection` for support tickets.
- `429 FreeUsageLimitError` can mean the allowance is spent or the request is
  missing the harness `<env>` block. The gateway appends the env block when the
  client does not provide one.

### Live health

```bash
curl -s http://127.0.0.1:20134/health
```

The response reports `status`, `version`, `runtime`, `discoveredModels`,
`identity` (User-Agent, release SHA, headers, endpoints, tools),
`identity.gate` (status, cooldown, last rejection), and `egress` (`direct`,
`proxy`, `pool`, or `relay`).

</details>

<details>
<summary><b>Troubleshooting</b></summary>

### The gateway exits immediately or shows an error

Run the launcher from the extracted folder (`MULAI.cmd` on Windows) instead of
double-clicking the binary. The launcher prints the last log lines and pauses
so the error is readable. On Linux/macOS, run `./fucking-opencode` from a
terminal and check the printed error.

### `EADDRINUSE` / port already in use

Another gateway instance is still running. Close it, or start with a different
port:

```bash
PORT=20135 ./fucking-opencode
```

### `403` with "detected abusive traffic"

The gateway flagged the egress IP. It does not retry and returns
`X-OpenCode-Gate: ip-abuse`. `/health` reports
`identity.gate.status: "ip-blocked"`. Only upstream can clear the flag
(`help@anoma.ly`, include the time and `x-opencode-log-id`). Change egress
(proxy, pool, SSH tunnel) or wait.

### `403 FreeTierError` after the automatic retry

The egress IP is in a temporary free-tier cooldown. The gateway suppresses
duplicate retries for 30 seconds. The official CLI gets the same answer from the
same IP. Use another egress or wait.

### `429 RateLimitError` / `FreeUsageLimitError`

Either the per-IP or per-model allowance is spent, or the request is missing the
harness `<env>` block. The gateway appends the block automatically. Wait for
the allowance window to reset, reduce concurrency, or route through a different
egress.

### `404 Model '<id>' has been retired upstream`

The model is deprecated or paid. Read `/v1/models` and switch.

### The panel asks for a password I do not know

Set it with `PANEL_PASSWORD` or clear the stored value in
`<state dir>/settings.json`. If no password is configured, the loopback panel is
open. Change or remove it under **Settings → Access credentials**.

### A client gets `401` after changing the API key

Clients must use the new key immediately. Clearing the key disables the gate and
accepts any non-empty bearer token. `/v1/models` remains open.

### Proxy set in the panel but `/health` shows direct

Read `egress.proxy.source`. `env` means `UPSTREAM_PROXY_URL` owns the setting
and locks the panel; edit the environment and restart. `file` means the panel
value is active. `none` means no proxy is configured.

### SOCKS5 proxy fails

`socks5://` and `socks5h://` are accepted; the gateway starts a loopback HTTP
CONNECT shim per unique URL. Check the panel's Routing Diagnostics and the
`/health` egress mode. Authentication is none or username/password. Test the
SOCKS server with:

```bash
curl --socks5 host:port https://www.cloudflare.com/cdn-cgi/trace
```

### Windows packaging / checksum issues

Use the matching `.sha256` file and compare it with PowerShell `Get-FileHash`.
If SmartScreen prompts for the downloaded executable, choose **More info → Run
anyway** after verifying the checksum. Keep `MULAI.cmd`, `PANDUAN.md`, and
`config.example.json` in the same folder as the `.exe`.

</details>

<details>
<summary><b>Security</b></summary>

- Keep the gateway on loopback. It is designed for a local machine or a private
  network behind an authenticated reverse proxy.
- The panel is an admin surface. Do not expose it publicly without TLS and an
  additional access layer.
- `settings.json`, `proxy.json`, and `pool-health.json` are mode `0600`. Treat
  them as secrets.
- The gateway does not store message content. Usage records contain model,
  status, latency, and token counts only.
- No full secret is returned to the browser; the settings API returns a masked
  preview.

</details>

## Public repository contents

| Path | Purpose |
| --- | --- |
| `README.md` | Main documentation and download guide |
| `README-RELEASE.md` | Notes for the extracted binary package |
| `CHANGELOG.md` | Version history |
| `config.example.json` | Example runtime configuration |
| `installer/MULAI.cmd` | Windows launcher for release packages |
| `installer/PANDUAN.md` | Indonesian Windows quick guide |
| `LICENSE` | AGPL-3.0-or-later license |
| `THIRD_PARTY_NOTICES.md` | Third-party notices |

The public repository and public release assets do not include gateway source
code or a WARP farm sidecar.

## License

AGPL-3.0-or-later — see [LICENSE](LICENSE). Copyright (c) 2026 ShinRyu04.
