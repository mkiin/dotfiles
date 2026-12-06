-- require("color-scheme")
require("appearance")
require("input")
require("keybinds")
require("rules")
require("monitors")

if package.searchpath("noctalia", package.path) then
  require("noctalia").apply_theme()
end

hl.on("hyprland.start", function()
  -- Disable NVIDIA Wayland Explicit Sync via env var to prevent an RssAnon memory leak in libnvidia-eglcore.
  hl.exec_cmd("uwsm app -- env __NV_DISABLE_EXPLICIT_SYNC=1 noctalia")
end)
