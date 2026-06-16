# Agent Guide — MoBlend_SRE

Sentinel Runtime Environment (SRE) for the **ndx.moblend** kit — agentic authoring of Mo.Blend templates and the PRD 6 chat-and-canvas workspace.

## Relationship

| Repo | Role | Milestone |
|------|------|-----------|
| **MoBlend_SRE** (this repo) | Sentinel SRE + `ndx.moblend` kit; agent skills; Kit UI | M5 |
| **sentinel** (sibling `../sentinel`) | Harness binary (`sndev.exe`) — orchestration runtime | — |
| **MoBlend_Studio** (sibling `../MoBlend_Studio`) | Headless engine, broker (`127.0.0.1:8000`), Wails Studio | M0–M4 (foundation); broker MCP evolves with M5 |
| **MoBlend_Lib** | Official template library (`lib.moblend.dev`) | M4 |
| **MoBlend_TemplateInspector** | Blender addon for template authors (raw bpy) | PRD 8 parallel |
| **MoBlend_OBS** | OBS browser dock | M6 |

**PRD:** [PRD 6 — Sentinel Kit UI](../MoBlend_Studio/specs/PRD%206%20-%20Sentinel%20Kit%20UI.md)  
**M5 spec (slices + prompts):** [specs/ndx.moblend.kit.md](specs/ndx.moblend.kit.md)  
**MoBlend roadmap:** [../MoBlend_Studio/ROADMAP.md](../MoBlend_Studio/ROADMAP.md) § M5

## What this SRE is

MoBlend_SRE is a **git-tracked Sentinel project** — not the Mo.Blend compute stack. The harness (`sndev.exe`) loads this folder, discovers kits, runs Lua flows, serves kit pages/forms, and exposes harness MCP tools for agents editing Kit source.

End users iterate on `.mo.blend` templates **through the Mo.Blend broker** (REST + viewport WebSocket + `moblend_*` MCP). This SRE implements the **agent garage**: flows, connectors, pages, and skills that orchestrate broker calls and scaffold Kit assets (Lua, YAML, JSON, Go templates, JS, CSS).

```
  AI agent (Cursor / Claude / Sentinel dashboard)
        |                              |
        | harness MCP (8180)           | Mo.Blend broker MCP/REST (8000)
        v                              v
  ../sentinel/sndev.exe          MoBlend_Studio engine+broker
        |                              |
        +-------- MoBlend_SRE ----------+
                 ndx.moblend kit
```

## Operator runbook

Before flow tests or telling the user M5b is done: [docs/OPERATOR-RUNBOOK.md](docs/OPERATOR-RUNBOOK.md). Run `scripts/verify-kit.ps1` after broker + harness are up.

**Typical failures:** broker not running (connector `connection refused`); harness REST without Bearer when `snprod` + `debug_mode: false`; MCP on wrong port (8180 busy → use `--mcp-listen 8280` and sync `.cursor/mcp.json`).

## Dev loop (Windows primary)

Build the dev harness once in the sentinel repo:

```powershell
cd ..\sentinel
.\build.ps1    # produces sndev.exe (debug_mode allowed)
```

Run this SRE (foreground or daemon):

```powershell
# Foreground — logs to console; Ctrl+C stops
..\sentinel\sndev.exe harness start -p ..\MoBlend_SRE --mcp

# Daemon — background harness (user shorthand: harness -d)
..\sentinel\sndev.exe harness start -d -p ..\MoBlend_SRE --mcp
```

Optional dashboard (second terminal):

```powershell
..\sentinel\sndev.exe dashboard start localhost:8080 --sre-location ..\MoBlend_SRE
# UI: http://localhost:9090
```

**Prerequisites for Mo.Blend integration:** headless Blender + broker running (from `MoBlend_Studio` — `scripts/dev.ps1` or Studio Suite Manager). Broker default: `http://127.0.0.1:8000`.

| Service | Default | Config |
|---------|---------|--------|
| Sentinel harness API | `http://127.0.0.1:8080` | `.sentinel/config.json` → `api.port` |
| Sentinel harness MCP | `http://127.0.0.1:8180` | API port + 100 unless `--mcp-listen` set |
| Mo.Blend broker | `http://127.0.0.1:8000` | `%USERPROFILE%\.moblend\config.json` |
| Viewport WebSocket | `ws://127.0.0.1:8000/api/v1/viewport/stream` | PRD 3 §3.2 |

**Sentinel docs (read before editing kits):** [../sentinel/docs/README.md](../sentinel/docs/README.md) — especially [Kit Development](../sentinel/docs/05-KIT-DEVELOPMENT.md), [MCP Agent Integration](../sentinel/docs/18-MCP-AGENT-INTEGRATION.md), [Lua API](../sentinel/docs/02-LUA-API.md).

## Layout (target)

```
MoBlend_SRE/
├── AGENTS.md                 # this file
├── README.md
├── sentinel.yaml             # project identity (git-tracked)
├── sentinel.yaml.md          # skill twin
├── specs/
│   └── ndx.moblend.kit.md    # M5 parent spec + slice prompts
├── .sentinel/                # gitignored — harness state
│   ├── config.json
│   ├── state.db
│   └── vault.db
├── .claude/skills/           # agent skills (M5c)
│   └── moblend-*/SKILL.md
└── ndx.moblend/              # kit (M5a+)
    ├── kit.yaml
    ├── cn/                   # Mo.Blend broker HTTP/MCP adapters
    ├── md/                   # manifest/catalog helpers
    ├── fl/                   # orchestration flows
    ├── ui/                   # React + Vite source (Studio design parity, M5d)
    ├── pg/ tp/ pb/app/       # harness serves built SPA from pb/app/
    └── fm/                   # optional operator forms
```

