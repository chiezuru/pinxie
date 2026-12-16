hl.on("hyprland.start", function()
  hl.exec_cmd("~/.local/bin/cute-start")  -- my helpers: equalizer, sleep timers, battery notes, night light, weather
  hl.exec_cmd("env MALLOC_CONF=background_thread:true,dirty_decay_ms:1000,muzzy_decay_ms:0,narenas:2 __EGL_VENDOR_LIBRARY_FILENAMES=/usr/share/glvnd/egl_vendor.d/50_mesa.json qs -c meter -d")  -- Rainmeter-style desktop skins (~/.config/quickshell/meter); Mesa-only EGL = same AMD rendering, less RAM
  hl.exec_cmd("env MALLOC_CONF=background_thread:true,dirty_decay_ms:1000,muzzy_decay_ms:0,narenas:2 __EGL_VENDOR_LIBRARY_FILENAMES=/usr/share/glvnd/egl_vendor.d/50_mesa.json qs -c overview -d")  -- workspace overview (Super+Tab)
  hl.exec_cmd("~/.local/bin/cute-wall start")  -- my wallpaper (~/.config/quickshell/wall), only if it is switched on
  hl.exec_cmd("~/.local/bin/power-hz.sh")
  hl.exec_cmd("hyprctl setcursor RedLoto2 24")
  hl.exec_cmd("gsettings set org.gnome.desktop.interface cursor-theme 'RedLoto2'")
  hl.exec_cmd("gsettings set org.gnome.desktop.interface cursor-size 24")
  -- (hyprimate plugin no longer loaded: own spring animations in settings.lua instead)
  hl.exec_cmd("sleep 10; ~/.local/bin/focus-mode restore")  -- puts settings back if the laptop went off during focus mode
end)
