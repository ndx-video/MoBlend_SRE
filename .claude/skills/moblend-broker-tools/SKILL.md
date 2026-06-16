---
name: moblend-broker-tools
description: >
  Mo.Blend broker REST and MCP tool loop: moblend_list_templates, moblend_inspect_template,
  moblend_apply_parameters, moblend_render_preview, manifest PATCH deltas, and viewport
  WebSocket streaming. Use when driving template state, catalog, parameters, or previews
  through the broker at :8000 — not the Sentinel harness MCP.
---

# Mo.Blend Broker Tools

## Plane

| | Harness MCP | **Broker MCP/REST** |
|---|-------------|---------------------|
| Port | 8180 or `--mcp-listen` (e.g. 8280) | `8000` |
| Mutates | SRE Kit source | `.mo.blend` project + manifest |
| Cursor server | `sentinel-harness` | `moblend-broker` |

Never conflate the two in one workflow without labeling which server is targeted.

## Prerequisites

```powershell
cd ..\MoBlend_Studio
.\scripts\dev.ps1    # keep Blender/broker running
curl http://127.0.0.1:8000/api/v1/health   # loaded: true
```

Broker token (if auth enabled): `%USERPROFILE%\.moblend\config.json` → `apiToken`.

Kit vault mirror (for Lua flows):

```powershell
..\sentinel\snprod.exe sre secret set moblend_broker_url http://127.0.0.1:8000 -p . --no-input
..\sentinel\snprod.exe sre secret set moblend_broker_token <token> -p . --no-input
```

## MCP tool loop (PRD 6 §3.1)

Standard cascade for prompt-to-project:

1. **`moblend_list_templates`** — discover catalog; filter by `category` / `query`
2. **`moblend_inspect_template`** — load `.mo.blend`, return `parameters[]` schema
3. **`moblend_apply_parameters`** — apply manifest delta (`parameters` object)
4. **`moblend_render_preview`** — EEVEE still; returns `image_base64` / `data_url`

Verify after apply: re-read manifest or render preview before telling the user the state is final.

### Iterative refinement (PRD 6 §3.2)

Send **deltas only** — do not resend the full manifest:

```json
{ "parameters": { "primary_color": "#00f0ff", "bloom_intensity": 1.5 } }
```

## REST equivalents (Kit connector `cn/moblend.lua`)

| Operation | Method | Path |
|-----------|--------|------|
| Health | GET | `/api/v1/health` |
| Catalog | GET | `/api/v1/templates` |
| Load project | POST | `/api/v1/project/load` `{ "path": "..." }` |
| Manifest | GET | `/api/v1/manifest` |
| Apply delta | PATCH | `/api/v1/parameters` `{ "parameters": { ... } }` |

Kit flows wrapping REST:

| Flow | ID |
|------|-----|
| Health probe | `ndx-moblend:health` |
| List templates | `ndx-moblend:list-templates` |
| Load + inspect | `ndx-moblend:load-and-inspect` |
| Apply delta | `ndx-moblend:apply-parameters` |

Run via harness (snprod needs Bearer):

```powershell
$h = @{ Authorization = "Bearer $token"; "Content-Type" = "application/json" }
Invoke-RestMethod -Uri http://127.0.0.1:8080/fl/ndx-moblend:list-templates/run -Method POST -Headers $h -Body '{}'
```

## Viewport (live canvas)

**Not** MCP base64 for the live UI. Use binary WebSocket:

```
ws://127.0.0.1:8000/api/v1/viewport/stream
```

Kit React (M5d) reuses `useViewportStream.ts` from Studio unchanged. MCP `moblend_render_preview` is for **single-frame** agent verification only.

## Example parameter delta

After inspect returns `headline_text`, `sub_text`, `primary_color`:

```json
{
  "parameters": {
    "headline_text": "Alex",
    "sub_text": "@TechAlex",
    "primary_color": "#ff00aa"
  }
}
```

## Implementation reference

- MCP tools: `MoBlend_Studio/engine/moblend/mcp_tools.py`
- MCP server: `MoBlend_Studio/engine/moblend/mcp_server.py`
- Kit adapter: `ndx.moblend/cn/moblend.lua`
- Manifest schema: `MoBlend_Studio/specs/manifest.schema.json`

## Forbidden

- Socket Blender MCP addons for end-user template mutation
- Arbitrary `bpy.ops` — only manifest-validated parameters
- Streaming viewport frames over SSE or MCP tool results in the Kit UI