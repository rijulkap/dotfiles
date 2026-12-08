vim.loader.enable()

local profile = require("config.profile")
vim.g.lite_enabled = profile.is_lite()

require("filetypes")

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
    -- Handrolled jump. Currently disabled to keep using flash
    -- vim.keymap.set({ 'n', 'x', 'o' }, 's', require('jump').start, {})
    require("config.plugins")
    require("winbar")
    require("statusline")
end
