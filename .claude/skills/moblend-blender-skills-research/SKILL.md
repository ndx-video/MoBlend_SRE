---
name: moblend-blender-skills-research
description: >
  Blender MCP ecosystem research for Mo.Blend: adapt/reject decisions, mapping external
  MCP tools to moblend_* broker tools, and when to use Template Inspector vs broker
  vs harness MCP. Use when evaluating Blender MCP repos, bpy authoring, or agent
  skill boundaries for Mo.Blend.
---

# Blender MCP Research

Primary reference: [specs/blender-mcp-research.md](../../../specs/blender-mcp-research.md). Architecture boundaries: [docs/ARCHITECTURE.md](../../../docs/ARCHITECTURE.md).

## Stance

| Source | Stance |
|--------|--------|
| Blender Lab MCP | Reference — MCP schema discipline |
| blender-ai-mcp | Reference — verify-after-apply |
| BlenderLM | Reference — FastAPI bridge ≈ broker |
| blender-mcp (ahujasid) | **Reject** for runtime |
| LLM-Blender-Agent | Out of scope |

Do not copy GPL/LGPL addon code into MoBlend_SRE or MoBlend_Studio/engine/.

## Routing

| Task | Surface |
|------|---------|
| Manifest parameter edits | Broker — skill `moblend-broker-tools` |
| Kit Lua/pages/React/flows | Harness MCP — skill `sentinel-harness-mcp` |
| Raw bpy scene graph | MoBlend_TemplateInspector (PRD 8) |
| Socket Blender MCP in Kit | **STOP** — violates PRD 1–2 |

## Verify-after-apply

After `moblend_apply_parameters`: re-read manifest or `moblend_render_preview` before reporting success.

Stance changes → new `.progress/` entry; do not edit prior progress files.