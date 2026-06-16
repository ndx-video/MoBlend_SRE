---
name: moblend-kit-dev
description: >
  Edit the ndx.moblend Sentinel kit in MoBlend_SRE: kit.yaml, Lua flows/connectors,
  pages, templates, React ui/ cherry-pick from MoBlend_Studio, skill twins, and
  sre validate. Use when scaffolding kit files, adding flows, building the M5d
  GUI, or working under ndx.moblend/.
---

# ndx.moblend Kit Development

## Read first

- [AGENTS.md](../../../AGENTS.md) — architecture rules (dual MCP, no bpy in flows)
- [specs/ndx.moblend.kit.md](../../../specs/ndx.moblend.kit.md) — layout, M5 slices, Studio parity §4
- [ndx.moblend/README.md](../../../ndx.moblend/README.md) — vault secrets, flow IDs
- [sentinel/docs/05-KIT-DEVELOPMENT.md](../../../../sentinel/docs/05-KIT-DEVELOPMENT.md)
- [sentinel/.claude/skills/sre-lua/SKILL.md](../../../../sentinel/.claude/skills/sre-lua/SKILL.md) — flow hooks

## Kit identity

| Field | Value |
|-------|-------|
| Directory | `ndx.moblend/` (required name) |
| Namespace / name | `ndx` / `moblend` in `kit.yaml` |
| Flow ID prefix | `ndx-moblend:{flow}` |
| Kit URL (M5d+) | `http://127.0.0.1:8080/kt/ndx/moblend/` |

## Directory map

```
ndx.moblend/
├── kit.yaml          # manifest — skill twin kit.yaml.md
├── cn/moblend.lua    # broker REST adapter (vault URL/token)
├── fl/*.lua          # orchestration flows
├── md/               # manifest helpers (M5e)
├── ui/               # React + Vite source (M5d) — cherry-pick from Studio
├── pg/workspace.yaml # harness page route
├── tp/shell.gohtml   # HTML shell for built SPA
└── pb/app/           # vite build output (base: /kt/ndx/moblend/pb/app/)
```

## Flow authoring rules

1. **Lifecycle hooks required:** `setup`, `main`, `cleanup`, `failed` on every flow.
2. **`require` inside `main()`** — top-level `require("cn/moblend")` breaks harness registration.
3. **Broker calls** go through `cn/moblend.lua` — not raw `sn.http` with hardcoded tokens.
4. **Secrets:** `ctx.secret("moblend_broker_url")`, `ctx.secret("moblend_broker_token")` via vault.
5. **Skill twin:** add `{file}.md` beside every new `.lua`, `.yaml`, `.gohtml`, `.js`.

Example flow skeleton:

```lua
function setup() end

function main(params)
  local moblend = require("cn/moblend")
  local resp = moblend.catalog()
  return { ok = resp.status == 200, templates = resp.json }
end

function cleanup() end
function failed() end
```

## Scaffold workflow (harness MCP)

1. `scaffold_create` — type `flow`, `connector`, or `module` under `ndx.moblend`
2. `kit_reload` or `harness_reload_sre`
3. `flow_run` with flow ID `ndx-moblend:{name}`
4. `source_read` to verify generated files; add skill twin `.md`

## React UI (M5d) — Studio cherry-pick

Copy from `MoBlend_Studio/desktop/frontend/src/` — **do not fork a new theme**:

| Studio source | Kit destination |
|---------------|-----------------|
| `theme/tokens.css` | `ui/src/theme/tokens.css` |
| `tailwind.config.js`, `style.css` | `ui/` root |
| `broker/client.ts`, `config.ts`, `useViewportStream.ts` | `ui/src/broker/` (strip Wails imports) |
| Editor param patterns from `App.tsx` | `ui/src/components/ManifestForm.tsx` |
| `screen_home` gallery | `ui/src/components/TemplateGallery.tsx` |

Build:

```powershell
cd ndx.moblend/ui
npm install
npm run build    # writes to ../pb/app/
```

Vite `base` must be `/kt/ndx/moblend/pb/app/`.

## Validate before claiming done

```powershell
# From MoBlend_SRE root — broker must be up
..\sentinel\snprod.exe sre validate -p .
.\scripts\verify-kit.ps1
```

## Forbidden

- Arbitrary `bpy` or Blender socket MCP in Kit flows
- Committing `.sentinel/` vault DB or bearer tokens
- New hex color palette — use Studio `tokens.css` only
- Vanilla JS/CSS main UI (M5d requires React)