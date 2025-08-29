local M = {}

-- Prefer built-in cmd module for portability
local function safe_exec(cmdstr)
  local cmd = require("cmd")
  local ok, out = pcall(cmd.exec, cmdstr)
  if not ok then return "" end
  -- normalize to lowercase, single line
  out = tostring(out or ""):gsub("\r?\n$", "")
  return string.lower(out)
end

function M.get_os()
  if package.config:sub(1,1) == '\\' then
    return "windows"
  end
  local u = safe_exec("uname")
  if u:find("darwin") then return "darwin" end
  return "linux"
end

function M.get_arch()
  if package.config:sub(1,1) == '\\' then
    local arch = os.getenv("PROCESSOR_ARCHITECTURE") or "AMD64"
    arch = string.lower(arch)
    if arch:match("arm64") or arch:match("aarch64") then return "arm64" end
    return "amd64"
  end
  local m = safe_exec("uname -m")
  if m:match("arm64") or m:match("aarch64") then return "arm64" end
  return "amd64"
end

function M.asset_basename()
  local os_name = M.get_os()
  local arch = M.get_arch()
  if os_name == "windows" then
    return "expert_windows_amd64.exe"
  elseif os_name == "darwin" then
    if arch == "arm64" then return "expert_darwin_arm64" end
    return "expert_darwin_amd64"
  else
    if arch == "arm64" then return "expert_linux_arm64" end
    return "expert_linux_amd64"
  end
end

function M.exe_name()
  return package.config:sub(1,1) == '\\' and "expert.exe" or "expert"
end

return M
