---
name: moblend-broker-tools
description: >
  Mo.Blend broker REST and MCP tool loop: moblend_list_templates, moblend_inspect_template,
  moblend_apply_parameters, moblend_render_preview, manifest PATCH deltas, and viewport
  WebSocket streaming. Use when driving template state, catalog, parameters, or previews
  through the broker at :8000 — not the Sentinel harness MCP.
---

# Mo.Blend Broker Tools

Broker plane only — not harness MCP. Architecture: [docs/ARCHITECTURE.md](../../../docs/ARCHITECTURE.md).

| | Harness MCP | **Broker MCP/REST** |
|---|-------------|---------------------|
| Port | 8280 (`--mcp-listen`) | `8000` |
| Mutates | SRE Kit source | `.mo.blend` + manifest |
| Cursor server | `sentinel-harness` | `moblend-broker` |

Prerequisites and vault setup: [docs/OPERATOR-RUNBOOK.md](../../../docs/OPERATOR-RUNBOOK.md).

## MCP tool loop (PRD 6 §3.1)

1. **`moblend_list_templates`** — catalog
2. **`moblend_inspect_template`** — load `.mo.blend`, `parameters[]` schema
3. **`moblend_apply_parameters`** — manifest delta (`parameters` object)
4. **`moblend_render_preview`** — EEVEE still

Send **deltas only** on refine — not full manifest (PRD 6 §3.2).

## REST equivalents

| Operation | Method | Path |
|-----------|--------|------|
| Health | GET | `/api/v1/health` |
| Catalog | GET | `/api/v1/templates` |
| Load project | POST | `/api/v1/project/load` |
| Manifest | GET | `/api/v1/manifest` |
| Apply delta | PATCH | `/api/v1/parameters` |

Kit flows: `ndx-moblend:health`, `list-templates`, `load-and-inspect`, `apply-parameters`. Details: [ndx.moblend/README.md](../../../ndx.moblend/README.md).

## Viewport

Live UI: `ws://127.0.0.1:8000/api/v1/viewport/stream` — not MCP base64. `moblend_render_preview` is single-frame verification only.

## Reference

- `MoBlend_Studio/engine/moblend/mcp_tools.py`
- `ndx.moblend/cn/moblend.lua`
- `MoBlend_Studio/specs/manifest.schema.json`