Kit discovery requires directory name `ndx.moblend` with a `kit.yaml` at its root ([Sentinel kit rules](../sentinel/docs/05-KIT-DEVELOPMENT.md)).

## Architecture rules (do not violate)

1. **Two MCP planes:** Harness MCP edits **this SRE** (scaffold kits, run flows, read source). Mo.Blend broker MCP/REST mutates **`.mo.blend` projects** (`moblend_list_templates`, `moblend_inspect_template`, `moblend_apply_parameters`, `moblend_render_preview`). Never conflate them in one skill without labeling which server is targeted.

2. **Headless manifest-only compute:** End-user template mutation goes through broker-validated manifest parameters — not arbitrary `bpy` from Kit flows. Do **not** port “open Blender UI + socket addon” MCP stacks ([Blender Lab MCP](https://www.blender.org/lab/mcp-server/), [blender-mcp](https://github.com/ahujasid/blender-mcp), etc.) wholesale; they conflict with [PRD 1–2](../MoBlend_Studio/specs/PRD%201%20-%20Blender%20Headless%20Base%20Compute.md). Raw scene-graph authoring belongs in **MoBlend_TemplateInspector** (PRD 8).

3. **Viewport = binary WebSocket:** Canvas preview uses `WS /api/v1/viewport/stream` (JPEG/WebP frames). Do not stream frames over SSE or base64 MCP tool results for the live canvas ([PRD 6 §2.2](../MoBlend_Studio/specs/PRD%206%20-%20Sentinel%20Kit%20UI.md)).

4. **Studio UI parity:** The GUI kit uses **React + TypeScript** cherry-picked from `MoBlend_Studio/desktop/frontend/` (tokens, `useViewportStream`, manifest form, gallery cards). See [specs/ndx.moblend.kit.md §4](specs/ndx.moblend.kit.md#4-frontend-design--studio-parity). No parallel vanilla JS theme.

5. **Secrets in vault:** Broker bearer tokens and OBS credentials use `ctx.secret()` / `sentinel secret set` — never commit to git.

6. **Skill twins:** Every new `.lua`, `.yaml`, `.gohtml`, `.js` file gets a paired `.md` skill twin per [Sentinel kit conventions](../sentinel/docs/05-KIT-DEVELOPMENT.md#skill-twins).

7. **Progress log:** Meaningful slice completion appends to `.progress/` as `M005a.*.md`, etc. (see [.progress/AGENTS.md](.progress/AGENTS.md) and [.progress/README.md](.progress/README.md)).

## Agent skills ownership

| Skill domain | Lives here | Notes |
|--------------|------------|-------|
| Kit authoring (Lua, pages, flows) | `MoBlend_SRE/.claude/skills/` | Garage workflows for agents parked in this SRE |
| Broker API/MCP usage patterns | `MoBlend_SRE` skills + `ndx.moblend/cn/` | Thin adapters; authoritative tool defs stay in `MoBlend_Studio/engine/` |
| Harness MCP (scaffold, flow_run) | Document in skills; server is `../sentinel` | See [MCP Agent Integration](../sentinel/docs/18-MCP-AGENT-INTEGRATION.md) |
| Blender bpy scene editing | **Not here** | `MoBlend_TemplateInspector` only |

## Milestone order (M5 slices)

Build per [specs/ndx.moblend.kit.md](specs/ndx.moblend.kit.md):

**M5a** → **M5b** → **M5c** → **M5d** → **M5e**

Cross-repo broker gaps (e.g. wiring `moblend_list_templates` if stubbed) are tracked in `MoBlend_Studio` — not blockers for M5a/M5c scaffolding.

**Post-M5 — Studio iframe:** Mo.Blend Studio will add `/sentinel` as a thin Wails route (iframe to `sentinelKitUrl` from Suite Manager). Sanity-check harness + kit before showing the nav button. Kit stays here; no duplicate React app in `desktop/frontend/`. See [spec §10](specs/ndx.moblend.kit.md#10-future--moblend-studio-iframe-embed-post-m5).

## Where to look

| Task | Read first |
|------|------------|
| Slice prompts | [specs/ndx.moblend.kit.md](specs/ndx.moblend.kit.md) |
| Sentinel kit anatomy | [../sentinel/docs/05-KIT-DEVELOPMENT.md](../sentinel/docs/05-KIT-DEVELOPMENT.md) |
| Harness MCP tools | [../sentinel/docs/18-MCP-AGENT-INTEGRATION.md](../sentinel/docs/18-MCP-AGENT-INTEGRATION.md) |
| Mo.Blend API contract | [../MoBlend_Studio/specs/Mo.Blend API & Function Spec.md](../MoBlend_Studio/specs/Mo.Blend%20API%20&%20Function%20Spec.md) |
| Viewport wire format | [../MoBlend_Studio/specs/PRD 3 §3.2](../MoBlend_Studio/specs/PRD%203%20-%20Broker%20(MCP%20%26%20API%20Server).md) |
| Manifest schema | [../MoBlend_Studio/specs/manifest.schema.json](../MoBlend_Studio/specs/manifest.schema.json) |

## Commits

Only when the user asks. Do not commit `.sentinel/` databases, vault contents, or broker tokens.