# MoBlend_SRE

Sentinel Runtime Environment for the **ndx.moblend** kit — agentic authoring of Mo.Blend templates and the PRD 6 chat-and-canvas workspace.

**Agent guide:** [AGENTS.md](AGENTS.md)  
**M5 spec (slices + prompts):** [specs/ndx.moblend.kit.md](specs/ndx.moblend.kit.md)  
**Progress log:** [.progress/README.md](.progress/README.md)

M5 ships a **React GUI kit** in `ndx.moblend/ui/` that cherry-picks the Mo.Blend Studio frontend design (tokens, viewport hook, manifest form, gallery) from `MoBlend_Studio/desktop/frontend/`. Vite builds into `ndx.moblend/pb/app/` and the harness serves it at `/kt/ndx/moblend/`. See spec §4.

**Later:** Mo.Blend Studio will embed this page via iframe (`/sentinel` route) when the user sets `sentinelKitUrl` in Suite Manager and sanity checks pass — spec §10.

## Quick start (Windows)

**Operator runbook:** [docs/OPERATOR-RUNBOOK.md](docs/OPERATOR-RUNBOOK.md) — startup order, snprod auth, MCP port conflicts.

```powershell
# 1. Broker FIRST — keep the Blender window open
cd ..\MoBlend_Studio; .\scripts\dev.ps1
curl http://127.0.0.1:8000/api/v1/health

# 2. Harness (from MoBlend_SRE) — use 8280 if 8180 is taken
cd ..\MoBlend_SRE
$env:SENTINEL_VAULT_PASSPHRASE = (Get-Content .sentinel\harness.env | ForEach-Object {
  if ($_ -match '^SENTINEL_VAULT_PASSPHRASE=(.+)$') { $matches[1] }
})
..\sentinel\snprod.exe sre secret set moblend_broker_url http://127.0.0.1:8000 -p . --no-input
..\sentinel\snprod.exe harness start -p . --mcp --mcp-listen 8280

# 3. Verify (broker + harness + flows; snprod needs Bearer — script reads config)
.\scripts\verify-kit.ps1
```

| Service | Default | Notes |
|---------|---------|-------|
| Harness API | `http://127.0.0.1:8080` | `.sentinel/config.json` → `api.port` |
| Harness MCP | `http://127.0.0.1:8280` | Use `--mcp-listen 8280` if 8180 is occupied; bearer token when `debug_mode: false` |
| Mo.Blend broker | `http://127.0.0.1:8000` | REST + viewport WebSocket |
| Broker MCP | `http://127.0.0.1:8000/mcp` | `moblend_*` tools (streamable HTTP) |

Optional Sentinel dashboard (second terminal): `..\sentinel\snprod.exe dashboard start localhost:8080 --sre-location .` → http://localhost:9090

Cursor MCP config: [.cursor/mcp.json](.cursor/mcp.json)