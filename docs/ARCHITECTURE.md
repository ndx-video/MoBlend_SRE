# Architecture — MoBlend_SRE

On-demand reference. Root [AGENTS.md](../AGENTS.md) stays minimal; load this when changing cross-cutting design.

## Ecosystem

| Repo | Role | Milestone |
|------|------|-----------|
| **MoBlend_SRE** (this repo) | Sentinel SRE + `ndx.moblend` kit; agent skills; Kit UI | M5 |
| **sentinel** (`../sentinel`) | Harness binary (`sndev.exe` / `snprod.exe`) | — |
| **MoBlend_Studio** (`../MoBlend_Studio`) | Headless engine, broker (`127.0.0.1:8000`), Wails Studio | M0–M4; broker MCP with M5 |
| **MoBlend_Lib** | Official template library (`lib.moblend.dev`) | M4 |
| **MoBlend_TemplateInspector** | Blender addon for template authors (raw bpy) | PRD 8 |
| **MoBlend_OBS** | OBS browser dock | M6 |

**PRD:** [PRD 6 — Sentinel Kit UI](../../MoBlend_Studio/specs/PRD%206%20-%20Sentinel%20Kit%20UI.md)  
**M5 spec:** [specs/ndx.moblend.kit.md](../specs/ndx.moblend.kit.md)  
**Roadmap:** [MoBlend_Studio ROADMAP § M5](../../MoBlend_Studio/ROADMAP.md)

## What this SRE is

Git-tracked Sentinel project — not the Mo.Blend compute stack. The harness loads this folder, discovers kits, runs Lua flows, serves kit pages, and exposes harness MCP for agents editing Kit source.

End users mutate `.mo.blend` templates through the **Mo.Blend broker** (REST + viewport WebSocket + `moblend_*` MCP). This SRE is the **agent garage**: flows, connectors, pages, and skills that orchestrate broker calls and scaffold Kit assets.

```
  AI agent (Cursor / Claude / Sentinel dashboard)
        |                              |
        | harness MCP (8280)           | Mo.Blend broker MCP/REST (8000)
        v                              v
  ../sentinel/sndev.exe          MoBlend_Studio engine+broker
        |                              |
        +-------- MoBlend_SRE ----------+
                 ndx.moblend kit
```

## Rules (do not violate)

1. **Two MCP planes:** Harness MCP edits **this SRE**. Broker MCP/REST mutates **`.mo.blend` projects** (`moblend_list_templates`, `moblend_inspect_template`, `moblend_apply_parameters`, `moblend_render_preview`). Label which server a skill targets.

2. **Headless manifest-only compute:** Template mutation via broker-validated manifest parameters — not arbitrary `bpy` from Kit flows. Do not port desktop Blender socket MCP stacks; they conflict with [PRD 1–2](../../MoBlend_Studio/specs/PRD%201%20-%20Blender%20Headless%20Base%20Compute.md). Raw scene-graph authoring → **MoBlend_TemplateInspector** (PRD 8).

3. **Viewport = binary WebSocket:** Live canvas uses `WS /api/v1/viewport/stream` (JPEG/WebP). Not SSE or base64 MCP for live UI ([PRD 6 §2.2](../../MoBlend_Studio/specs/PRD%206%20-%20Sentinel%20Kit%20UI.md)).

4. **Studio UI parity:** Kit GUI is **React + TypeScript** cherry-picked from `MoBlend_Studio/desktop/frontend/`. See [specs/ndx.moblend.kit.md §4](../specs/ndx.moblend.kit.md#4-frontend-design--studio-parity). No parallel vanilla JS theme.

5. **Secrets in vault:** Broker tokens via `ctx.secret()` / `sentinel secret set` — never commit.

6. **Skill twins:** Every new `.lua`, `.yaml`, `.gohtml`, `.js` gets a paired `.md` per [Sentinel kit conventions](../../sentinel/docs/05-KIT-DEVELOPMENT.md#skill-twins).

7. **Progress log:** Slice completion → append `.progress/M005*.md` per [.progress/AGENTS.md](../.progress/AGENTS.md).

## Milestone order

**M5a** → **M5b** → **M5c** → **M5d** → **M5e** per [specs/ndx.moblend.kit.md](../specs/ndx.moblend.kit.md). Cross-repo broker gaps live in `MoBlend_Studio` — not blockers for M5a/M5c scaffolding.

**Post-M5:** Studio iframe embed at `/sentinel` — spec §10.

## Skill ownership

| Domain | Location | Notes |
|--------|----------|-------|
| Kit authoring | `.claude/skills/moblend-kit-dev` | Lua, pages, flows, React ui/ |
| Broker tools | `.claude/skills/moblend-broker-tools` | `moblend_*` MCP/REST |
| Harness MCP | `.claude/skills/sentinel-harness-mcp` | scaffold, flow_run |
| Blender MCP research | `.claude/skills/moblend-blender-skills-research` | adapt/reject only |
| bpy scene editing | **Not here** | MoBlend_TemplateInspector |

## Reference index

| Task | Read first |
|------|------------|
| Slice prompts | [specs/ndx.moblend.kit.md](../specs/ndx.moblend.kit.md) |
| Sentinel kit anatomy | [sentinel/docs/05-KIT-DEVELOPMENT.md](../../sentinel/docs/05-KIT-DEVELOPMENT.md) |
| Harness MCP tools | [sentinel/docs/18-MCP-AGENT-INTEGRATION.md](../../sentinel/docs/18-MCP-AGENT-INTEGRATION.md) |
| Mo.Blend API | [Mo.Blend API & Function Spec](../../MoBlend_Studio/specs/Mo.Blend%20API%20&%20Function%20Spec.md) |
| Viewport wire format | [PRD 3 §3.2](../../MoBlend_Studio/specs/PRD%203%20-%20Broker%20(MCP%20%26%20API%20Server).md) |
| Manifest schema | [manifest.schema.json](../../MoBlend_Studio/specs/manifest.schema.json) |