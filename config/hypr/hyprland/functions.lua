local vars = require("variables")

local function wsaction(action, range, i)
    return function()
        local activews = hl.get_active_workspace()
        local mon = hl.get_active_monitor()
        local id = (activews and activews.id and activews.id > 0) and activews.id
            or (mon and mon.active_workspace and mon.active_workspace.id and mon.active_workspace.id > 0) and mon.active_workspace.id
            or 1
        local s = (i - 1) * 10 + (id % 10)
        local t = math.floor((id - 1) / 10) * 10 + i
        local z = (range == "group") and s or t

        if action == "move" then
            return hl.dispatch(hl.dsp.window.move({ workspace = z }))
        else
            -- Close any open special workspace on the active monitor before switching
            local special = mon and (mon.active_special_workspace or mon.special_workspace or mon.specialWorkspace)
            local sname = type(special) == "table" and special.name or (type(special) == "string" and special or nil)
            if sname and sname ~= "" then
                hl.dispatch(hl.dsp.workspace.toggle_special(sname:gsub("^special:", "")))
            end
            return hl.dispatch(hl.dsp.focus({ workspace = z }))
        end
    end
end

local function cycle_occupied_workspace(step)
    return function()
        local activews = hl.get_active_workspace()
        if not activews then return end

        local cur_id = activews.id
        local occupied = {}
        local has_current = false

        for _, ws in ipairs(hl.get_workspaces()) do
            if ws.id > 0 and ws.windows > 0 then
                table.insert(occupied, ws.id)
                if ws.id == cur_id then
                    has_current = true
                end
            end
        end

        if not has_current and cur_id > 0 then
            table.insert(occupied, cur_id)
        end

        table.sort(occupied)

        if #occupied <= 1 then return end

        local cur_idx = 1
        for idx, id in ipairs(occupied) do
            if id == cur_id then
                cur_idx = idx
                break
            end
        end

        local next_idx = cur_idx + step
        if next_idx > #occupied then
            next_idx = 1
        elseif next_idx < 1 then
            next_idx = #occupied
        end

        local target = occupied[next_idx]
        if target and target ~= cur_id then
            hl.dispatch(hl.dsp.focus({ workspace = target }))
        end
    end
end

local function resize_by_screen(x, y)
    local screen = hl.get_active_monitor()
    if screen and type(screen.width) == "number" and type(screen.height) == "number" then
        if not (x == 0 and y == 0) then
            local w = (x and x > 0) and math.floor(screen.width * x / 100) or screen.width
            local h = (y and y > 0) and math.floor(screen.height * y / 100) or screen.height
            return { x = w, y = h, relative = false }
        end
    end
end

local function resize_active_window(x, y)
    local win = hl.get_active_window()
    if win and win.size then
        local w = (win.size.x * (x / 100)) or 800
        local h = (win.size.y * (y / 100)) or 600

        return { x = w, y = h, relative = true }
    end
end

local function resizer(window, pattern, x_percent, y_percent, actions, exact)
    if (window and window.title) and string.find(window.title, pattern, 1, exact) then
        local disp = (type(actions) == "table") and actions or { actions }
        for _, x in ipairs(disp) do
            hl.dispatch(x)
        end

        hl.dispatch(hl.dsp.window.resize(resize_by_screen(x_percent, y_percent)))
        hl.dispatch(hl.dsp.window.set_prop({ prop = "keep_aspect_ratio", value = "true" }))
    end
end

local function move_actions(win)
    local screen = hl.get_active_monitor()

    if screen and screen.width and screen.height and win and win.size then
        local monitor_height = screen.height / screen.scale
        local monitor_width  = screen.width / screen.scale

        local scale_factor   = (monitor_height / 4) / win.size.y

        local target_width   = win.size.x * scale_factor
        local target_height  = win.size.y * scale_factor

        local x_resize       = math.floor(math.max(200, target_width))
        local y_resize       = math.floor(math.max(150, target_height))

        local offset         = math.min(monitor_width, monitor_height) * 0.03

        local move_x         = math.floor(screen.x + monitor_width - x_resize - offset)
        local move_y         = math.floor(screen.y + monitor_height - y_resize - offset)

        return {
            hl.dsp.window.resize({ x = x_resize, y = y_resize, window = win }),
            hl.dsp.window.move({ x = move_x, y = move_y, relative = false, window = win }),
        }
    end
end

-- special ws: открыть/закрыть, а если там пусто — запустить его программу из vars.apps (замена caelestia toggle).
-- apps читаем при нажатии, а не при загрузке: user.lua грузится после биндов и меняет их там
local function toggle_special(name)
    return function()
        local cmd = vars.apps[name]
        for _, ws in ipairs(hl.get_workspaces()) do
            if ws.name == "special:" .. name and ws.windows > 0 then
                cmd = nil
                break
            end
        end
        hl.dispatch(hl.dsp.workspace.toggle_special(name))
        if cmd then
            hl.exec_cmd(cmd)
        end
    end
end

-- запись экрана gpu-screen-recorder: повторный вызов любого бинда записи — остановка
local function record(region, sound)
    return function()
        local mon = hl.get_active_monitor()
        local mon_name = mon and mon.name or "eDP-1"
        local args = region and "--region" or ("--monitor " .. mon_name)
        if sound then args = args .. " --sound" end
        local script = (os.getenv("HOME") or "") .. "/.config/hypr/scripts/recorder-toggle"
        hl.exec_cmd(script .. " " .. args)
    end
end

return {
    toggle_special           = toggle_special,
    record                   = record,
    resizer                  = resizer,
    resize_by_screen         = resize_by_screen,
    resize_active_window     = resize_active_window,
    wsaction                 = wsaction,
    cycle_occupied_workspace = cycle_occupied_workspace,
    move_actions             = move_actions,
}
