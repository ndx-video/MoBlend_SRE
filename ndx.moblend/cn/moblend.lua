-- Mo.Blend broker REST connector for ndx.moblend kit flows
local moblend = {}

local DEFAULT_BASE = "http://127.0.0.1:8000"

local function trim_trailing_slash(url)
  return (url:gsub("/+$", ""))
end

function moblend.base_url()
  local url = ctx.secret("moblend_broker_url")
  if not url or url == "" then
    url = DEFAULT_BASE
  end
  return trim_trailing_slash(url)
end

function moblend.auth_headers()
  local headers = {
    ["Content-Type"] = "application/json",
    Accept = "application/json",
  }
  local token = ctx.secret("moblend_broker_token")
  if token and token ~= "" then
    headers.Authorization = "Bearer " .. token
  end
  return headers
end

local function parse_json_body(resp)
  local result = {
    status = resp.status,
    body = resp.body,
    json = nil,
  }
  if resp.body and resp.body ~= "" then
    local ok, parsed = pcall(sn.json.dec, resp.body)
    if ok then
      result.json = parsed
    end
  end
  return result
end

function moblend.request(method, path, body)
  local opts = {
    method = method,
    url = moblend.base_url() .. path,
    headers = moblend.auth_headers(),
    timeout_ms = 30000,
  }
  if body ~= nil then
    opts.body = body
  end
  local resp = sn.cn.sn.http.exec(opts)
  return parse_json_body(resp)
end

function moblend.get(path)
  return moblend.request("GET", path, nil)
end

function moblend.post(path, payload)
  return moblend.request("POST", path, sn.json.enc(payload))
end

function moblend.patch(path, payload)
  return moblend.request("PATCH", path, sn.json.enc(payload))
end

function moblend.health()
  return moblend.get("/api/v1/health")
end

function moblend.catalog()
  return moblend.get("/api/v1/templates")
end

function moblend.manifest()
  return moblend.get("/api/v1/manifest")
end

function moblend.load_project(path)
  return moblend.post("/api/v1/project/load", { template_path = path })
end

function moblend.apply_parameters(delta)
  local updates = {}
  if type(delta) == "table" then
    for id, value in pairs(delta) do
      updates[#updates + 1] = { id = id, value = value }
    end
  end
  table.sort(updates, function(a, b)
    return a.id < b.id
  end)
  return moblend.patch("/api/v1/parameters", { updates = updates })
end

function moblend.manifest_summary(manifest)
  local summary = {
    template_id = manifest.template_id,
    parameters = {},
  }
  if type(manifest.parameters) == "table" then
    for _, p in ipairs(manifest.parameters) do
      if type(p) == "table" and p.id then
        summary.parameters[#summary.parameters + 1] = {
          id = p.id,
          type = p.type,
          label = p.label,
        }
      end
    end
  end
  return summary
end

return moblend