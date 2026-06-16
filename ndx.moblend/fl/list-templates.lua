function setup() end

function failed(err)
  return { ok = false, error = tostring(err) }
end

function cleanup() end

function main(_params)
  local moblend = require("cn/moblend")
  local resp = moblend.catalog()
  if resp.status ~= 200 or type(resp.json) ~= "table" then
    return { ok = false, status = resp.status, error = resp.body }
  end

  local templates = {}
  for _, entry in ipairs(resp.json) do
    if type(entry) == "table" then
      templates[#templates + 1] = {
        template_id = entry.template_id,
        name = entry.name,
        category = entry.category,
        description = entry.description,
        preview_url = entry.preview_url,
      }
    end
  end

  return { ok = true, count = #templates, templates = templates }
end