-- Resolve download URL and checksum for expert
function PLUGIN:PreInstall(ctx)
  local http = require("http")
  local json = require("json")
  local helper = require("lib/helper")

  local requested = ctx.version
  if requested ~= "nightly" then
    error("Only 'nightly' is supported at the moment; requested: " .. tostring(requested))
  end

  -- get nightly release metadata
  local api = "https://api.github.com/repos/elixir-lang/expert/releases/tags/nightly"
  local resp, err = http.get({
    url = api,
    headers = {
      ["Accept"] = "application/vnd.github+json",
      ["User-Agent"] = "mise-plugin"
    }
  })
  if err ~= nil then error("Failed to fetch Expert nightly metadata: " .. err) end
  if not resp or resp.status_code ~= 200 then
    error("GitHub API error: status " .. tostring(resp and resp.status_code) .. " body: " .. ((resp and resp.body) or ""))
  end

  local ok, body = pcall(json.decode, resp.body)
  if not ok then
    error("Failed to parse GitHub response JSON: " .. tostring(body))
  end

  local published_at = body.published_at
  local ts = published_at:gsub("[-:TZ]", "")
  local pinned_version = "nightly-" .. ts

  local asset_name = helper.asset_basename()
  local asset_url = nil
  local checksum_url = nil
  local sha256 = nil

  for _, a in ipairs(body.assets or {}) do
    if a.name == asset_name then
      asset_url = a.browser_download_url
    elseif a.name == "expert_checksums.txt" then
      checksum_url = a.browser_download_url
    end
  end

  if not asset_url then
    error("Could not find asset '" .. asset_name .. "' in nightly release")
  end

  -- fetch checksum file and extract sha256 for our asset
  if checksum_url then
    local cksum_resp, cksum_err = http.get({ url = checksum_url, headers = { ["User-Agent"] = "mise-plugin" } })
    if cksum_err == nil and cksum_resp and cksum_resp.status_code == 200 then
      for line in (cksum_resp.body or ""):gmatch("[^\n]+") do
        if line:find(asset_name, 1, true) then
          sha256 = line:match("^(%w+)")
          break
        end
      end
    end
  end

  return {
    version = pinned_version,
    url = asset_url,
    sha256 = sha256,
    note = "Installing Expert " .. requested .. " (" .. asset_name .. ")",
  }
end
