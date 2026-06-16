# skill twin — sentinel.yaml

Project identity for **MoBlend_SRE** — git-tracked harness configuration (not machine-specific ports/tokens).

## Fields

| Key | Value | Notes |
|-----|-------|-------|
| `name` | `MoBlend_SRE` | SRE display name |
| `version` | `0.1.0` | Project version |
| `hotreload.yaml` | `full` | Re-parse kit YAML on change while harness runs |

Machine-specific settings live in `.sentinel/config.json` (gitignored).

## Dev loop (Windows)

```powershell
# Build harness (once)
cd ..\sentinel; .\build.ps1

# Mo.Blend broker (separate terminal)
cd ..\MoBlend_Studio; .\scripts\dev.ps1

# Harness + MCP (production binary, auth enabled)
cd ..\MoBlend_SRE
$env:SENTINEL_VAULT_PASSPHRASE = (Get-Content .sentinel\harness.env | Where-Object { $_ -match '^SENTINEL_VAULT_PASSPHRASE=' } | ForEach-Object { $_ -replace '^SENTINEL_VAULT_PASSPHRASE=', '' })
..\sentinel\snprod.exe harness start -d -p . --mcp --mcp-listen 8280

# Health
curl http://127.0.0.1:8080/hl
curl http://127.0.0.1:8080/hl/kt
..\sentinel\snprod.exe sre validate -p .
```

Optional dashboard: `..\sentinel\snprod.exe dashboard start localhost:8080 --sre-location .` → UI at http://localhost:9090