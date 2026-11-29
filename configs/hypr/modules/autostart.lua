-------------------
---- AUTOSTART ----
-------------------
-- See https://wiki.hypr.land/configuring/core/autostart/

hl.on("hyprland.start", function ()
    hl.exec_cmd("waybar")
    hl.exec_cmd("hyprpaper")
    hl.exec_cmd("swayosd-server")
    hl.exec_cmd("hyprlauncher --daemon")
end)

-- Autostart necessary processes (like notifications daemons, status bars, etc.)
--
-- local programs = require("modules.programs")
-- hl.on("hyprland.start", function () 
--   hl.exec_cmd(programs.terminal)
--   hl.exec_cmd("nm-applet")
--   hl.exec_cmd("waybar & hyprpaper & firefox")
-- end)


