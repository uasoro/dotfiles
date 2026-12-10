hl.on("hyprland.start", function()
  -- Start the shell first so it brings up the desktop without competing with
  -- session helpers.
  hl.exec_cmd("omarchy-launch-shell")
  -- Set systemd and D-Bus activation vars before starting session services.
  hl.exec_cmd("dbus-update-activation-environment --systemd --all")

  hl.exec_cmd("omarchy-hyprland-software-rendering")
  hl.exec_cmd(o.launch("omarchy-hyprland-monitor-watch"))

  if o.cmd_present("powerprofilesctl") then
    hl.exec_cmd("sleep 1.5 && omarchy-powerprofiles-init")
  end

  -- Apply GTK dark/light theme matching the active Omarchy theme.
  hl.exec_cmd("sleep 1 && omarchy-theme-set-gnome")

  -- Run post-boot hooks after startup config has loaded.
  hl.exec_cmd("sleep 2 && omarchy-hook post-boot")
end)
