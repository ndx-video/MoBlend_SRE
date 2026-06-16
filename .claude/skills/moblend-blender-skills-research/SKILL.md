---
name: moblend-blender-skills-research
description: >
  Blender MCP ecosystem research for Mo.Blend: adapt/reject decisions, mapping external
  MCP tools to moblend_* broker tools, and when to use Template Inspector vs broker
  vs harness MCP. Use when evaluating Blender MCP repos, bpy authoring, or agent
  skill boundaries for Mo.Blend.
---

# Blender MCP Research — Agent Guide

## Primary reference

Read [specs/blender-mcp-research.md](../../../specs/blender-mcp-research.md) before importing patterns from external Blender MCP projects.

## Quick stance

| Source | Stance |
|--------|--------|
| Blender Lab MCP | **Reference** — MCP schema discipline |
| blender-ai-mcp | **Reference** — verify-after-apply macros |
| BlenderLM | **Reference** — FastAPI bridge ≈ our broker |
| blender-mcp (ahujasid) | **Reject** for runtime — desktop addon + Poly Haven |
| LLM-Blender-Agent | **Out of scope** — generative 3D pipelines |

Do **not** copy GPL/LGPL addon code into `MoBlend_SRE` or `MoBlend_Studio/engine/`.

## Decision tree

```
End user changing a .mo.blend template via manifest parameters?
  → Mo.Blend broker (skill: moblend-broker-tools)
     REST :8000 or MCP moblend_* at /mcp/stream

Editing ndx.moblend Kit Lua, pages, React ui/, or running flows?
  → Sentinel harness MCP (skill: sentinel-harness-mcp)
     :8280 in this project

Raw bpy scene graph / node authoring for template authors?
  → MoBlend_TemplateInspector (PRD 8) — NOT this SRE

Tempted to add Blender socket MCP addon to Kit?
  → STOP — violates PRD 1–2 headless manifest-only compute
```

## Mapping cheat sheet

| Generic Blender MCP idea | Mo.Blend surface |
|--------------------------|------------------|
| List projects | `moblend_list_templates` |
| Open file | `moblend_inspect_template` / `POST /project/load` |
| Read params | `GET /api/v1/manifest` |
| Set property | `moblend_apply_parameters` / `PATCH /parameters` |
| Screenshot | `moblend_render_preview` (still) or viewport WS (live) |
| bpy.ops / mesh edit | Template Inspector only |

## Verification habit (adapted from blender-ai-mcp)

After any `moblend_apply_parameters`:

1. `GET /api/v1/manifest` — confirm values landed, or
2. `moblend_render_preview` — visual check for creative params

Report both tool result and verification to the user.

## When researching new repos

Skim README only. Document in `specs/blender-mcp-research.md` via a **new progress entry** if stance changes — do not edit prior progress files.

## Related skills

- [moblend-kit-dev](../moblend-kit-dev/SKILL.md) — Kit file editing
- [moblend-broker-tools](../moblend-broker-tools/SKILL.md) — broker tool loop
- [sentinel-harness-mcp](../sentinel-harness-mcp/SKILL.md) — SRE editing