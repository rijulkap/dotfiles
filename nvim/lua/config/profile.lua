local M = {}

local truthy = {
    ["1"] = true,
    ["true"] = true,
    ["yes"] = true,
    ["on"] = true,
}

-- Default to lite mode over SSH and full mode locally.
-- NVIM_LITE, when set, explicitly overrides this default.

local is_ssh = vim.env.SSH_TTY ~= nil
    or vim.env.SSH_CONNECTION ~= nil

local lite = is_ssh

if vim.env.NVIM_LITE ~= nil then
    lite = truthy[vim.env.NVIM_LITE:lower()] == true
end

M.name = lite and "lite" or "full" -- Only use for statusline

vim.g.is_lite = lite

function M.is_lite()
    return lite
end

function M.has(feature)
    if not lite then
        return true
    end

    return feature ~= "lsp"
        and feature ~= "treesitter"
        and feature ~= "formatting"
        and feature ~= "debugging"
end

return M
