-- ============================================================================
-- Neovim Configuration — Fast, Beginner-Friendly & Gemini-Powered
-- Tailored for Debian 13 + Sway (Wayland) + Foot Terminal (JetBrains Mono)
-- ============================================================================

-- Set <Space> as the leader key BEFORE loading plugins
vim.g.mapleader = " "
vim.g.maplocalleader = " "

-- Load core settings, keymaps, and autocommands
require("config.options")
require("config.keymaps")
require("config.autocmds")
require("config.md_preview")

-- Bootstrap lazy.nvim plugin manager automatically
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not (vim.uv or vim.loop).fs_stat(lazypath) then
    local out = vim.fn.system({
        "git",
        "clone",
        "--filter=blob:none",
        "--branch=stable",
        "https://github.com/folke/lazy.nvim.git",
        lazypath,
    })
    if vim.v.shell_error ~= 0 then
        vim.api.nvim_echo({
            { "Error al clonar lazy.nvim:\n", "ErrorMsg" },
            { out, "WarningMsg" },
        }, true, {})
        return
    end
end
vim.opt.rtp:prepend(lazypath)

-- Load all plugin specs from lua/plugins/*.lua
require("lazy").setup({
    spec = {
        { import = "plugins" },
    },
    defaults = {
        lazy = false,
        version = false,
    },
    install = {
        colorscheme = { "kanagawa-dragon", "habamax" },
    },
    checker = {
        enabled = false, -- Manual updates via :Lazy (0 background overhead)
    },
    change_detection = {
        notify = false,
    },
    ui = {
        border = "rounded",
    },
})
