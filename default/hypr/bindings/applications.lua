local keyboard = require("default.hypr.keyboard")

-- Essential application bindings.
o.bind("SUPER + RETURN", "Terminal", o.launch_terminal())
o.bind("SUPER + SHIFT + RETURN", "Browser", { omarchy = "browser" })
o.bind("SUPER + SHIFT + F", "File manager", { omarchy = "files" })
o.bind("SUPER + ALT + SHIFT + F", "File manager (cwd)", { omarchy = "files-cwd" })
o.bind("SUPER + SHIFT + B", "Browser", { omarchy = "browser" })
o.bind("SUPER + SHIFT + ALT + B", "Browser (private)", { omarchy = "browser --private" })
o.bind("SUPER + SHIFT + N", "Editor", { omarchy = "editor" })

if o.preinstalled_bindings_enabled() then
  if o.cmd_present("tmux") then
    o.bind("SUPER + ALT + RETURN", "Tmux", { omarchy = "terminal-tmux" })
  end
  if o.cmd_present("herdr") then
    o.bind("SUPER + CTRL + RETURN", "Herdr", { omarchy = "terminal-herdr" })
  end
  if o.cmd_present("lazydocker") then
    o.bind("SUPER + SHIFT + D", "Docker", { tui = "omarchy-launch-docker-tui" })
  end
  if o.cmd_present("yazi") then
    o.bind("SUPER + SHIFT + E", "Yazi file manager", { tui = "yazi" })
  end
end
