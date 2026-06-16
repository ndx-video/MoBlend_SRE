function setup() end

function failed(err)
  return { ok = false, error = tostring(err) }
end

function cleanup() end

function main(params)
  local moblend = require("cn/moblend")
  params = params or {}
  local path = params.path or (ctx.params and ctx.params.path)
  if not path or path == "" then
    return { ok = false, error = "path is required (absolute .mo.blend)" }
  end

  local load_resp = moblend.load_project(path)
  if load_resp.status ~= 200 or type(load_resp.json) ~= "table" then
    return { ok = false, status = load_resp.status, error = load_resp.body, stage = "load" }
  end

  return {
    ok = true,
    path = path,
    summary = moblend.manifest_summary(load_resp.json),
  }
end