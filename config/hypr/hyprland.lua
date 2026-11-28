-- Monitor: масштаб 1:1 по умолчанию (в настройках Super+I -> DISPLAY можно переключить)
hl.monitor({ output = "", mode = "highres", position = "auto", scale = 1 })

-- Kill conflicting background daemons from old rices and any stale Spotify crashpad/singleton locks
hl.exec_cmd("killall -9 awww-daemon swww-daemon mpvpaper 2>/dev/null; rm -f ~/.cache/spotify/Singleton* ~/.cache/spotify/pending/*.lock 2>/dev/null")

-- Configs
require("hyprland.env")
require("hyprland.general")
require("hyprland.input")
require("hyprland.misc")
require("hyprland.animations")
require("hyprland.decoration")
require("hyprland.group")
require("hyprland.execs")
require("hyprland.rules")
require("hyprland.gestures")
require("hyprland.keybinds")

-- свои бинды и правки поверх риса: hypr/user.lua (в .gitignore, обновления репо его не трогают)
local user = io.open(os.getenv("HOME") .. "/.config/hypr/user.lua")
if user then user:close(); require("user") end
