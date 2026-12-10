-- Shared path constants for Omarchy's Hyprland Lua modules.
-- Lua files loaded with require() have separate local scopes, so modules that
-- need these paths import this table instead of repeating os.getenv() lookups.

local home = os.getenv("HOME")

-- A variable that is set but empty means "unset" (XDG Base Directory spec);
-- bash's ${VAR:-fallback} in the sibling tools treats it the same way.
local function env_or(name, fallback)
  local value = os.getenv(name)
  if value == nil or value == "" then
    return fallback
  end
  return value
end

local omarchy_path = env_or("OMARCHY_PATH", "")
if omarchy_path == "" then
  local local_path = home .. "/.local/share/omarchy"
  local f = io.open(local_path .. "/default/hypr/omarchy.lua", "r")
  if f then
    f:close()
    omarchy_path = local_path
  else
    omarchy_path = "/usr/share/omarchy"
  end
end

return {
  home = home,
  config_home = env_or("XDG_CONFIG_HOME", home .. "/.config"),
  state_home = env_or("XDG_STATE_HOME", home .. "/.local/state"),
  omarchy_path = omarchy_path,
}
