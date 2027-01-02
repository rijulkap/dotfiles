local wezterm = require("wezterm")
local act = wezterm.action

local config = {}
-- Use config builder object if possible
if wezterm.config_builder then
    config = wezterm.config_builder()
end

-- Settings
if wezterm.target_triple == "x86_64-pc-windows-msvc" then
    config.default_prog = { "pwsh.exe", "-NoLogo", "-ExecutionPolicy", "RemoteSigned" }
    -- config.default_prog = { "powershell.exe", "-NoLogo", "-ExecutionPolicy", "RemoteSigned" }
end

config.color_scheme = "Catppuccin Mocha"
local scheme = wezterm.get_builtin_color_schemes()["Catppuccin Mocha"]

config.font = wezterm.font_with_fallback({
    { family = "JetBrainsMono Nerd Font", scale = 1.0, weight = "Medium" },
})

config.inactive_pane_hsb = {
    saturation = 0.7,
    brightness = 0.6,
}

config.font_size = 11
config.underline_thickness = 2

config.window_padding = { left = 0, right = 0, top = 0, bottom = 0 }
config.window_background_opacity = 0.95
-- config.window_decorations = "RESIZE"
config.enable_wayland = false
-- config.window_close_confirmation = "AlwaysPrompt"
config.scrollback_lines = 30000
config.default_workspace = "main"

config.front_end = "WebGpu"

config.max_fps = 240

-- Keys
config.leader = { key = "a", mods = "CTRL", timeout_milliseconds = 1000 }
config.keys = {
    -- System Keys
    { key = "a", mods = "LEADER|CTRL", action = act.SendKey({ key = "a", mods = "CTRL" }) },
    { key = "c", mods = "LEADER", action = act.ActivateCopyMode },
    { key = "f", mods = "LEADER", action = act.QuickSelect },
    { key = "phys:Space", mods = "LEADER", action = act.ActivateCommandPalette },
    { key = "Q", mods = "LEADER", action = act.QuitApplication },
    { key = "Enter", mods = "LEADER", action = act.ToggleFullScreen },

    --Panes
    { key = "s", mods = "LEADER", action = act.SplitVertical({ domain = "CurrentPaneDomain" }) },
    { key = "v", mods = "LEADER", action = act.SplitHorizontal({ domain = "CurrentPaneDomain" }) },
    { key = "h", mods = "LEADER", action = act.ActivatePaneDirection("Left") },
    { key = "j", mods = "LEADER", action = act.ActivatePaneDirection("Down") },
    { key = "k", mods = "LEADER", action = act.ActivatePaneDirection("Up") },
    { key = "l", mods = "LEADER", action = act.ActivatePaneDirection("Right") },
    { key = "q", mods = "LEADER", action = act.CloseCurrentPane({ confirm = true }) },
    { key = "z", mods = "LEADER", action = act.TogglePaneZoomState },
    { key = "o", mods = "LEADER", action = act.RotatePanes("Clockwise") },
    {
        key = "r",
        mods = "LEADER",
        action = act.ActivateKeyTable({
            name = "resize_pane",
            one_shot = false,
            timeout_milliseconds = 3000,
        }),
    },

    -- Tabs
    { key = "t", mods = "LEADER", action = act.SpawnTab("CurrentPaneDomain") },
    { key = "[", mods = "LEADER", action = act.ActivateTabRelative(-1) },
    { key = "]", mods = "LEADER", action = act.ActivateTabRelative(1) },
    { key = "n", mods = "LEADER", action = act.ShowTabNavigator },
    {
        key = "m",
        mods = "LEADER",
        action = act.ActivateKeyTable({
            name = "move_tab",
            one_shot = false,
            timeout_milliseconds = 3000,
        }),
    },
    { key = "p", mods = "LEADER", action = act.PaneSelect },
    { key = "x", mods = "LEADER", action = act.CloseCurrentTab({ confirm = true }) },
}

for i = 1, 9 do
    table.insert(config.keys, {
        key = tostring(i),
        mods = "LEADER",
        action = act.ActivateTab(i - 1),
    })
end

config.key_tables = {
    resize_pane = {
        { key = "h", action = act.AdjustPaneSize({ "Left", 1 }) },
        { key = "j", action = act.AdjustPaneSize({ "Down", 1 }) },
        { key = "k", action = act.AdjustPaneSize({ "Up", 1 }) },
        { key = "l", action = act.AdjustPaneSize({ "Right", 1 }) },
        { key = "Escape", action = "PopKeyTable" },
    },
    move_tab = {
        { key = "h", action = act.MoveTabRelative(-1) },
        { key = "l", action = act.MoveTabRelative(1) },
        { key = "Escape", action = "PopKeyTable" },
    },
}

-- Tab bar configuration
config.use_fancy_tab_bar = false
config.status_update_interval = 1000
config.tab_bar_at_bottom = true
config.show_new_tab_button_in_tab_bar = false

