-- ============================================================================
-- Live Markdown Preview in Firefox (Offline KaTeX + Mermaid + Joplin :/id)
-- ============================================================================
local M = {}

local server_job = nil
local server_port = nil
local preview_buf = nil
local augroup = vim.api.nvim_create_augroup("RyokuMdPreview", { clear = true })
local update_timer = nil
local cursor_timer = nil

local function post_json(endpoint, payload)
    if not server_port then
        return
    end
    local ok, encoded = pcall(vim.json.encode, payload)
    if not ok then
        return
    end
    vim.system({
        "curl",
        "-sS",
        "-X",
        "POST",
        "-H",
        "Content-Type: application/json",
        "--data-binary",
        "@-",
        ("http://127.0.0.1:%d%s"):format(server_port, endpoint),
    }, { stdin = encoded })
end

local function extract_title(buf, lines)
    local name = vim.api.nvim_buf_get_name(buf)
    local base = vim.fn.fnamemodify(name, ":t")
    if base == "" or name:find("^/tmp/") or base:lower():find("joplin") then
        for _, l in ipairs(lines) do
            local t = vim.trim(l):gsub("^#+%s*", "")
            if t ~= "" then
                return t
            end
        end
    end
    return base ~= "" and base or "Markdown Preview"
end

local function push_content(buf)
    if not (server_port and buf and vim.api.nvim_buf_is_valid(buf)) then
        return
    end
    local lines = vim.api.nvim_buf_get_lines(buf, 0, -1, false)
    local name = vim.api.nvim_buf_get_name(buf)
    local base_dir = name ~= "" and vim.fn.fnamemodify(name, ":p:h") or vim.fn.getcwd()
    local line = 1
    if vim.api.nvim_get_current_buf() == buf then
        line = vim.api.nvim_win_get_cursor(0)[1]
    end
    post_json("/update", {
        title = extract_title(buf, lines),
        markdown = table.concat(lines, "\n"),
        baseDir = base_dir,
        line = line,
        totalLines = math.max(#lines, 1),
    })
end

local function push_cursor(buf)
    if not (server_port and buf and vim.api.nvim_buf_is_valid(buf)) then
        return
    end
    if vim.api.nvim_get_current_buf() ~= buf then
        return
    end
    local line = vim.api.nvim_win_get_cursor(0)[1]
    local total = math.max(vim.api.nvim_buf_line_count(buf), 1)
    post_json("/cursor", { line = line, totalLines = total })
end

local function schedule_update(buf)
    if update_timer then
        update_timer:stop()
        update_timer:close()
    end
    update_timer = vim.uv.new_timer()
    update_timer:start(
        120,
        0,
        vim.schedule_wrap(function()
            if update_timer then
                update_timer:close()
                update_timer = nil
            end
            push_content(buf)
        end)
    )
end

local function schedule_cursor(buf)
    if cursor_timer then
        cursor_timer:stop()
        cursor_timer:close()
    end
    cursor_timer = vim.uv.new_timer()
    cursor_timer:start(
        80,
        0,
        vim.schedule_wrap(function()
            if cursor_timer then
                cursor_timer:close()
                cursor_timer = nil
            end
            push_cursor(buf)
        end)
    )
end

local function attach_autocmds()
    vim.api.nvim_clear_autocmds({ group = augroup })
    vim.api.nvim_create_autocmd({ "TextChanged", "TextChangedI", "BufWritePost" }, {
        group = augroup,
        callback = function(ev)
            if ev.buf == preview_buf then
                schedule_update(ev.buf)
            end
        end,
    })
    vim.api.nvim_create_autocmd("BufEnter", {
        group = augroup,
        callback = function(ev)
            if vim.bo[ev.buf].filetype == "markdown" then
                preview_buf = ev.buf
                schedule_update(ev.buf)
            end
        end,
    })
    vim.api.nvim_create_autocmd({ "CursorMoved", "CursorMovedI" }, {
        group = augroup,
        callback = function(ev)
            if ev.buf == preview_buf then
                schedule_cursor(ev.buf)
            end
        end,
    })
    vim.api.nvim_create_autocmd("VimLeavePre", {
        group = augroup,
        callback = function()
            M.stop(true)
        end,
    })
end

function M.start()
    local buf = vim.api.nvim_get_current_buf()
    preview_buf = buf

    if server_job and server_port then
        push_content(buf)
        local url = ("http://127.0.0.1:%d"):format(server_port)
        vim.fn.jobstart({ "firefox", url }, { detach = true })
        return
    end

    local server_bin = vim.fn.expand("~/.local/bin/md-preview-server.mjs")
    if vim.fn.filereadable(server_bin) == 0 then
        vim.notify("No se encontró " .. server_bin, vim.log.levels.ERROR)
        return
    end

    server_job = vim.fn.jobstart({ "node", server_bin }, {
        stdout_buffered = false,
        on_stdout = function(_, data)
            if server_port then
                return
            end
            for _, line in ipairs(data or {}) do
                local p = line:match("PORT=(%d+)")
                if p then
                    server_port = tonumber(p)
                    vim.schedule(function()
                        attach_autocmds()
                        push_content(preview_buf)
                        local url = ("http://127.0.0.1:%d"):format(server_port)
                        local opener = vim.fn.executable("firefox") == 1 and "firefox" or "xdg-open"
                        vim.fn.jobstart({ opener, url }, { detach = true })
                        vim.notify("Preview Markdown activo en " .. url, vim.log.levels.INFO)
                    end)
                    break
                end
            end
        end,
        on_exit = function()
            server_job = nil
            server_port = nil
            vim.schedule(function()
                vim.api.nvim_clear_autocmds({ group = augroup })
            end)
        end,
    })
end

function M.stop(silent)
    vim.api.nvim_clear_autocmds({ group = augroup })
    if server_port then
        post_json("/shutdown", {})
    end
    if server_job then
        pcall(vim.fn.jobstop, server_job)
    end
    server_job = nil
    server_port = nil
    preview_buf = nil
    if not silent then
        vim.notify("Preview Markdown detenido", vim.log.levels.INFO)
    end
end

function M.toggle()
    if server_job and server_port then
        M.stop(false)
    else
        M.start()
    end
end

vim.api.nvim_create_user_command("MarkdownPreview", M.start, { desc = "Abrir vista previa Markdown en Firefox" })
vim.api.nvim_create_user_command("MarkdownPreviewStop", function() M.stop(false) end, { desc = "Detener vista previa Markdown" })
vim.api.nvim_create_user_command("MarkdownPreviewToggle", M.toggle, { desc = "Alternar vista previa Markdown en Firefox" })

vim.keymap.set("n", "<leader>mp", M.toggle, { desc = "Vista previa Markdown en Firefox" })

return M
