-- ============================================================================
-- Editor Plugins: Telescope, Treesitter, Git, Autopairs, Comments & Terminal
-- ============================================================================
return {
    -- 1. Telescope: Instant Fuzzy Finder (Files, Live Grep, Buffers, Help)
    {
        "nvim-telescope/telescope.nvim",
        dependencies = { "nvim-lua/plenary.nvim" },
        cmd = "Telescope",
        keys = {
            { "<leader>ff", "<cmd>Telescope find_files<CR>", desc = "Buscar archivos" },
            { "<leader>fg", "<cmd>Telescope live_grep<CR>", desc = "Buscar texto (ripgrep)" },
            { "<leader>fb", "<cmd>Telescope buffers<CR>", desc = "Archivos abiertos" },
            { "<leader>fr", "<cmd>Telescope oldfiles<CR>", desc = "Archivos recientes" },
            { "<leader>fh", "<cmd>Telescope help_tags<CR>", desc = "Ayuda de Neovim" },
            { "<C-p>", "<cmd>Telescope find_files<CR>", desc = "Buscar archivos rápido" },
        },
        opts = {
            defaults = {
                prompt_prefix = "   ",
                selection_caret = " ❯ ",
                sorting_strategy = "ascending",
                layout_config = {
                    horizontal = { prompt_position = "top", preview_width = 0.55 },
                },
                file_ignore_patterns = { "node_modules", "%.git/", "__pycache__" },
            },
        },
    },

    -- 2. Treesitter: Accurate Syntax Highlighting & Smart Indentation
    {
        "nvim-treesitter/nvim-treesitter",
        build = ":TSUpdate",
        event = { "BufReadPost", "BufNewFile" },
        config = function()
            local parsers = {
                "bash", "c", "css", "html", "javascript", "json",
                "lua", "latex", "markdown", "markdown_inline", "python",
                "qmljs", "typescript", "vim", "vimdoc", "yaml",
            }
            local ok_old, configs = pcall(require, "nvim-treesitter.configs")
            if ok_old then
                configs.setup({
                    ensure_installed = parsers,
                    auto_install = true,
                    highlight = { enable = true },
                    indent = { enable = true },
                })
                return
            end
            -- nvim-treesitter main branch (Neovim 0.12+)
            local ok_new, ts = pcall(require, "nvim-treesitter")
            if ok_new and ts.setup then
                ts.setup({})
                vim.api.nvim_create_autocmd("FileType", {
                    callback = function(ev)
                        pcall(vim.treesitter.start, ev.buf)
                    end,
                })
            end
        end,
    },

    -- 3. GitSigns: Inline Git Diff Markers & Blame
    {
        "lewis6991/gitsigns.nvim",
        event = { "BufReadPost", "BufNewFile" },
        opts = {
            signs = {
                add = { text = "▎" },
                change = { text = "▎" },
                delete = { text = "" },
                topdelete = { text = "" },
                changedelete = { text = "▎" },
            },
            on_attach = function(bufnr)
                local gs = package.loaded.gitsigns
                local map = function(mode, l, r, desc)
                    vim.keymap.set(mode, l, r, { buffer = bufnr, desc = desc })
                end
                map("n", "]h", gs.next_hunk, "Siguiente cambio Git")
                map("n", "[h", gs.prev_hunk, "Cambio Git anterior")
                map("n", "<leader>gp", gs.preview_hunk, "Previsualizar cambio Git")
                map("n", "<leader>gr", gs.reset_hunk, "Deshacer cambio Git")
                map("n", "<leader>gb", gs.toggle_current_line_blame, "Mostrar autor de línea (Blame)")
            end,
        },
    },

    -- 4. Autopairs: Auto-close (), [], {}, ""
    {
        "windwp/nvim-autopairs",
        event = "InsertEnter",
        opts = { check_ts = true },
    },

    -- 5. Comment.nvim: Quick Commenting (gcc for line, gc in Visual mode)
    {
        "numToStr/Comment.nvim",
        event = { "BufReadPost", "BufNewFile" },
        opts = {},
    },

    -- 6. ToggleTerm: Floating Terminal + LazyGit + Integrated Gemini CLI!
    {
        "akinsho/toggleterm.nvim",
        version = "*",
        keys = {
            { "<C-\\>", "<cmd>ToggleTerm direction=float<CR>", desc = "Terminal flotante" },
            { "<leader>tt", "<cmd>ToggleTerm direction=float<CR>", desc = "Terminal flotante" },
            { "<leader>th", "<cmd>ToggleTerm direction=horizontal size=14<CR>", desc = "Terminal inferior" },
            { "<leader>gg", function() _G.toggle_lazygit() end, desc = "Abrir LazyGit" },
            { "<leader>ag", function() _G.toggle_gemini_cli() end, desc = "Abrir Gemini CLI (flotante)" },
        },
        config = function()
            require("toggleterm").setup({
                open_mapping = [[<C-\>]],
                direction = "float",
                shade_terminals = true,
                float_opts = {
                    border = "rounded",
                    width = function() return math.floor(vim.o.columns * 0.88) end,
                    height = function() return math.floor(vim.o.lines * 0.85) end,
                },
            })

            local Terminal = require("toggleterm.terminal").Terminal

            local lazygit = Terminal:new({
                cmd = "lazygit",
                hidden = true,
                direction = "float",
            })

            local gemini_cli = Terminal:new({
                cmd = "gemini",
                hidden = true,
                direction = "float",
                float_opts = {
                    border = "rounded",
                    title_pos = "center",
                },
            })

            _G.toggle_lazygit = function()
                lazygit:toggle()
            end

            _G.toggle_gemini_cli = function()
                gemini_cli:toggle()
            end
        end,
    },
}
