local fn = vim.fn
local api = vim.api

local M = {}
local NS = api.nvim_create_namespace("jump")
local CR = api.nvim_replace_termcodes("<Cr>", true, true, true)
local BS = api.nvim_replace_termcodes("<Bs>", true, true, true)
local CTRL_H = api.nvim_replace_termcodes("<C-h>", true, true, true)
local ESC = api.nvim_replace_termcodes("<Esc>", true, true, true)
local LABELS = {}
local CONFIG = {
    -- The labels that may be used, in order of their preference.
    labels = "fdsaghjklrewqtyuiopvcxzbnm",

    -- The highlight group to use for match highlights.
    search = "Search",

    -- The highlight group to use for labels.
    label = "IncSearch",
}

local function search(pattern, lines, start_line, matches)
    local lower = pattern == pattern:lower()

    for idx, line in ipairs(lines) do
        local lnum = start_line + idx - 1
        local line = lower and line:lower() or line

        if #line > 0 then
            local col = 1

            while true do
                local start, stop = line:find(pattern, col, true)

                if not start then
                    break
                end

                col = stop + 1
                table.insert(matches, {
                    line = lnum - 1,
                    start_col = start - 1,
                    end_col = stop,
                    line_index = idx,
                })
            end
        end
    end
end

local function available_labels(lines, matches)
    local avail = {}

    for _, char in ipairs(LABELS) do
        avail[char] = true
    end

    -- Disable all the labels that conflict with any of the characters that may be
    -- matched by the next input.
    for _, match in ipairs(matches) do
        local next_col = match.end_col + 1
        local next_char = lines[match.line_index]:sub(next_col, next_col)

        avail[next_char:lower()] = false
        avail[next_char] = false
    end

    return avail
end

function M.start()
    local source_win = api.nvim_get_current_win()
    local targets = {}
    local seen = {}

    local function add_window(win)
        local buf = api.nvim_win_get_buf(win)
        local config = api.nvim_win_get_config(win)

        if
            seen[buf]
            or config.relative ~= ""
            or config.external
            or not vim.bo[buf].modifiable
            or vim.bo[buf].buftype ~= ""
        then
            return
        end

        local info = fn.getwininfo(win)[1]

        targets[#targets + 1] = {
            win = win,
            buf = buf,
            top = info.topline,
            lines = api.nvim_buf_get_lines(buf, info.topline - 1, info.botline, true),
        }

        seen[buf] = true
    end

    add_window(source_win)

    for _, win in ipairs(api.nvim_tabpage_list_wins(0)) do
        if win ~= source_win then
            add_window(win)
        end
    end

    if #targets == 0 then
        return
    end

    local function clear_marks()
        for _, target in ipairs(targets) do
            if api.nvim_buf_is_valid(target.buf) then
                api.nvim_buf_clear_namespace(target.buf, NS, 0, -1)
            end
        end
    end

    local chars = ""
    local active = {}
    local first_jump
    local destination

    while true do
        api.nvim_echo({ { "/" .. chars, "" } }, false, {})

        local char = fn.getcharstr(-1)

        if char == ESC then
            break
        elseif char == CR then
            destination = first_jump
            break
        elseif char == BS or char == CTRL_H then
            chars = fn.strcharpart(chars, 0, math.max(0, fn.strchars(chars) - 1))
        elseif active[char] then
            destination = active[char]
            break
        else
            chars = chars .. char
        end

        active = {}
        first_jump = nil
        clear_marks()

        if chars ~= "" then
            local available = {}
            local groups = {}

            for _, label in ipairs(LABELS) do
                available[label] = true
            end

            for _, target in ipairs(targets) do
                local matches = {}
                search(chars, target.lines, target.top, matches)

                if #matches > 0 then
                    groups[#groups + 1] = { target = target, matches = matches }

                    -- A label must leave room to extend the query in every buffer.
                    local buffer_labels = available_labels(target.lines, matches)
                    for _, label in ipairs(LABELS) do
                        if not buffer_labels[label] then
                            available[label] = nil
                        end
                    end
                end
            end

            local labels = {}
            for _, label in ipairs(LABELS) do
                if available[label] then
                    labels[#labels + 1] = label
                end
            end

            local next_label = 1

            for _, group in ipairs(groups) do
                local target = group.target

                for _, match in ipairs(group.matches) do
                    vim.hl.range(
                        target.buf,
                        NS,
                        CONFIG.search,
                        { match.line, match.start_col },
                        { match.line, match.end_col },
                        { priority = 200 }
                    )

                    local label = labels[next_label]
                    if label then
                        local jump = {
                            win = target.win,
                            buf = target.buf,
                            cursor = { match.line + 1, match.start_col },
                        }

                        active[label] = jump
                        first_jump = first_jump or jump
                        next_label = next_label + 1

                        api.nvim_buf_set_extmark(target.buf, NS, match.line, match.end_col, {
                            virt_text = { { label, CONFIG.label } },
                            virt_text_pos = "inline",
                            priority = 201,
                        })
                    end
                end
            end
        end

        vim.cmd.redraw()
    end

    clear_marks()
    api.nvim_echo({ { "", "" } }, false, {})

    if
        destination
        and api.nvim_win_is_valid(destination.win)
        and api.nvim_win_get_buf(destination.win) == destination.buf
    then
        if api.nvim_win_is_valid(source_win) then
            api.nvim_set_current_win(source_win)
            vim.cmd("normal! m'")
        end

        api.nvim_set_current_win(destination.win)
        api.nvim_win_set_cursor(destination.win, destination.cursor)
    end

    vim.cmd.redraw()
end

function M.setup(opts)
    if opts then
        CONFIG = vim.tbl_extend("force", CONFIG, opts)
    end

    LABELS = fn.split(CONFIG.labels .. CONFIG.labels:upper(), "\\zs")
end

M.setup()

vim.keymap.set({ 'n', 'x', 'o' }, 'f', M.start, {})

return M
