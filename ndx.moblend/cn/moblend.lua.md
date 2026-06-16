# skill twin — ndx.moblend/cn/moblend.lua

Thin REST connector to the Mo.Blend broker. Loaded by flows via `require("cn/moblend")`.

## Secrets (harness vault)

| Secret | Default | Purpose |
|--------|---------|---------|
| `moblend_broker_url` | `http://127.0.0.1:8000` | Broker base URL |
| `moblend_broker_token` | (empty) | Optional `Authorization: Bearer` for public bind |

## API

| Function | HTTP |
|----------|------|
| `health()` | `GET /api/v1/health` |
| `catalog()` | `GET /api/v1/templates` |
| `manifest()` | `GET /api/v1/manifest` |
| `load_project(path)` | `POST /api/v1/project/load` |
| `apply_parameters(delta)` | `PATCH /api/v1/parameters` |

PATCH uses `sn.cn.sn.http.exec` (arbitrary HTTP method). Returns `{ status, body, json }`.