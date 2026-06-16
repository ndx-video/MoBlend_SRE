---
name: sentinel-harness-mcp
description: >
  Sentinel harness MCP for MoBlend_SRE: start harness with --mcp, Cursor mcp.json,
  harness_health, source_read, scaffold_create, flow_run, kit_reload, and snprod
  bearer auth. Use when editing SRE/kit source, running flows, or scaffolding ndx.moblend
  assets — not when mutating .mo.blend templates (use moblend-broker-tools).
---

# Sentinel Harness MCP

Harness plane only. Startup and auth: [docs/OPERATOR-RUNBOOK.md](../../../docs/OPERATOR-RUNBOOK.md).

| Service | This project |
|---------|--------------|
| Harness API | `:8080` |
| Harness MCP | **`:8280`** (`--mcp-listen 8280`) |

Cursor config: copy `.cursor/mcp.json.example` → `.cursor/mcp.json`. **snprod** requires bearer on REST and MCP; **sndev** with `debug_mode: true` does not.

## Tool catalog

| Tool | Use |
|------|-----|
| `harness_health` | Uptime, kits loaded |
| `source_read` | Read SRE file |
| `scaffold_create` | New flow, connector, module, page |
| `kit_reload` / `harness_reload_sre` | Pick up edits |
| `flows_list` / `flow_run` / `execution_get` | Run `ndx-moblend:*` flows |
| `secrets_list` | Vault secret **names** only |

After `scaffold_create`, always `kit_reload` before `flow_run`.

## Typical sequence

1. `harness_health` → 2. `source_read` → 3. `scaffold_create` → 4. `kit_reload` → 5. edit + skill twin → 6. `kit_reload` → 7. `flow_run` → `execution_get`

## Verify

```powershell
.\scripts\verify-kit.ps1
```

Full tool reference: [sentinel/docs/18-MCP-AGENT-INTEGRATION.md](../../../../sentinel/docs/18-MCP-AGENT-INTEGRATION.md).