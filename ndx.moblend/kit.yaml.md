# skill twin — ndx.moblend/kit.yaml

Kit manifest for **ndx.moblend** — discovered by the Sentinel harness as `ndx.moblend/` at the SRE root.

## Identity

| Field | Value |
|-------|-------|
| Namespace | `ndx` |
| Name | `moblend` |
| Flow ID prefix | `ndx-moblend:` |
| Kit URL base | `/kt/ndx/moblend/` |

## Layout

| Dir | Purpose |
|-----|---------|
| `cn/` | Mo.Blend broker HTTP connector (`moblend.lua`) |
| `fl/` | Orchestration flows (list, load, apply, health) |
| `md/` | Manifest/catalog helpers (M5e+) |
| `pg/` `tp/` `pb/` | Chat-and-canvas UI (M5d) |
| `dd/` | Optional session state schema |

## Dev loop

```powershell
cd ..\sentinel; .\build.ps1
..\sentinel\snprod.exe harness start -d -p ..\MoBlend_SRE --mcp
cd ..\MoBlend_Studio; .\scripts\dev.ps1
```