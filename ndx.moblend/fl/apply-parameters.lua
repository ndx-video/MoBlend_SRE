function setup() end

function failed(err)
  return { ok = false, error = tostring(err) }
end

function cleanup() end

local function parse_delta(raw)
  if type(raw) == "table" then
    return raw
  end
  if type(raw) == "string" and raw ~= "" then
    local ok, parsed = pcall(sn.json.dec, raw)
    if ok and type(parsed) == "table" then
      return parsed
    end
  end
  return nil
end

function main(params)
  local moblend = require("cn/moblend")
  params = params or {}
  local delta = parse_delta(params.delta)
  if delta == nil and ctx.params then
    delta = parse_delta(ctx.params.delta)
  end
  if delta == nil or next(delta) == nil then
    return { ok = false, error = "delta table with at least one parameter is required" }
  end

  local resp = moblend.apply_parameters(delta)
  if resp.status ~= 200 then
    return { ok = false, status = resp.status, error = resp.body }
  end

  local applied_keys = {}
  for id, _ in pairs(delta) do
    applied_keys[#applied_keys + 1] = id
  end
  table.sort(applied_keys)

  return { ok = true, applied_keys = applied_keys, result = resp.json }
end