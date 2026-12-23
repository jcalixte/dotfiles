---
name: apoena-gleam-backend
description: Use when an apoena app needs a backend — scaffolds a Gleam (wisp + mist) API in `backend/`, optionally with SQLite via sqlight, plus the Gleam Dockerfile and the web+api docker-compose.yml Coolify deploys from. Called by apoena-new, or on its own to add an API to an existing SPA.
---

<what-to-do>

## Inputs

- **App name** (kebab-case) — the Gleam project uses its snake_case form, `<app_name_snake>`.
- **Project root** — the repo root; the backend lands in `<root>/backend`.
- **SQLite?** — default yes for a backend. Adds `sqlight`, a `data/app.db`, and the compose volume.
- **VM profile** — `idle` (default) or `busy`. Pick `busy` when the app holds live connections (Server-Sent Events, WebSockets), runs heavy computation, or makes many SQLite calls at once. Decides the `ERL_FLAGS` line in the Dockerfile (Step 1).

## Prerequisites

Check both. If either fails, print the remediation and STOP.

| Tool | Check | Remediation |
|---|---|---|
| `docker` | `docker --version` | install OrbStack / Docker Desktop |
| `gleam` | `gleam --version` (≥ 1.0) | `brew install gleam erlang rebar3` |

## Step 1 — Scaffold the backend

From the project root:

```bash
mkdir backend && cd backend
gleam new . --name <app_name_snake>
gleam add wisp mist gleam_erlang gleam_http
```

If SQLite was selected: `gleam add sqlight` and create `src/<app_name_snake>/db.gleam` opening `data/app.db`.

Replace `src/<app_name_snake>.gleam` with a minimal wisp app exposing `GET /api/health` returning `200 ok`. Bind `mist` to port `8000`.

Copy `templates/Dockerfile.gleam` to `backend/Dockerfile`, substituting `<app_name_snake>`, and write `backend/.dockerignore` holding `build` and `data`. The Dockerfile compiles incrementally, so a local `build/` copied in would be reused as is.

**VM profile.** The template's `ERL_FLAGS` line is the `idle` profile. For `busy`, replace that line and its comment with the `busy` ones below. Both keep one dirty CPU thread, one async thread, no busy waiting and the minimal allocator profile. They differ only in schedulers and dirty IO threads.

| Profile | Schedulers | Dirty IO | VM threads | Pick it when | Cost |
|---|---|---|---|---|---|
| `idle` | 1 | 1 | about 9 | requests wait on the network or on a few SQLite calls; nothing stays connected | 5 to 15% lower peak throughput, which an idle app never reaches |
| `busy` | 2 | 2 | about 12 | live connections, heavy computation, or SQLite calls in parallel | gives back part of the memory saving |

