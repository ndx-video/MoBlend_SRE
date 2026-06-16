-- ndx-moblend:health — probe Mo.Blend broker manifest endpoint
function setup() end

function failed(err)
  return { ok = false, error = tostring(err) }
end

function cleanup() end

function main(_params)
  local resp = sn.http.get("http://127.0.0.1:8000/api/v1/manifest", { timeout_ms = 5000 })
  local broker_ok = resp.status == 200
  local template_id = nil
  if broker_ok and resp.body and resp.body ~= "" then
    local ok, manifest = pcall(sn.json.dec, resp.body)
    if ok and type(manifest) == "table" then
      template_id = manifest.template_id
    end
  end
  return {
    broker_ok = broker_ok,
    status = resp.status,
    template_id = template_id,
  }
end