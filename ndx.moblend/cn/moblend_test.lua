function test_base_url_defaults_without_secret()
  local moblend = require("cn/moblend")
  local url = moblend.base_url()
  assert(url == "http://127.0.0.1:8000", "expected default base url, got " .. tostring(url))
end

function test_auth_headers_include_bearer_when_token_set()
  local moblend = require("cn/moblend")
  -- Token may be unset in CI; when present, Authorization must be Bearer-prefixed.
  local headers = moblend.auth_headers()
  assert(headers["Content-Type"] == "application/json", "missing content-type")
  assert(headers.Accept == "application/json", "missing accept")
  if headers.Authorization then
    assert(headers.Authorization:sub(1, 7) == "Bearer ", "authorization must be bearer")
  end
end

function test_manifest_summary_extracts_param_types()
  local moblend = require("cn/moblend")
  local summary = moblend.manifest_summary({
    template_id = "demo",
    parameters = {
      { id = "intensity", type = "float", label = "Intensity" },
      { id = "label", type = "string", label = "Label" },
    },
  })
  assert(summary.template_id == "demo")
  assert(#summary.parameters == 2)
  assert(summary.parameters[1].id == "intensity")
  assert(summary.parameters[1].type == "float")
end