sqlight runs every SQLite call on a dirty IO thread, so with `idle` one slow write queues every read behind it. Against the VM defaults, `idle` measured 16 to 27 MiB less locally and about 10 MiB less in production (server [ADR 0002](https://git.apoena.dev/julien/server/src/branch/main/docs/adr/0002-backend-language-criteria.md)).

```dockerfile
# Two schedulers and two dirty IO threads: live connections and parallel SQLite calls
# (sqlight runs them on dirty IO) would queue on one. See server ADR 0002.
ENV ERL_FLAGS="+S 2:2 +SDcpu 1:1 +SDio 2 +A 1 +sbwt none +sbwtdcpu none +sbwtdio none +Mea min"
```

**Tracing.** Every API request gets an OpenTelemetry server span through [wisp_otel](https://hexdocs.pm/wisp_otel/), exported to OpenObserve at observe.apoena.dev once Coolify turns it on (Step 2). Add the package and start the SDK:

```bash
gleam add wisp_otel
```

```toml
# backend/gleam.toml
[erlang]
extra_applications = ["opentelemetry_exporter", "opentelemetry"]
```

The router traces only `/api` paths, skips the health check Coolify polls every 10 s, and names each span after a route template written by hand. Never pass the raw path: a token in a path segment would land in OpenObserve.

```gleam
import wisp.{type Request, type Response}
import wisp_otel

pub fn handle_request(req: Request) -> Response {
  use <- wisp.log_request(req)
  use <- wisp.rescue_crashes
  use <- trace(req)
  case wisp.path_segments(req) {
    ["api", "health"] -> wisp.ok() |> wisp.string_body("ok")
    _ -> wisp.not_found()
  }
}

fn trace(req: Request, handler: fn() -> Response) -> Response {
  case wisp.path_segments(req) {
    ["api", "health"] -> handler()
    ["api", ..] as segments -> wisp_otel.trace(req, route(segments), handler)
    _ -> handler()
  }
}

/// One case per `/api` route of `handle_request`, every variable segment a
/// `{placeholder}`.
pub fn route(segments: List(String)) -> String {
  case segments {
    _ -> "unmatched"
  }
}
```

Each new route adds a case to `route()`, such as `["api", "items", _] -> "/api/items/{id}"`. A variable route also gets a test that the template holds no sample value: `assert route(["api", "items", "abc"]) == "/api/items/{id}"`.

The backend declares the JSON it sends and receives once, as Gleam types in `wire.gleam`. [typebridge](https://hexdocs.pm/typebridge/) writes the Gleam encoders and decoders and the SPA's TypeScript types from them:

```bash
gleam add gleam_json
gleam add --dev typebridge simplifile
```

Copy `templates/wire.gleam` to `backend/src/<app_name_snake>/wire.gleam` and `templates/wire_test.gleam` to `backend/test/wire_test.gleam`, substituting `<app_name_snake>` in both. Then write the generated files:

```bash
mkdir -p ../src/lib
gleam run -m typebridge -- src/<app_name_snake>/wire.gleam src/<app_name_snake>/wire_json.gleam ../src/lib/wire.ts
```

Handlers build responses with `wire_json.<type>(value)` and read request bodies with `wire_json.<type>_input_decoder()`; the SPA imports its types from `src/lib/wire.ts`. Commit the generated files. `wire_test.gleam` fails while they do not match `wire.gleam`, and `--check` on the same command fails the same way outside the tests. The conventions (camelCase keys, `kind`-tagged unions, `Input` types as request bodies) are in the header of `wire.gleam` and the typebridge README.

**Zed format-on-save** — merge `templates/zed-gleam.json` into the project-root `.zed/settings.json`, creating the file when the project has none:

```bash
mkdir -p .zed && [ -f .zed/settings.json ] || echo '{}' > .zed/settings.json
jq -s '.[0] * .[1]' .zed/settings.json <skill-dir>/templates/zed-gleam.json > .zed/settings.json.tmp && mv .zed/settings.json.tmp .zed/settings.json
```

It adds a `Gleam` entry under `languages` and leaves the oxfmt entries for TS/JS/Vue alone. On save Zed pipes the buffer through `gleam format --stdin`, the same formatter as `gleam format` on the command line. The file sits at the repo root, not in `backend/`, because Zed reads `.zed/settings.json` from the folder it opened. Zed needs its Gleam extension installed to recognise `.gleam` files at all. If `jq` fails because the file has comments, add the `Gleam` entry by hand.

## Step 2 — docker-compose

Copy `templates/docker-compose.yml` to the project root. Substitute `<APP_NAME>`. If no SQLite, remove the top-level `volumes:` block and the `volumes:` mount from `api`.

The compose file's presence is what makes Coolify pick the **Docker Compose** build pack instead of the plain Dockerfile one — so only create it when there really is a backend.

The template already follows these rules. Keep them when you edit it:

- **Never publish a host port.** Coolify's Traefik already owns host port 80 and routes to the container by label, so `ports: - "80:80"` fails the deploy with `Bind for 0.0.0.0:80 failed: port is already allocated`. Use `expose`, not `ports`, on both services.
- **Every service has a `healthcheck`.** Without one Coolify reports the app as `running:unknown` and cannot tell a booted container from a crashed one. Both base images are Alpine, so busybox `wget` is available. `web` waits for `api` with `depends_on: {api: {condition: service_healthy}}`. After deploy, the app status must read `running:healthy`.
- **The SQLite volume is named.** A bind mount (`./data:/app/data`) points at the build artifact directory, which Coolify replaces on each deploy, so the data is lost.
- **Tracing is off by default.** Coolify only passes the variables the compose file names, so the four `OTEL_*` lines stay in `api`. To turn tracing on, set three variables on the Coolify app: `OTEL_TRACES_EXPORTER=otlp`, `OTEL_EXPORTER_OTLP_ENDPOINT=https://observe.apoena.dev/api/default`, and `OTEL_EXPORTER_OTLP_HEADERS` with the value from the artefacts app (`aerdnxno1s9tdcprxfe0pblh`), marked literal. That value is `Authorization=Basic <base64 of otel-ingest@apoena.dev:token>` for the OpenObserve `otel-ingest` service account, never the root login. Keep the literal space after `Basic`: the Erlang SDK does not URL-decode the header, so `%20` is sent as is and OpenObserve answers 401. Make all three runtime-only (`is_buildtime: false`, `is_runtime: true` in the envs API; untick "Available at Buildtime" in the UI). A build-time variable becomes a build arg, so a Dockerfile that runs `gleam test` exports its test requests as spans, and the header lands in the image history. Redeploy, call an API route, and the span appears in OpenObserve under the app's service name.

The SPA reaches the API inside the compose network, through nginx. Add this block to `nginx.conf` (from **apoena-spa-scaffold**), inside `server { … }`:

```nginx
  location /api/ {
    proxy_pass http://api:8000;
    proxy_set_header Host $host;
    proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
    proxy_set_header X-Forwarded-Proto $scheme;
  }
```

## Step 3 — Verify

`cd backend && gleam format --check` passes (run `gleam format` first if it does not), and `gleam test` passes, including `wire_test`. Then `gleam run` boots on `:8000`; curl `http://localhost:8000/api/health` returns `ok`, then kill it. If the frontend was scaffolded with the `/api` dev proxy, `pnpm dev` on `:5173` should reach the same endpoint through `/api/health`.

</what-to-do>

<supporting-info>

## Stack rationale

- **Gleam wisp + mist** — wisp is the request framework, mist the HTTP server. Standard combo.
- **SQLite via `sqlight`** — Gleam binding to SQLite. File lives in `data/app.db`, mounted as a Coolify persistent volume. Persistent storage paths must match what the container writes to (e.g. `/app/data`).

## When the user wants a different backend

This skill only supports Gleam. If the user wants Rust/Node/Go: stop, name what's different, and ask whether to (a) scaffold the backend by hand after the repo + Coolify parts run, or (b) skip the automated bootstrap entirely.

## Files in this skill

- `templates/Dockerfile.gleam` — Gleam build with dependencies in a cached layer → erlang runtime, port 8000, `ERL_FLAGS` for the `idle` VM profile.
- `templates/docker-compose.yml` — web + api + named SQLite volume, `expose` only, with healthchecks.
- `templates/wire.gleam` — starter `backend/src/<app_name_snake>/wire.gleam` with one record; its header gives the typebridge command and conventions.
- `templates/wire_test.gleam` — fails while `wire_json.gleam` or `src/lib/wire.ts` is stale.
- `templates/zed-gleam.json` — merged into `.zed/settings.json`; makes Zed format `.gleam` files on save with `gleam format --stdin`.

</supporting-info>
