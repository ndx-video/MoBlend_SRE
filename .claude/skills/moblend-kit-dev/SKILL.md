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

- [ndx.moblend/AGENTS.md](../../../ndx.moblend/AGENTS.md) — scoped kit rules
- [specs/ndx.moblend.kit.md](../../../specs/ndx.moblend.kit.md) — M5 slices, Studio parity §4
- [ndx.moblend/README.md](../../../ndx.moblend/README.md) — vault secrets, flow IDs
- [sentinel/docs/05-KIT-DEVELOPMENT.md](../../../../sentinel/docs/05-KIT-DEVELOPMENT.md)
- [sentinel/.claude/skills/sre-lua/SKILL.md](../../../../sentinel/.claude/skills/sre-lua/SKILL.md) — flow hooks

## Scaffold workflow (harness MCP)

1. `scaffold_create` — type `flow`, `connector`, or `module` under `ndx.moblend`
2. `kit_reload` or `harness_reload_sre`
3. `flow_run` with flow ID `ndx-moblend:{name}`
4. `source_read` to verify; add skill twin `.md`

## Flow skeleton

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

## React UI cherry-pick map

| Studio source | Kit destination |
|---------------|-----------------|
| `theme/tokens.css` | `ui/src/theme/tokens.css` |
| `tailwind.config.js`, `style.css` | `ui/` root |
| `broker/client.ts`, `config.ts`, `useViewportStream.ts` | `ui/src/broker/` (strip Wails imports) |
| Editor param patterns from `App.tsx` | `ui/src/components/ManifestForm.tsx` |
| `screen_home` gallery | `ui/src/components/TemplateGallery.tsx` |

## Validate

```powershell
..\sentinel\snprod.exe sre validate -p .
.\scripts\verify-kit.ps1
```