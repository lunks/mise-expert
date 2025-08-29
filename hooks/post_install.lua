function PLUGIN:PostInstall(ctx)
  local helper = require("lib/helper")
  local file = require("file")
  local sdk = ctx.sdkInfo and ctx.sdkInfo['expert']
  -- Determine install root; some environments provide ctx.path, others in sdk.path
  local root = ctx.path or (sdk and sdk.path)
  if not root then
    error("Unable to determine install root path for expert")
  end
  local bin_dir = file.join_path(root, "bin")

  -- Create bin directory if missing (portable: let shell handle both platforms)
  local mkdir_cmd = package.config:sub(1,1) == '\\' and ("mkdir \"" .. bin_dir .. "\"") or ("mkdir -p \"" .. bin_dir .. "\"")
  os.execute(mkdir_cmd)

  -- The downloaded asset should be placed in root with original filename
  local asset = helper.asset_basename()
  local src = file.join_path(root, asset)
  local dst = file.join_path(bin_dir, helper.exe_name())

  -- Move/rename if present; otherwise, leave as-is (mise may place directly in bin already)
  local infile = io.open(src, "rb")
  if infile ~= nil then
    infile:close()
    os.remove(dst) -- remove existing if any
    local ok = os.rename(src, dst)
    if not ok then
      error("Failed to place expert binary at " .. dst)
    end
  end

  -- Ensure executable bit on Unix
  if helper.get_os() ~= "windows" then
    os.execute("chmod +x \"" .. dst .. "\"")
  end
end
