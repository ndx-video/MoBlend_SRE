# skill twin — ndx.moblend/fl/health.lua

Flow `ndx-moblend:health` — lightweight broker reachability check.

## Behavior

- `GET http://127.0.0.1:8000/api/v1/manifest`
- Returns `{ broker_ok, status, template_id? }`
- `broker_ok` is true when HTTP status is 200 (template may or may not be loaded)

## Run

```powershell
curl -X POST http://127.0.0.1:8080/fl/ndx-moblend:health/run -H "Content-Type: application/json" -d "{}"
```