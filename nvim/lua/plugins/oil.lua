local setup_oil
local utils = require("utils")

require("pluginmgr").add_plugin({
    src = "https://github.com/stevearc/oil.nvim",
    data = {
        config = function()
            setup_oil()
        end,
    },
})

setup_oil = function()
    require("oil").setup({
        columns = {
            "icon",
        },
        view_options = {
            show_hidden = true,
        },
        watch_for_changes = true,
    })

    vim.keymap.set("n", "-", function()
        require("oil").open_float()
    end, { desc = "Open parent directory" })
end

local esc_timer = assert(vim.uv.new_timer())
utils.dyn_exit:add(function()
    if vim.fn.mode() ~= "n" or utils.multicursor_active() then
        return
    end
    if esc_timer:is_active() then
        esc_timer:stop()
        if not utils.multicursor_active() then
            vim.schedule(function()
                if vim.bo.filetype == "oil" then
                    require("oil").close()
                end
            end)
        end
    else
        esc_timer:start(200, 0, function() end)
    end
end)
