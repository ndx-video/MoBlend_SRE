# skill twin — ndx.moblend/fl/apply-parameters.lua

Flow `ndx-moblend:apply-parameters` — applies a manifest parameter delta via `PATCH /api/v1/parameters`.

## Params

| Field | Required | Description |
|-------|----------|-------------|
| `delta` | yes | Table of `{ param_id = value, ... }` |