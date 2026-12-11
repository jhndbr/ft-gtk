-- ============================================================================
-- Autocommands (Quality-of-life Automation)
-- ============================================================================
local augroup = vim.api.nvim_create_augroup("UserConfig", { clear = true })

-- Briefly highlight yanked (copied) text
vim.api.nvim_create_autocmd("TextYankPost", {
    group = augroup,
    callback = function()
        vim.hl.on_yank({ timeout = 180 })
    end,
})

-- 2-space indentation for web, config, Lua, and QML files
vim.api.nvim_create_autocmd("FileType", {
    group = augroup,
    pattern = { "lua", "javascript", "typescript", "javascriptreact", "typescriptreact", "json", "html", "css", "yaml", "qml" },
    callback = function()
        vim.opt_local.tabstop = 2
        vim.opt_local.shiftwidth = 2
        vim.opt_local.softtabstop = 2
    end,
})

-- Readable prose wrapping & smooth visual-line navigation for Markdown / Joplin notes
vim.api.nvim_create_autocmd("FileType", {
    group = augroup,
    pattern = { "markdown" },
    callback = function(ev)
        vim.opt_local.wrap = true
        vim.opt_local.linebreak = true
        local opts = { buffer = ev.buf, expr = true, silent = true }
        vim.keymap.set({ "n", "x" }, "j", "v:count == 0 ? 'gj' : 'j'", opts)
        vim.keymap.set({ "n", "x" }, "k", "v:count == 0 ? 'gk' : 'k'", opts)
        vim.keymap.set({ "n", "x" }, "<Down>", "v:count == 0 ? 'gj' : '<Down>'", opts)
        vim.keymap.set({ "n", "x" }, "<Up>", "v:count == 0 ? 'gk' : '<Up>'", opts)
    end,
})

-- Close utility windows with 'q'
vim.api.nvim_create_autocmd("FileType", {
    group = augroup,
    pattern = { "help", "man", "qf", "checkhealth", "lspinfo", "notify" },
    callback = function(event)
        vim.bo[event.buf].buflisted = false
        vim.keymap.set("n", "q", "<cmd>close<CR>", { buffer = event.buf, silent = true })
    end,
})

-- Restore last cursor position when reopening a file
vim.api.nvim_create_autocmd("BufReadPost", {
    group = augroup,
    callback = function()
        local mark = vim.api.nvim_buf_get_mark(0, '"')
        local lcount = vim.api.nvim_buf_line_count(0)
        if mark[1] > 0 and mark[1] <= lcount then
            pcall(vim.api.nvim_win_set_cursor, 0, mark)
        end
    end,
})
