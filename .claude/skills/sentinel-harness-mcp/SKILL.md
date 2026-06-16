---
name: sentinel-harness-mcp
description: >
  Sentinel harness MCP for MoBlend_SRE: start harness with --mcp, Cursor mcp.json,
  harness_health, source_read, scaffold_create, flow_run, kit_reload, and snprod
  bearer auth. Use when editing SRE/kit source, running flows, or scaffolding ndx.moblend
  assets — not when mutating .mo.blend templates (use moblend-broker-tools).
---

# Sentinel Harness MCP

## Start harness

```powershell
cd E:\_CODE\MoBlend_SRE
$env:SENTINEL_VAULT_PASSPHRASE = "<from .sentinel/harness.env>"
..\sentinel\snprod.exe harness start -p . --mcp --mcp-listen 8280
# Daemon: add -d
```

| Service | Default | This project |
|---------|---------|--------------|
| Harness API | `:8080` | `.sentinel/config.json` → `api.port` |
| Harness MCP | API+100 → `:8180` | **`:8280`** (`--mcp-listen 8280`) |

If 8180 is busy, the harness exits unless you pass `--mcp-listen`. Sync Cursor config to the printed port.

## Cursor MCP config

Copy `.cursor/mcp.json.example` → `.cursor/mcp.json` (gitignored). Fill tokens:

- Harness: `.sentinel/config.json` → `api.tokens[0]`
- Broker: `%USERPROFILE%\.moblend\config.json` → `apiToken`

```json
{
  "mcpServers": {
    "sentinel-harness": {
      "url": "http://127.0.0.1:8280",
      "headers": { "Authorization": "Bearer <harness-token>" }
    },
    "moblend-broker": {
      "url": "http://127.0.0.1:8000/mcp/stream",
      "headers": { "Authorization": "Bearer <broker-token>" }
    }
  }
}
```

**sndev** with `debug_mode: true` — no bearer on harness MCP. **snprod** requires bearer always.

## Tool catalog (common)

| Tool | Use |
|------|-----|
| `harness_health` | Uptime, kits loaded, component status |
| `source_read` | Read file under SRE root (e.g. `ndx.moblend/fl/health.lua`) |
| `scaffold_create` | New flow, connector, module, page |
| `kit_reload` / `harness_reload_sre` | Pick up scaffold or file edits |
| `flows_list` / `flow_get` | Discover `ndx-moblend:*` flows |
| `flow_run` | Queue manual execution |
| `execution_get` | Poll until `completed` |
| `kits_list` / `kit_get` | Kit manifest |
| `secrets_list` | Vault secret **names** only |

After `scaffold_create`, always `kit_reload` before `flow_run`.

## Typical agent sequence

1. `harness_health` — confirm kit registered
2. `source_read` — inspect existing flow or connector
3. `scaffold_create` — new `fl/my-flow.lua` under `ndx.moblend`
4. `kit_reload`
5. Edit file locally; add skill twin `.md`
6. `kit_reload` again
7. `flow_run` → `execution_get` until done

## REST parity (when MCP unavailable)

```powershell
$token = (Get-Content .sentinel\config.json | ConvertFrom-Json).api.tokens[0]
$h = @{ Authorization = "Bearer $token" }
Invoke-RestMethod http://127.0.0.1:8080/hl -Headers $h
Invoke-RestMethod http://127.0.0.1:8080/hl/kt -Headers $h
```

Flow run: `POST /fl/ndx-moblend:health/run` with Bearer header.

## Verify stack

```powershell
.\scripts\verify-kit.ps1
```

Checks broker, harness, kit listing, key flows, MCP initialize on `:8280`.

## Security

- MCP with snprod = full SRE control (run flows, scaffold files, disable kits)
- `secrets_list` never returns values — use `snprod sre secret set` CLI
- Do not commit `.cursor/mcp.json` with real tokens

## Related

- [docs/OPERATOR-RUNBOOK.md](../../../docs/OPERATOR-RUNBOOK.md)
- [sentinel/docs/18-MCP-AGENT-INTEGRATION.md](../../../../sentinel/docs/18-MCP-AGENT-INTEGRATION.md)