local SOLID_LEFT_ARROW = wezterm.nerdfonts.ple_lower_right_triangle
local SOLID_RIGHT_ARROW = wezterm.nerdfonts.ple_upper_left_triangle
local SLASH = wezterm.nerdfonts.fae_slash

local function get_process_name(pane)
    if pane.user_vars.NVIM == "1" then
        return "nvim"
    end

    local process = pane.foreground_process_name or ""

    -- Extract executable name (Windows and Linux)
    process = process:match("[^/\\]+$") or process

    -- Remove Windows executable extension
    process = process:gsub("%.[eE][xX][eE]$", "")

    if process == "" then
        return "Terminal"
    end

    return process
end

-- Disable dynamic tab naming by not setting foreground process as tab name
wezterm.on("format-tab-title", function(tab, tabs, panes, config, hover, max_width)
    local background
    local foreground
    if tab.is_active then
        background = scheme.tab_bar.active_tab.bg_color
        foreground = scheme.tab_bar.active_tab.fg_color
    else
        background = scheme.tab_bar.inactive_tab.bg_color
        foreground = scheme.tab_bar.inactive_tab.fg_color
    end

    local edge_background = scheme.tab_bar.background
    local edge_foreground = background

    local slash_color
    if tab.active_pane.is_zoomed then
        slash_color = "#ea76cb"
    else
        slash_color = "#909090"
    end

    local title = string.format(" %d: %s ", tab.tab_index + 1, get_process_name(tab.active_pane))

    local available_width = max_width
        - wezterm.column_width(SOLID_LEFT_ARROW)
        - wezterm.column_width(SOLID_RIGHT_ARROW)
        - wezterm.column_width(SLASH)

    if wezterm.column_width(title) > available_width then
        title = wezterm.truncate_right(title, math.max(0, available_width - 3)) .. "..."
    end

    return {
        { Background = { Color = scheme.tab_bar.background } },
        { Foreground = { Color = edge_foreground } },
        { Text = SOLID_LEFT_ARROW },
        { Background = { Color = background } },
        { Foreground = { Color = foreground } },
        { Text = title },
        { Background = { Color = edge_foreground } },
        { Foreground = { Color = slash_color } },
        { Text = SLASH },
        { Background = { Color = edge_background } },
        { Foreground = { Color = edge_foreground } },
        { Text = SOLID_RIGHT_ARROW },
    }
end)

wezterm.on("format-window-title", function(tab)
    return get_process_name(tab.active_pane)
end)

-- local basename = function(s)
--     -- Nothing a little regex can't fix
--     return string.gsub(s, "(.*[/\\])(.*)", "%2")
-- end

local reduce_filepath = function(filepath)
    -- Split the file path into its components
    local parts = {}
    for part in string.gmatch(filepath, "[^/\\]+") do
        table.insert(parts, part)
    end

    -- Check if the path has more than 3 parts (2 parents + 1 file/folder)
    if #parts > 3 then
        -- Keep only the last 3 parts and add double dots before the outermost folder
        parts = { "..", parts[#parts - 2], parts[#parts - 1], parts[#parts] }
    end

    -- Reconstruct the reduced file path
    return table.concat(parts, "/")
end

wezterm.on("update-status", function(window, pane)
    -- Workspace name
    local stat = window:active_workspace()
    local stat_color = "#f7768e"
    if window:active_key_table() then
        stat = window:active_key_table()
        stat_color = "#7dcfff"
    end
    if window:leader_is_active() then
        stat = "LDR"
        stat_color = "#bb9af7"
    end

    -- Current working directory
    local cwd = ""
    local cwd_url = pane:get_current_working_dir()
    if cwd_url and cwd_url.file_path then
        cwd = reduce_filepath(cwd_url.file_path)
    end

    -- -- Current command
    -- local cmd = pane:get_foreground_process_name()
    -- cmd = cmd and basename(cmd) or ""

    -- Time
    local time = wezterm.strftime("%H:%M:%S")

    -- Left status
    window:set_left_status(wezterm.format({
        { Background = { Color = scheme.tab_bar.background } },
        { Foreground = { Color = stat_color } },
        { Text = "  " },
        { Text = wezterm.nerdfonts.oct_table .. "  " .. stat },
        { Text = " " },
        { Background = { Color = scheme.tab_bar.background } },
        { Foreground = { Color = scheme.tab_bar.background } },
        { Text = wezterm.nerdfonts.ple_upper_left_triangle },
    }))

    -- Right status
    window:set_right_status(wezterm.format({
        { Text = wezterm.nerdfonts.md_folder .. "  " .. cwd },
        -- { Text = " | " },
        -- { Text = wezterm.nerdfonts.fa_code .. "  " .. cmd },
        -- "ResetAttributes",
        { Text = " | " },
        { Foreground = { Color = "#e0af68" } },
        { Text = wezterm.nerdfonts.md_clock .. "  " .. time },
        { Text = "  " },
    }))
end)

return config
