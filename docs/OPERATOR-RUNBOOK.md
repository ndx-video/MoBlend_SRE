# Operator runbook — MoBlend_SRE + broker

Use this when the SRE coding agent (or you) needs a **known-good dev stack** for M5b+ flow tests and MCP work.

## Service matrix

| Service | URL | Who starts it | Must be up for |
|---------|-----|---------------|----------------|
| Mo.Blend broker | `http://127.0.0.1:8000` | `MoBlend_Studio/scripts/dev.ps1` or Studio Suite Manager | Connector flows, kit health, MCP `moblend_*` |
| Sentinel harness | `http://127.0.0.1:8080` | `snprod`/`sndev harness start -p MoBlend_SRE` | Flow runs, kit pages (M5d+) |
| Harness MCP | `http://127.0.0.1:8280` * | same process, `--mcp --mcp-listen 8280` | Cursor `sentinel-harness` in `.cursor/mcp.json` |

\* Default is API port + 100 → **8180**. If 8180 is in use, the harness **exits** unless you pass `--mcp-listen <free-port>`. Keep `.cursor/mcp.json` `url` in sync with the port printed at startup.

## Startup order (recommended)

1. **Broker first** — leave it running (do not close the Blender console window spawned by `dev.ps1`):

   ```powershell
   cd E:\_CODE\MoBlend_Studio
   .\scripts\dev.ps1
   # Confirm: curl http://127.0.0.1:8000/api/v1/health
   ```

2. **Harness** — from `MoBlend_SRE`:

   ```powershell
   cd E:\_CODE\MoBlend_SRE
   $env:SENTINEL_VAULT_PASSPHRASE = (Get-Content .sentinel\harness.env | ForEach-Object {
     if ($_ -match '^SENTINEL_VAULT_PASSPHRASE=(.+)$') { $matches[1] }
   })
   ..\sentinel\snprod.exe harness start -p . --mcp --mcp-listen 8280
   # Or daemon: add -d
   ```

3. **Verify** — `.\scripts\verify-kit.ps1` (this repo)

## snprod vs sndev

| Binary | `debug_mode` | Harness REST / flow runs | MCP |
|--------|--------------|--------------------------|-----|
| `sndev.exe` | allowed (`true` in config) | No bearer token | Easiest for scratch kit work |
| `snprod.exe` | forced off | **Bearer required** — `api.tokens[0]` in `.sentinel/config.json` | Match token in `.cursor/mcp.json` |

**Common mistake:** `curl` to `http://127.0.0.1:8080/fl/...` without `Authorization: Bearer …` → `AUTH.REQUIRED`.

Example (PowerShell):

```powershell
$token = (Get-Content .sentinel\config.json | ConvertFrom-Json).api.tokens[0]
$h = @{ Authorization = "Bearer $token"; "Content-Type" = "application/json" }
Invoke-RestMethod -Uri http://127.0.0.1:8080/fl/ndx-moblend:list-templates/run -Method POST -Headers $h -Body '{}'
```

## MCP port conflict (8180 taken)

Symptom: `harness start -d` exits immediately; no listener on 8080.

Fix:

```powershell
..\sentinel\snprod.exe harness stop -p .
..\sentinel\snprod.exe harness start -p . --mcp --mcp-listen 8280
```

Update `.cursor/mcp.json` → `"url": "http://127.0.0.1:8280"`.

Find conflicts: `netstat -ano | findstr :8180`

## Vault secrets (connector)

```powershell
..\sentinel\snprod.exe sre secret set moblend_broker_url http://127.0.0.1:8000 -p . --no-input
# Optional loopback; required for --bind-public:
..\sentinel\snprod.exe sre secret set moblend_broker_token <token> -p . --no-input
```

## Agent handoff checklist (M5a/M5b done → M5c)

- [ ] Broker `GET /api/v1/health` → 200, `loaded: true`
- [ ] Harness `GET /hl` → 200
- [ ] `GET /hl/kt` lists `ndx.moblend`
- [ ] `snprod sre validate -p .` passes
- [ ] `list-templates` flow → `SUCCESS` (with bearer header)
- [ ] Progress files: `.progress/M005a.*`, `M005b.*` present
- [ ] If M5b touched `MoBlend_Studio/engine/` (MCP tools), commit **both** repos or note cross-repo dependency
- [ ] Then start **M5c** (skills pack) — does not require broker for scaffolding

## Agent harnesses (Cursor, Grok, OpenCode)

Token sources (same for all harnesses):

| Token | Source |
|-------|--------|
| Harness MCP | `.sentinel/config.json` → `api.tokens[0]` |
| Broker MCP | `%USERPROFILE%\.moblend\config.json` → `apiToken` |

### Cursor + Grok Builder

```powershell
Copy-Item .cursor\mcp.json.example .cursor\mcp.json
# Edit .cursor/mcp.json — replace <harness-token-...> and <broker-token-...>
```

Grok loads project `.cursor/mcp.json` automatically (`compat.cursor.mcps`). Cursor uses the same file. Keep `url` on harness MCP in sync with `--mcp-listen` (default here: `8280`).

Scoped rules: `.cursor/rules/*.mdc` (Cursor), `.grok/rules/*.md` + `.claude/rules/*.md` (Grok), nested `ndx.moblend/AGENTS.md` / `.progress/AGENTS.md`.

### OpenCode

Committed [`opencode.json`](../opencode.json) ships MCP **disabled** (no tokens in git). To enable:

```powershell
# Merge MCP headers from opencode.json.example into opencode.json, or copy the mcp block
# Set enabled: true on both servers; paste bearer tokens
opencode run "harness_health via sentinel-harness MCP"
```

OpenCode also reads root `AGENTS.md`, `.claude/skills/`, and `instructions` globs (`.claude/rules/*.md`).

## What not to commit

- `.sentinel/vault.db`, `state.db`, `harness.env` (passphrase)
- `.cursor/mcp.json` with production bearer tokens — use `.cursor/mcp.json.example`
- `opencode.json` with real tokens if you prefer a local-only override — keep committed file at `enabled: false`