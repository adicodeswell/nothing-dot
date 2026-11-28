local vars = require("variables")
local fn   = require("hyprland.functions")

hl.on("hyprland.start", function()
    -- Kill conflicting background daemons from old rices (like awww-daemon)
    hl.exec_cmd("killall -9 awww-daemon swww-daemon mpvpaper 2>/dev/null")

    -- Shell: тот, что выбран в rice
    hl.exec_cmd(vars.rice .. " start")

    -- Quickshell workspace overview daemon
    hl.exec_cmd("qs -p " .. os.getenv("HOME") .. "/.config/quickshell/overview -d")

    -- во вложенной сессии системные демоны уже работают снаружи
    if vars.nested then return end

    -- Keyring and auth
    hl.exec_cmd("gnome-keyring-daemon --start --components=secrets")
    hl.exec_cmd("/usr/lib/polkit-gnome/polkit-gnome-authentication-agent-1")

    -- Bluetooth agent: без него BlueZ не спросит код сопряжения, и наушники вроде Ear (3) не спарятся из Quick
    hl.exec_cmd("blueman-applet")

    -- Clipboard history
    hl.exec_cmd("wl-paste --type text --watch cliphist store")
    hl.exec_cmd("wl-paste --type image --watch cliphist store")

    -- Auto delete trash 30 days old
    hl.exec_cmd("trash-empty 30")

    -- Cursors
    hl.exec_cmd("hyprctl setcursor " .. vars.cursorTheme .. " " .. vars.cursorSize)
    hl.exec_cmd("gsettings set org.gnome.desktop.interface cursor-theme " .. vars.cursorTheme)
    hl.exec_cmd("gsettings set org.gnome.desktop.interface cursor-size " .. vars.cursorSize)

    -- Location provider
    hl.exec_cmd("/usr/lib/geoclue-2.0/demos/agent")

    -- Forward bluetooth media commands to MPRIS
    hl.exec_cmd("mpris-proxy")

    -- hypridle поднимает шелл (Rules.idle): тайминги из house rules → ~/.config/demonshot/hypridle.conf
end)

-- Resizer listener
hl.on("window.title", function(win)
    local d = {
        hl.dsp.window.float({ action = "on", window = win }),
        hl.dsp.window.center({ window = win }),
    }
    local pip = fn.move_actions(win) or {}

    fn.resizer(win, "Bitwarden", 20, 54, d, true)
    fn.resizer(win, "Picture[- ]in[- ][Pp]icture", 0, 0, pip, false)

    if win and win.title and string.find(win.title:lower(), "spotify") then
        if not (win.workspace and win.workspace.name == "special:music") then
            hl.dispatch(hl.dsp.window.move({ workspace = "special:music", window = win }))
        end
    end
    if win and win.title and string.find(win.title, "WhatsApp") then
        if not (win.workspace and win.workspace.name == "special:communication") then
            hl.dispatch(hl.dsp.window.move({ workspace = "special:communication", window = win }))
        end
    end
end)

hl.on("window.open", function(win)
    local d = {
        hl.dsp.window.float({ action = "on", window = win }),
        hl.dsp.window.center({ window = win }),
    }
    local pip = fn.move_actions(win) or {}

    fn.resizer(win, "Bitwarden", 20, 54, d, true)
    fn.resizer(win, "Picture[- ]in[- ][Pp]icture", 0, 0, pip, false)

    if win and win.title and string.find(win.title:lower(), "spotify") then
        if not (win.workspace and win.workspace.name == "special:music") then
            hl.dispatch(hl.dsp.window.move({ workspace = "special:music", window = win }))
        end
    end
    if win and win.title and string.find(win.title, "WhatsApp") then
        if not (win.workspace and win.workspace.name == "special:communication") then
            hl.dispatch(hl.dsp.window.move({ workspace = "special:communication", window = win }))
        end
    end
end)
