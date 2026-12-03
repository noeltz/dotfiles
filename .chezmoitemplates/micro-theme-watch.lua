-- BEGIN nlzOS Micro theme watcher
do
    local micro = import("micro")
    local config = import("micro/config")
    local shell = import("micro/shell")
    local path = config.ConfigDir .. "/colorschemes/matugen.micro"
    local function mtime()
        local stamp, err = shell.ExecCommand("stat", "-c", "%y", "--", path)
        if not err and stamp ~= "" then return stamp end
    end

    -- Reload reexecutes init.lua. Retire the previous timer chain.
    local token = {}
    _G.nlzosMicroThemeWatcher = token
    local previous = mtime()
    local function poll()
        if _G.nlzosMicroThemeWatcher ~= token then return end
        local current = mtime()
        if current and current ~= previous then
            local bp = micro.CurPane()
            if bp then
                previous = current
                bp:HandleCommand("reload")
            end
        end
        if _G.nlzosMicroThemeWatcher == token then
            micro.After(1000000000, poll)
        end
    end
    micro.After(1000000000, poll)
end
-- END nlzOS Micro theme watcher