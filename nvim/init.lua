vim.loader.enable()

local profile = require("config.profile")
vim.g.lite_enabled = profile.is_lite()

require("filetypes")

local function set_wezterm_title()
    if vim.env.WEZTERM_PANE then
        local function set_wezterm_var(value)
            io.stdout:write("\27]1337;SetUserVar=NVIM=" .. value .. "\7")
            io.stdout:flush()
        end

        vim.api.nvim_create_autocmd("VimEnter", {
            callback = function()
                set_wezterm_var("MQ==")
            end,
        })

        vim.api.nvim_create_autocmd("VimLeavePre", {
            callback = function()
                set_wezterm_var("MA==")
            end,
        })
    end
end

if vim.g.vscode then
    require("vsc")
else
    require("win_bootstrap")
    require("config.options")
    require("config.keymaps")
    require("config.autocmds")
    if profile.has("lsp") then
        require("lsp")
    end
    require("marks") --currently using snacks
    -- Handrolled jump
    require("jump")
    require("multicursor")
    require("config.plugins")
    require("winbar")
    require("statusline")

    set_wezterm_title()
end
