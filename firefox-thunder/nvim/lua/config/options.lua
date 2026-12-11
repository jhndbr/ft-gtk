-- ============================================================================
-- Core Editor Options (Friendly, Modern & Wayland-Native)
-- ============================================================================
local opt = vim.opt

-- Line numbers
opt.number = true
opt.relativenumber = true
opt.cursorline = true
opt.signcolumn = "yes"

-- Indentation (4 spaces default; 2 spaces for web/lua/qml via autocmds)
opt.tabstop = 4
opt.shiftwidth = 4
opt.softtabstop = 4
opt.expandtab = true
opt.smartindent = true
opt.autoindent = true

-- Search
opt.ignorecase = true
opt.smartcase = true
opt.hlsearch = true
opt.incsearch = true

-- Appearance & Terminal
opt.termguicolors = true
opt.wrap = false
opt.scrolloff = 8
opt.sidescrolloff = 8
opt.showmode = false -- Shown cleanly in Lualine
opt.laststatus = 3   -- Global statusline
opt.pumheight = 10
opt.fillchars = { eob = " " }

-- Ergonomics & Mouse
opt.mouse = "a"
opt.clipboard = "unnamedplus" -- Native Wayland clipboard via wl-copy / wl-paste
opt.splitright = true
opt.splitbelow = true
opt.confirm = true -- Ask to save before closing unsaved buffers

-- Performance & Persistent Undo
opt.updatetime = 250
opt.timeoutlen = 350 -- Fast which-key popup
opt.undofile = true
opt.swapfile = false
opt.backup = false

-- Better completion experience
opt.completeopt = { "menu", "menuone", "noselect" }
