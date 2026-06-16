# ndx.moblend Kit — M5 Specification

**Status:** Planned (sliced **M5a → M5e**)  
**Roadmap:** [MoBlend_Studio ROADMAP § M5](../../MoBlend_Studio/ROADMAP.md#m5--sentinel-sre-and-ndxmoblend-kit)  
**PRD:** [PRD 6 — Sentinel Kit UI](../../MoBlend_Studio/specs/PRD%206%20-%20Sentinel%20Kit%20UI.md)  
**Repo:** `MoBlend_SRE` (this SRE) · harness: `../sentinel/sndev.exe`

## 1. Objective

Deliver the **ndx.moblend** Sentinel kit: an agent garage where users park an LLM to author Kit code and drive Mo.Blend templates through natural language — matching PRD 6's chat-and-canvas workspace, hybrid networking (REST/MCP control plane + binary WebSocket viewport), manifest state sync, and JSON diff inspector.

**M5 is a GUI kit.** The user-facing surface is a **React + TypeScript** app that **reuses the same frontend design language as Mo.Blend Studio** (Wails). Cherry-pick components, tokens, broker hooks, and layout patterns from `MoBlend_Studio/desktop/frontend/` — do not invent a parallel visual system or ship vanilla JS/CSS in `pb/` for the main UI.

**This repo implements the Sentinel side.** The Mo.Blend broker and engine in `MoBlend_Studio` are prerequisites and may receive iterative MCP/REST fixes as Kit needs surface.

---

## 2. Dual-runtime architecture

```
┌─────────────────────────────────────────────────────────────────┐
│  Agent (Cursor, Claude, Sentinel dashboard operator)           │
└────────────┬───────────────────────────────┬────────────────────┘
             │ Harness MCP :8180              │ Mo.Blend MCP/REST :8000
             │ (edit SRE, scaffold, flows)    │ (moblend_* tools, viewport)
             v                                v
┌────────────────────────┐      ┌────────────────────────────────┐
│ ../sentinel/sndev.exe  │      │ MoBlend_Studio broker+engine   │
│ loads MoBlend_SRE      │      │ headless Blender               │
│  └─ ndx.moblend/ kit   │      │  └─ .mo.blend + manifest       │
└────────────────────────┘      └────────────────────────────────┘
             │                                ▲
             │  ndx.moblend cn/moblend.lua     │ HTTP + WS from kit pages/flows
             └────────────────────────────────┘
```

| Plane | Owner | Purpose |
|-------|-------|---------|
| **SRE / Kit** | `MoBlend_SRE` | UI shell, orchestration flows, broker adapters, agent skills |
| **Compute** | `MoBlend_Studio` | Manifest validation, parameter mutation, EEVEE render, viewport stream |
| **Harness MCP** | `../sentinel` | `source_read`, `scaffold_create`, `flow_run`, `kit_reload` |
| **Broker MCP** | `MoBlend_Studio/engine/` | `moblend_list_templates`, `moblend_inspect_template`, `moblend_apply_parameters`, `moblend_render_preview` |

**Reject for end-user flows:** interactive Blender socket MCP addons (Blender Lab MCP, blender-mcp, blender-ai-mcp) — useful as **pattern references** for tool-calling discipline only; they assume live `bpy` in a desktop session. Authoring-time bpy belongs in `MoBlend_TemplateInspector` (PRD 8).

---

## 3. Dev invocation

From `MoBlend_SRE` root (Windows):

```powershell
# Ensure sentinel dev binary exists
cd ..\sentinel; .\build.ps1

# Run SRE with MCP for agent editing (daemon)
..\sentinel\sndev.exe harness start -d -p ..\MoBlend_SRE --mcp

# Foreground + debug logging
..\sentinel\sndev.exe harness start -p ..\MoBlend_SRE --mcp --debug

# Health
curl http://127.0.0.1:8080/hl
```

Mo.Blend broker (separate terminal / Studio Suite Manager):

```powershell
cd ..\MoBlend_Studio
.\scripts\dev.ps1    # or start Studio and let Suite Manager spawn engine
curl http://127.0.0.1:8000/api/v1/manifest
```

Optional Cursor MCP (`.cursor/mcp.json` in this repo or global):

```json
{
  "mcpServers": {
    "sentinel-harness": {
      "url": "http://127.0.0.1:8180"
    }
  }
}
```

Dev harness uses `api.debug_mode: true` in `.sentinel/config.json` — no bearer token required locally. Production harnesses require auth per [Sentinel MCP docs](../../sentinel/docs/18-MCP-AGENT-INTEGRATION.md).

---

## 4. Frontend design — Studio parity

The ndx.moblend kit UI must look and feel like **Mo.Blend Studio** — same dark tiered surfaces, indigo-violet accents, typography, spacing, and control styling. Implementation follows the same rules as [PRD 4 §11 — Stitch → React](../../MoBlend_Studio/specs/PRD%204%20-%20Studio%20(Wails%20Desktop%20UI).md#11-stitch--react-integration-guide-ai-agents) and [specs/stitch/README.md](../../MoBlend_Studio/specs/stitch/README.md).

### 4.1 Cherry-pick from Studio (do not fork semantics)

| Studio source (`MoBlend_Studio/desktop/frontend/src/`) | Kit use (`ndx.moblend/ui/src/`) | Notes |
|--------------------------------------------------------|----------------------------------|-------|
| `theme/tokens.css` | Copy verbatim (or symlink policy in README) | Single token file — no new hex palette |
| `tailwind.config.js` + `style.css` | Copy theme `extend.colors` and `@tailwind` setup | Match Studio Tailwind tokens |
| `broker/client.ts` | Copy; **remove Wails imports** | Direct `fetch` to `127.0.0.1:8000` only |
| `broker/config.ts` | Copy | `getBrokerBaseURL()` → env or `localStorage` override |
| `broker/useViewportStream.ts` | Copy verbatim | Same WS wire protocol as Studio |
| `layout/StatusBar.tsx`, `StatusContext.tsx` | Optional slim variant | Broker health chip in kit chrome |
| Editor param rendering in `App.tsx` (`screen_edit` logic) | Extract to `components/ManifestForm.tsx` | Sliders, color, text fields per manifest types |
| `components/AssetParamRow.tsx` | Copy if asset params in scope | Skip if M5d MVP is scalars only |
| `screen_home` gallery card layout | `components/TemplateGallery.tsx` | `GET /api/v1/templates` picker |
| `specs/stitch/screen_edit/screen.png` | Visual QA reference | Chat column is **additional** — canvas + params match edit screen |

**Do not copy:** `wailsjs/`, Go binding helpers (`useGoBindings`, `PickMoBlendFile`, `InstallTemplate`), full Studio `AppShell` nav rail (Home/Projects/Assets/Export/Settings). Sentinel kit chrome is **chat + canvas + inspector** per PRD 6, not the seven-route Studio shell.

### 4.2 Sentinel kit layout (PRD 6)

Compose a **single-page React app** served by the harness at `/kt/ndx/moblend/`:

```
┌──────────────────────────────────────────────────────────────┐
│  Header — Mo.Blend Sentinel (Studio surface-container-low)   │
├──────────────────┬─────────────────────┬─────────────────────┤
│  Chat / agent    │  Viewport canvas    │  Manifest params    │
│  (PRD 6 §3)      │  (screen_edit)      │  (screen_edit)      │
│                  │                     │  + diff inspector   │
│                  │                     │    (M5e, PRD 6 §3.3)│
├──────────────────┴─────────────────────┴─────────────────────┤
│  StatusBar — broker link, fps, template name (Studio style)  │
└──────────────────────────────────────────────────────────────┘
```

Use **Lucide React** icons (same as Studio). Typography: Inter + JetBrains Mono from `tokens.css`.

### 4.3 Build & serve inside the kit

| Layer | Location | Role |
|-------|----------|------|
| **Source** | `ndx.moblend/ui/` | Vite + React 18 + TypeScript + Tailwind (match Studio `package.json` majors) |
| **Build output** | `ndx.moblend/pb/app/` | `vite build` with `base: '/kt/ndx/moblend/pb/app/'` |
| **Harness shell** | `tp/shell.gohtml` | Minimal HTML: `<div id="root">`, script/link tags to built assets in `pb/app/assets/` |
| **Page route** | `pg/workspace.yaml` | `path: /`, `template: shell.gohtml`, `public: true` |

**Dev workflow:**

```powershell
cd ndx.moblend/ui
npm install
npm run dev          # local Vite with broker CORS; proxy optional
npm run build        # writes to ../pb/app — commit dist for harness-only deploys OR document build-before-start
```

Kit `README.md` must state whether `pb/app/` is git-tracked or built in CI. Prefer **committing production builds** initially so `sndev.exe harness start` works without Node on operator machines.

### 4.4 Data wiring (same as Studio)

| Concern | Path | Studio equivalent |
|---------|------|-------------------|
| Catalog | `GET /api/v1/templates` | Home gallery |
| Load project | `POST /api/v1/project/load` | After gallery install / pick |
| Manifest | `GET /api/v1/manifest` | Editor load |
| Parameters | `PATCH /api/v1/parameters` | Manifest form |
| Viewport | `WS /api/v1/viewport/stream` | `useViewportStream` |

No Go/Wails layer — browser calls broker directly ([PRD 4 §10](../../MoBlend_Studio/specs/PRD%204%20-%20Studio%20(Wails%20Desktop%20UI).md#10-frontend-architecture-react) data-plane rule).

### 4.5 CORS

If the kit origin (`http://127.0.0.1:8080`) is blocked by broker CORS, add `http://127.0.0.1:8080` and harness dashboard origins to the broker allowlist in `MoBlend_Studio/engine/` (minimal patch; document in kit README).

---

## 5. Target kit layout (`ndx.moblend/`)

```
ndx.moblend/
├── kit.yaml
├── kit.yaml.md
├── README.md
├── cn/
│   ├── moblend.lua              # REST client (GET/PATCH/POST broker)
│   └── moblend.lua.md
├── md/
│   ├── manifest.lua             # manifest diff/summary helpers
│   └── manifest.lua.md
├── fl/
│   ├── list-templates.lua
│   ├── load-and-inspect.lua
│   ├── apply-parameters.lua
│   └── chat-orchestrator.lua    # optional: server-side tool loop helper
├── ui/                          # React app source (M5d) — Studio design parity
│   ├── package.json
│   ├── vite.config.ts
│   ├── tailwind.config.js
│   ├── index.html
│   └── src/
│       ├── main.tsx
│       ├── App.tsx
│       ├── theme/tokens.css     # from Studio
│       ├── broker/              # cherry-picked client + useViewportStream
│       ├── components/          # ManifestForm, TemplateGallery, ChatPanel, ParamDiff
│       └── layout/              # SentinelWorkspace, StatusBar
├── pg/
│   └── workspace.yaml           # mounts React shell
├── tp/
│   ├── shell.gohtml             # thin mount + asset tags
│   └── shell.gohtml.md
├── pb/
│   └── app/                     # vite build output (git-tracked or CI-built)
│       ├── index.html
│       └── assets/
└── dd/
    └── schema.yaml              # optional: session state (active template_id, manifest snapshot)
```

**Kit URL base:** `/kt/ndx/moblend/` (Sentinel kit routing).

---

## 6. Slice sequence

Run **in order**. Progress tokens: slice entries in `MoBlend_SRE/.progress/` (`M005a` … `M005e`); parent milestone summary in `MoBlend_Studio/.progress/` when M5 completes.

| Slice | Focus | Repo | Unblocks |
|-------|-------|------|----------|
| **M5a** | SRE bootstrap + `ndx.moblend` kit scaffold | `MoBlend_SRE` | Harness discovers kit; dev loop documented |
| **M5b** | Mo.Blend broker connector + core flows | `MoBlend_SRE` | Lua can list/inspect/apply against live broker |
| **M5c** | Agent skills pack + Blender MCP research | `MoBlend_SRE` | Agents have SKILL.md playbooks; adapt/reject doc |
| **M5d** | React GUI kit (Studio design parity) | `MoBlend_SRE/ndx.moblend/ui/` | PRD 6 chat + canvas + params; cherry-picked Studio frontend |
| **M5e** | State sync + JSON diff inspector | `MoBlend_SRE` | PRD 6 §2.3, §3.3 done-when |

**Monorepo companions (parallel, not slice-gated):**

| Item | Repo | Notes |
|------|------|-------|
| `moblend_*` MCP tool implementations | `MoBlend_Studio/engine/` | Wire if stubbed post-M4 |
| CORS for kit page origin | `MoBlend_Studio/engine/` | Allow `http://127.0.0.1:8080` kit routes if browser calls broker directly |
| Export / OBS handoff | M6 `MoBlend_OBS` | Out of M5 scope |

---

## 7. M5 done-when (full milestone)

From MoBlend_Studio ROADMAP:

- [ ] MCP tool loop: list → inspect → apply → preview (broker)
- [ ] Chat history + current manifest state in sync; delta `PATCH` works
- [ ] JSON diff inspector shows parameter changes per assistant turn
- [ ] React UI at `/kt/ndx/moblend/` matches Studio tokens and `screen_edit` viewport/param patterns (visual QA against stitch PNG)
- [ ] SRE garage scaffolds/edits ndx.moblend Kit modules against local broker
- [ ] Agent skills investigation documented; initial `.claude/skills/` shipped

---

# M5a — SRE Bootstrap & Kit Scaffold

**Status:** Planned  
**Parent:** this document §5

## Objective

Validate the Sentinel dev loop for this repo and create the minimal `ndx.moblend` kit skeleton the harness can discover, reload, and expose via `/hl/kt`.

## Done when

- [ ] `ndx.moblend/kit.yaml` exists with namespace `ndx`, name `moblend`
- [ ] `sentinel.yaml` documents project identity and `hotreload: true`
- [ ] `..\sentinel\sndev.exe harness start -d -p ..\MoBlend_SRE --mcp` succeeds; `GET /hl` healthy
- [ ] `..\sentinel\sndev.exe sre validate -p ..\MoBlend_SRE` passes
- [ ] `GET /hl/kt` lists `ndx.moblend`
- [ ] `AGENTS.md` + this spec committed; progress file `MoBlend_Studio/.progress/M005a.001.sre-kit-scaffold.md`

## One-shot implementation prompt

### PROMPT START

Implement **M5a — SRE Bootstrap & Kit Scaffold** in `../MoBlend_SRE` per [specs/ndx.moblend.kit.md](ndx.moblend.kit.md) § M5a.

**Read first:**

- [MoBlend_SRE/AGENTS.md](../AGENTS.md)
- [../sentinel/docs/00-GETTING-STARTED.md](../../sentinel/docs/00-GETTING-STARTED.md)
- [../sentinel/docs/05-KIT-DEVELOPMENT.md](../../sentinel/docs/05-KIT-DEVELOPMENT.md) — kit naming, `kit.yaml`, directory layout
- [../sentinel/docs/18-MCP-AGENT-INTEGRATION.md](../../sentinel/docs/18-MCP-AGENT-INTEGRATION.md)

**Constraints:**

- Work only in `MoBlend_SRE/` unless appending a progress entry to `MoBlend_Studio/.progress/`
- Kit directory **must** be `ndx.moblend/` (not `clients/sentinel/`)
- Do not add starter kits from marketplace; keep scaffold minimal
- Enrich `sentinel.yaml.md` skill twin with dev-loop commands

**Steps:**

1. Build `../sentinel/sndev.exe` if missing (`.\build.ps1` in sentinel repo).
2. Create `ndx.moblend/kit.yaml` (name, version, description, `public: true` for dev UI).
3. Create placeholder subdirs: `fl/`, `cn/`, `md/`, `pg/`, `tp/`, `pb/`, `dd/`.
4. Add `ndx.moblend/fl/health.lua` — `main()` calls `sn.http.get("http://127.0.0.1:8000/api/v1/manifest")` and returns `{ broker_ok = status == 200 }` (graceful failure if broker down).
5. Add skill twins for `kit.yaml`, `health.lua`.
6. Update root `README.md` with copy-paste dev commands (harness start -d, dashboard optional, broker prerequisite).
7. Run: `sndev.exe harness start -p ../MoBlend_SRE --mcp` (foreground test), `curl http://127.0.0.1:8080/hl`, `sndev.exe sre validate -p ../MoBlend_SRE`.
8. Append progress file to `MoBlend_Studio/.progress/M005a.001.sre-kit-scaffold.md`.

**Deliverables:** kit skeleton, health flow, README, validated harness discovery.

### PROMPT END

---

# M5b — Mo.Blend Broker Connector & Core Flows

**Status:** Planned  
**Depends on:** M5a  
**Parent:** this document §5

## Objective

Implement the `ndx.moblend` connector and flows that wrap the Mo.Blend broker REST API so Sentinel flows (and later the canvas UI) can drive template operations without duplicating HTTP logic.

## API surface (broker)

Authoritative contract: [Mo.Blend API & Function Spec](../../MoBlend_Studio/specs/Mo.Blend%20API%20&%20Function%20Spec.md)

| Operation | HTTP | Notes |
|-----------|------|-------|
| List catalog | `GET /api/v1/templates` | Cached library index (M4b) |
| Load project | `POST /api/v1/project/load` | Body: `{ "path": "absolute .mo.blend" }` |
| Read manifest | `GET /api/v1/manifest` | Current project manifest |
| Apply params | `PATCH /api/v1/parameters` | Delta object; validated types |
| Export job | `POST /api/v1/render/export` | Out of M5d MVP unless needed for preview |
| Viewport | `WS /api/v1/viewport/stream` | Browser/JS only — not from Lua |

MCP equivalents (`moblend_list_templates`, etc.) are for **external LLM clients** talking directly to the broker. Kit flows use REST via `sn.http` unless you add a thin MCP-over-HTTP bridge flow for experiments.

## Done when

- [ ] `cn/moblend.lua` exposes `get`, `post`, `patch` with base URL from secret `moblend_broker_url` (default `http://127.0.0.1:8000`) and optional `moblend_broker_token` header
- [ ] Flows: `list-templates`, `load-and-inspect`, `apply-parameters` registered and manually runnable via `POST /fl/ndx-moblend:{name}/run`
- [ ] `_test.lua` for connector URL building (mock or skip-if-no-broker)
- [ ] Skill twins for connector + flows
- [ ] Progress: `M005b.001.broker-connector.md`

## One-shot implementation prompt

### PROMPT START

Implement **M5b — Mo.Blend Broker Connector & Core Flows** in `../MoBlend_SRE/ndx.moblend/` per [specs/ndx.moblend.kit.md](ndx.moblend.kit.md) § M5b.

**Read first:**

- [Mo.Blend API & Function Spec](../../MoBlend_Studio/specs/Mo.Blend%20API%20&%20Function%20Spec.md) §2 REST
- [manifest.schema.json](../../MoBlend_Studio/specs/manifest.schema.json)
- [../sentinel/docs/02-LUA-API.md](../../sentinel/docs/02-LUA-API.md) — `sn.http`, `ctx.secret`, `sn.json`
- M5a deliverables (kit must already be discovered)

**Prerequisites:** Mo.Blend broker running at `127.0.0.1:8000` with a loadable template (installed from M4 gallery or test fixture).

**Implement:**

1. **`cn/moblend.lua`** connector:
   - Resolve base URL: `ctx.secret("moblend_broker_url")` or default `http://127.0.0.1:8000`
   - Attach `Authorization: Bearer …` when `moblend_broker_token` secret set
   - Methods: `catalog()`, `manifest()`, `load_project(path)`, `apply_parameters(delta)`, `health()`
   - Return `{ status, body, json }` with parsed JSON on success

2. **`fl/list-templates.lua`** — call `catalog()`, return template id list + metadata subset

3. **`fl/load-and-inspect.lua`** — `main(params)` expects `path`; `load_project` then `manifest()`; return manifest summary (param names/types only, not full node graph)

4. **`fl/apply-parameters.lua`** — `main(params)` expects `delta` table; `apply_parameters`; return `{ ok, applied_keys }`

5. **Vault setup docs** in `ndx.moblend/README.md` for `sentinel secret set moblend_broker_url http://127.0.0.1:8000`

6. **Tests:** `cn/moblend_test.lua` with at least URL/header construction tests

7. Skill twins for all new files

**Verify:**

```powershell
..\sentinel\sndev.exe harness start -p ..\MoBlend_SRE --mcp
curl -X POST http://127.0.0.1:8080/fl/ndx-moblend:list-templates/run -H "Content-Type: application/json" -d "{}"
```

With broker up and template loaded, `apply-parameters` round-trips a safe scalar param.

**Do not:** call bpy, parse `.mo.blend` binaries, or embed Blender Python in the kit.

Append `MoBlend_Studio/.progress/M005b.001.broker-connector.md`.

### PROMPT END

---

# M5c — Agent Skills Pack & Blender MCP Research

**Status:** Planned  
**Depends on:** M5a (M5b recommended for live examples)  
**Parent:** this document §5

## Objective

Ship agent skills so coding agents “parked” in this SRE know how to edit Kit code, invoke harness MCP, call the Mo.Blend broker, and avoid anti-patterns from generic Blender MCP repos.

## Research inputs (annotated — verify against our stack)

| Source | URL | Mo.Blend stance |
|--------|-----|-----------------|
| Blender Lab MCP | https://www.blender.org/lab/mcp-server/ | **Reference** — official MCP shape; adapt tool schema discipline, not socket addon |
| blender-ai-mcp | https://github.com/PatrykIti/blender-ai-mcp | **Reference** — macro-tools + verification; map to manifest param assertions |
| blender-mcp (ahujasid) | https://github.com/ahujasid/blender-mcp | **Reject for runtime** — desktop Blender + addon; Poly Haven tools out of scope for M5 |
| BlenderLM | https://github.com/victordibia/blenderlm | **Reference** — FastAPI bridge pattern resembles our broker; do not duplicate broker in SRE |
| LLM-Blender-Agent | https://github.com/saofund/LLM-Blender-Agent | **Out of scope** — generative 3D asset pipelines |

**Deliverable doc:** `specs/blender-mcp-research.md` (create in M5c) with adapt/reject table and mapping to `moblend_*` tools.

## Skills to create (`.claude/skills/`)

| Skill path | Triggers / purpose |
|------------|-------------------|
| `moblend-kit-dev/SKILL.md` | Editing `ndx.moblend` kit; React `ui/` + Studio cherry-pick rules; `sre validate`; skill twins |
| `moblend-broker-tools/SKILL.md` | Broker REST + MCP tool loop; manifest deltas; viewport WS pointer |
| `sentinel-harness-mcp/SKILL.md` | `sndev.exe harness start --mcp`; harness MCP tool catalog; scaffold_create workflow |
| `moblend-blender-skills-research/SKILL.md` | Points to research doc; when to use Template Inspector vs broker |

## Done when

- [ ] Four skills above committed under `MoBlend_SRE/.claude/skills/`
- [ ] `specs/blender-mcp-research.md` with adapt/reject/mapping sections
- [ ] `CLAUDE.md` at SRE root (short pointer to AGENTS.md + skills) if not present
- [ ] Progress: `M005c.001.agent-skills.md`

## One-shot implementation prompt

### PROMPT START

Implement **M5c — Agent Skills Pack & Blender MCP Research** in `../MoBlend_SRE` per [specs/ndx.moblend.kit.md](ndx.moblend.kit.md) § M5c.

**Read first:**

- [MoBlend_SRE/AGENTS.md](../AGENTS.md) — skills ownership rules
- [../../MoBlend_Studio/ROADMAP.md](../../MoBlend_Studio/ROADMAP.md) § M5 agent skills investigation
- [../../MoBlend_Studio/specs/PRD 3](../../MoBlend_Studio/specs/PRD%203%20-%20Broker%20(MCP%20%26%20API%20Server).md) — MCP agent plane
- [../sentinel/docs/18-MCP-AGENT-INTEGRATION.md](../../sentinel/docs/18-MCP-AGENT-INTEGRATION.md)
- Research URLs in § M5c table (skim READMEs only — do not import their code)

**Write `specs/blender-mcp-research.md`:**

1. Executive summary: why headless manifest-only compute changes the skill landscape
2. Per-repo subsection: what they do, security model, fit for Mo.Blend
3. **Adapt** list: tool-calling patterns, verification after `moblend_apply_parameters`, SKILL.md structure
4. **Reject** list: socket addons, arbitrary `bpy.ops`, scene mesh editing for end users
5. **Mapping table:** external MCP tool concept → `moblend_*` or broker REST endpoint
6. Explicit owner: Template Inspector (PRD 8) for author-time bpy skills

**Write skills** (concise, procedural, with real paths and commands):

- `moblend-kit-dev` — scaffold kit files, React `ui/` Vite app, Studio token cherry-pick, `npm run build` → `pb/app/`, kit URL `/kt/ndx/moblend/`
- `moblend-broker-tools` — document full tool loop from PRD 6 §3.1–3.2; example JSON deltas; WS viewport note
- `sentinel-harness-mcp` — Cursor `mcp.json` example; `scaffold_create` + `kit_reload` sequence
- `moblend-blender-skills-research` — link research doc; decision tree: broker vs inspector vs harness MCP

**Add `CLAUDE.md`** at repo root (~30 lines) pointing to AGENTS.md and skills.

**Do not** copy GPL/LGPL addon code from research repos into this SRE.

Append `MoBlend_Studio/.progress/M005c.001.agent-skills.md`.

### PROMPT END

---

# M5d — React GUI Kit (Studio design parity)

**Status:** Planned  
**Depends on:** M5b  
**Parent:** this document §6

## Objective

Implement PRD 6's user-facing **GUI kit** as a **React + TypeScript** SPA inside `ndx.moblend/ui/`, visually aligned with **Mo.Blend Studio** (Wails). Cherry-pick broker hooks, tokens, viewport canvas, manifest controls, and gallery patterns from `MoBlend_Studio/desktop/frontend/` — implement only what Sentinel needs (§4).

## UI architecture

- **Framework:** React 18 + Vite + Tailwind + TypeScript (match Studio `desktop/frontend/package.json` dependency majors)
- **Design source of truth:** `MoBlend_Studio/desktop/frontend/src/theme/tokens.css`, `specs/stitch/screen_edit/` (viewport + params), `screen_home/` (template cards)
- **Layout:** Three-column workspace (§4.2) — chat | viewport | manifest panel — on Studio surfaces, not a separate CSS theme
- **Canvas:** Reuse `useViewportStream.ts` unchanged; binary WebSocket per PRD 3 §3.2
- **Broker:** Reuse `broker/client.ts` with Wails code paths removed; direct HTTP/WS to `127.0.0.1:8000`
- **Chat MVP:** `ChatPanel` with message list + composer styled like Studio panels; tool-status toasts; note that full LLM loop may run via external MCP client — UI must still show agent turn summaries and applied parameter deltas (M5e)

## Done when

- [ ] `ndx.moblend/ui/` Vite project builds to `ndx.moblend/pb/app/` with correct `base` path
- [ ] `pg/workspace.yaml` + `tp/shell.gohtml` serve the built app at `/kt/ndx/moblend/`
- [ ] UI uses Studio `tokens.css` / Tailwind theme — no one-off color palette
- [ ] Template gallery (`GET /api/v1/templates`) + load project + live viewport + manifest form (`PATCH /api/v1/parameters`) work end-to-end
- [ ] Side-by-side visual check: kit viewport/param column resembles `specs/stitch/screen_edit/screen.png`
- [ ] `ndx.moblend/ui/README.md` documents cherry-pick map and `npm run build` before harness
- [ ] Skill twins for `shell.gohtml`, `workspace.yaml`, key React entry files
- [ ] Progress: `M005d.001.react-gui-kit.md` in this repo's `.progress/`

## One-shot implementation prompt

### PROMPT START

Implement **M5d — React GUI Kit (Studio design parity)** in `../MoBlend_SRE/ndx.moblend/` per [specs/ndx.moblend.kit.md](ndx.moblend.kit.md) §4 and § M5d, [PRD 6](../../MoBlend_Studio/specs/PRD%206%20-%20Sentinel%20Kit%20UI.md), and [PRD 4 §11](../../MoBlend_Studio/specs/PRD%204%20-%20Studio%20(Wails%20Desktop%20UI).md#11-stitch--react-integration-guide-ai-agents).

**Read first (Studio frontend — cherry-pick, do not submodule entire Wails app):**

- `MoBlend_Studio/desktop/frontend/src/theme/tokens.css`
- `MoBlend_Studio/desktop/frontend/tailwind.config.js`, `src/style.css`
- `MoBlend_Studio/desktop/frontend/src/broker/client.ts`, `config.ts`, `useViewportStream.ts`
- `MoBlend_Studio/desktop/frontend/src/App.tsx` — editor route: manifest form, viewport, slots (extract patterns, not monolithic App)
- `MoBlend_Studio/desktop/frontend/src/layout/AppShell.tsx`, `StatusBar.tsx` — **reference only**; build `SentinelWorkspace` instead of full Studio nav rail
- `MoBlend_Studio/specs/stitch/screen_edit/DESIGN.md`, `screen.png`, `screen_home/screen.png`
- [../sentinel/docs/05-KIT-DEVELOPMENT.md](../../sentinel/docs/05-KIT-DEVELOPMENT.md) — `pg/`, `tp/`, `pb/` serving
- [PRD 3 §3.2](../../MoBlend_Studio/specs/PRD%203%20-%20Broker%20(MCP%20%26%20API%20Server).md) — viewport wire format

**Constraints:**

- **React required** — no vanilla `canvas.js` / hand-rolled CSS for the main UI
- Copy Studio tokens and Tailwind config; **forbidden:** new hex palette, CDN Tailwind from stitch `code.html`, Material Symbols (use **lucide-react** like Studio)
- **No Wails** — delete `wailsjs` imports; template install path uses broker `POST /project/load` with absolute path from catalog or manual path input for MVP
- Browser calls broker directly; fix CORS in `MoBlend_Studio/engine/` if `http://127.0.0.1:8080` kit origin is blocked
- `vite.config.ts` → `base: '/kt/ndx/moblend/pb/app/'`, `build.outDir: '../pb/app'`
- Commit `pb/app/` build output OR document mandatory `npm run build` in kit README (pick one and stick to it)

**Scaffold `ndx.moblend/ui/`:**

1. `package.json` — react, react-dom, lucide-react, tailwind, vite, typescript (align Studio versions)
2. `src/theme/tokens.css` — copy from Studio
3. `src/broker/` — cherry-pick client + viewport hook (broker-only)
4. `src/components/TemplateGallery.tsx` — from `screen_home` card layout + `getTemplates()`
5. `src/components/ViewportPanel.tsx` — canvas + `useViewportStream` + fps overlay (from editor)
6. `src/components/ManifestForm.tsx` — param controls from Studio editor (scalar types first)
7. `src/components/ChatPanel.tsx` — PRD 6 chat column (Studio panel chrome)
8. `src/layout/SentinelWorkspace.tsx` — three-column layout §4.2
9. `src/App.tsx` — wire gallery → load → manifest + viewport + chat stub

**Harness integration:**

1. `pg/workspace.yaml` — `path: /`, `template: shell.gohtml`, `title: Mo.Blend Sentinel`
2. `tp/shell.gohtml` — `<div id="root"></div>` + hashed asset links from Vite manifest (or predictable `assets/index.js` for MVP)
3. `kit.yaml` — `public: true` for dev
4. Run `npm run build` in `ui/`; `sndev.exe harness reload` or restart

**Verify:**

- Harness + broker running
- Open `http://127.0.0.1:8080/kt/ndx/moblend/`
- Pick template, load, see viewport frames, edit a manifest field, preview updates
- Compare screenshot to `MoBlend_Studio/specs/stitch/screen_edit/screen.png` (viewport + right param column)

Append `MoBlend_SRE/.progress/M005d.001.react-gui-kit.md`.

### PROMPT END

---

# M5e — State Sync & JSON Diff Inspector

**Status:** Planned  
**Depends on:** M5d  
**Parent:** this document §6

## Objective

Close PRD 6 §2.3 and §3.3 in the **React UI**: maintain authoritative manifest state client-side, inject summaries into agent context, show per-turn JSON diffs in a Studio-styled inspector panel (collapsible, monospace values, `outline-variant` borders).

## Done when

- [ ] React state (`useManifestState` or context) holds `currentManifest` + `previousManifest` after each successful apply
- [ ] `components/ParamDiffPanel.tsx` lists changed keys with old → new values; styled with Studio tokens (`font-mono`, `surface-container-high`)
- [ ] Diff panel sits in manifest column (§4.2) or inline under chat turns — matches PRD 6 §3.3 "Under the Hood"
- [ ] Optional `dd/schema.yaml` + kit DB `session_state` for reload persistence (stretch)
- [ ] `moblend-broker-tools` skill updated with context-window truncation guidance
- [ ] Progress: `M005e.001.state-diff-inspector.md`
- [ ] MoBlend_Studio ROADMAP M5 can mark complete when all M5a–e done-when items satisfied

## One-shot implementation prompt

### PROMPT START

Implement **M5e — State Sync & JSON Diff Inspector** in `../MoBlend_SRE/ndx.moblend/ui/` per [specs/ndx.moblend.kit.md](ndx.moblend.kit.md) § M5e and [PRD 6 §2.3, §3.3](../../MoBlend_Studio/specs/PRD%206%20-%20Sentinel%20Kit%20UI.md).

**Read first:**

- PRD 6 state synchronization and "Under the Hood" inspector sections
- M5d React app (`SentinelWorkspace`, `ManifestForm`, `ChatPanel`) — extend only
- Studio `StatusBar` / panel collapse patterns for visual consistency

**Implement (React/TypeScript — not standalone `.js` in `pb/`):**

1. `src/util/manifestDiff.ts` — `diffManifests(prev, next) → ParamChange[]`
2. `src/components/ParamDiffPanel.tsx` — collapsible inspector; color-coded add/change/remove using Tailwind semantic tokens
3. `src/hooks/useManifestState.ts` — refresh via `GET /api/v1/manifest` after each `patchParameters`; expose `summarizeForAgent()` for token economy
4. Wire into `ManifestForm` and `ChatPanel` — show diff per agent/user apply turn
5. `md/manifest.lua` — `summarize_for_agent(manifest)` for server-side flows (optional parity)
6. Rebuild `ui/` → `pb/app/`; update skill twins

**Verify:** Two consecutive applies with different deltas produce correct diff; unchanged keys omitted; UI matches Studio density and typography.

Append `MoBlend_SRE/.progress/M005e.001.state-diff-inspector.md`. If all M5 slices complete, append `M005.001.m5-milestone-complete.md` and update `MoBlend_Studio/ROADMAP.md` M5 status.

### PROMPT END

---

## 8. Config & secrets reference

| Secret / config | Default | Purpose |
|-----------------|---------|---------|
| `moblend_broker_url` | `http://127.0.0.1:8000` | Broker REST base |
| `moblend_broker_token` | (empty) | Bearer when `--bind-public` |
| `api.port` in `.sentinel/config.json` | `8080` | Harness HTTP |
| Harness MCP | port `8180` | `harness start --mcp` |

## 9. Out of scope (M5)

- Custom LLM hosting / cloud inference
- OBS render-and-inject (M6 `MoBlend_OBS`)
- Full Sentinel marketplace kit publish
- Generative 3D (Hunyuan3D, Rodin, etc.)
- Replacing Mo.Blend Studio desktop app
- **Studio `/sentinel` iframe shell** — post-M5 monorepo work (see §10)

---

## 10. Future — Mo.Blend Studio iframe embed (post-M5)

After the kit GUI ships standalone at `/kt/ndx/moblend/`, **Mo.Blend Studio** will add an optional route that embeds it — not a second React port inside Wails.

| Concern | Owner | Notes |
|---------|-------|-------|
| Kit UI | `MoBlend_SRE` (this repo) | Already served by Sentinel harness |
| Studio shell | `MoBlend_Studio/desktop/` | `/sentinel` = full-area `<iframe src={sentinelKitUrl}>` |
| User config | Suite Manager → `config.json` | `sentinelKitUrl` e.g. `http://127.0.0.1:8080/kt/ndx/moblend/` |
| Sanity gate | Studio Go | Nav button hidden until checks pass |

**Sanity checks before Studio shows the Sentinel nav item:**

1. `sentinelKitUrl` non-empty (user configured in Suite Manager)
2. `GET {harnessOrigin}/hl` — harness healthy
3. `GET {harnessOrigin}/hl/kt` — lists `ndx.moblend`
4. Studio broker `GET /api/v1/health` — OK (shared engine with kit)
5. *(Stretch)* `GET`/`HEAD` `sentinelKitUrl` — page reachable

**Kit responsibilities for embed:**

- Keep kit page **embeddable** from Wails WebView (`http://wails.localhost` parent → loopback iframe). Avoid `X-Frame-Options: DENY` on kit routes; document any harness middleware that must allow framing.
- Kit already uses Studio design tokens — visual continuity inside the iframe is sufficient; no Studio-specific fork required for v1 embed.
- Deep-link: opening `/sentinel` in Studio and opening `/kt/ndx/moblend/` in a browser tab should show the same UI against the same broker.

**Spec refs:** [PRD 4 §4, §9, §13.3](../../MoBlend_Studio/specs/PRD%204%20-%20Studio%20(Wails%20Desktop%20UI).md) · [PRD 6 §5.4](../../MoBlend_Studio/specs/PRD%206%20-%20Sentinel%20Kit%20UI.md#54-moblend-studio-iframe-shell) · [ROADMAP M5 post-embed](../../MoBlend_Studio/ROADMAP.md#m5--sentinel-sre-and-ndxmoblend-kit)

**Progress token (when implemented):** `M005f` or `M3b`-style post-M5 slice in `MoBlend_Studio` — not part of M5a–e done-when.