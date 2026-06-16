# ndx.moblend kit

Sentinel kit for Mo.Blend broker integration (PRD 6). Flow ID prefix: `ndx-moblend:`.

## Prerequisites

- Mo.Blend broker at `http://127.0.0.1:8000` (`MoBlend_Studio/scripts/dev.ps1`)
- Sentinel harness with this SRE loaded

## Vault secrets

Set via production harness CLI (from `MoBlend_SRE` root):

```powershell
$env:SENTINEL_VAULT_PASSPHRASE = "<from .sentinel/harness.env>"
..\sentinel\snprod.exe sre secret set moblend_broker_url http://127.0.0.1:8000 -p . --no-input
..\sentinel\snprod.exe sre secret set moblend_broker_token <broker-bearer-token> -p . --no-input
```

`moblend_broker_token` is optional on loopback; required when the broker runs with `--bind-public`.

## Compatibility Matrix

| Dependency | Version / endpoint | Required |
|------------|-------------------|----------|
| Sentinel harness | snprod/sndev v0.4+ | yes |
| Mo.Blend broker | `http://127.0.0.1:8000` | yes |
| Harness vault secrets | `moblend_broker_url`, optional `moblend_broker_token` | yes |

## Flows

| Flow | Purpose |
|------|---------|
| `ndx-moblend:health` | Broker manifest probe |
| `ndx-moblend:list-templates` | Catalog listing |
| `ndx-moblend:load-and-inspect` | Load `.mo.blend` + parameter summary |
| `ndx-moblend:apply-parameters` | Apply manifest delta |

With **snprod** (production harness), pass the API token from `.sentinel/config.json` → `api.tokens[0]`:

```powershell
$token = (Get-Content ..\.sentinel\config.json | ConvertFrom-Json).api.tokens[0]
$h = @{ Authorization = "Bearer $token"; "Content-Type" = "application/json" }
Invoke-RestMethod -Uri http://127.0.0.1:8080/fl/ndx-moblend:list-templates/run -Method POST -Headers $h -Body '{}'
```

Or run `..\scripts\verify-kit.ps1` from the SRE root (broker must be up).