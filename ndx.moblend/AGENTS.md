# ndx.moblend kit — scoped rules

Loads when editing files under `ndx.moblend/`. Architecture: [docs/ARCHITECTURE.md](../docs/ARCHITECTURE.md). M5 slices: [specs/ndx.moblend.kit.md](../specs/ndx.moblend.kit.md).

## Identity

| Field | Value |
|-------|-------|
| Directory | `ndx.moblend/` (required name) |
| Flow ID prefix | `ndx-moblend:{flow}` |
| Kit URL (M5d+) | `http://127.0.0.1:8080/kt/ndx/moblend/` |

Vault secrets and flow table: [README.md](README.md).

## Flow authoring

1. Lifecycle hooks on every flow: `setup`, `main`, `cleanup`, `failed`.
2. `require` inside `main()` — top-level `require("cn/moblend")` breaks harness registration.
3. Broker calls through `cn/moblend.lua` — not raw `sn.http` with hardcoded tokens.
4. Secrets: `ctx.secret("moblend_broker_url")`, `ctx.secret("moblend_broker_token")`.
5. Skill twin: `{file}.md` beside every new `.lua`, `.yaml`, `.gohtml`, `.js`.

## React UI (M5d)

Cherry-pick from `MoBlend_Studio/desktop/frontend/src/` — no new theme. Spec §4 for file mapping. Vite `base`: `/kt/ndx/moblend/pb/app/`.

```powershell
cd ndx.moblend\ui; npm install; npm run build
```

## Validate

```powershell
..\sentinel\snprod.exe sre validate -p .
..\scripts\verify-kit.ps1
```

## Forbidden

- Arbitrary `bpy` or Blender socket MCP in Kit flows
- Committing `.sentinel/` vault DB or bearer tokens
- New hex palette — use Studio `tokens.css` only
- Vanilla JS/CSS main UI (M5d requires React)