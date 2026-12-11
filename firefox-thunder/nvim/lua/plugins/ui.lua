-- ============================================================================
-- UI Plugins: Ryoku Sumi × Kanagawa Dragon (Pitch Black + Lavender for Kitty)
-- ============================================================================
return {
    -- 1. Colorscheme: Kanagawa Dragon tuned to Ryoku Sumi (#000000 + #b888c2)
    {
        "rebelot/kanagawa.nvim",
        priority = 1000,
        config = function()
            require("kanagawa").setup({
                compile = false,
                transparent = false,
                dimInactive = false,
                theme = "dragon",
                background = {
                    dark = "dragon",
                    light = "lotus",
                },
                colors = {
                    theme = {
                        all = {
                            ui = {
                                bg_gutter = "none",
                            },
                        },
                    },
                },
                overrides = function()
                    local bg       = "#000000"
                    local bg_sub   = "#08080c"
                    local bg_float = "#0c0b11"
                    local bg_hi    = "#14121b"
                    local bg_sel   = "#301934"
                    local border   = "#2c2438"
                    local fg       = "#e6e0eb"
                    local fg_dim   = "#9a91a8"
                    local fg_muted = "#554d63"
                    local lav      = "#b888c2"
                    local lav_hi   = "#cfa0db"
                    local blue     = "#87afd7"
                    local sage     = "#87af87"
                    local gold     = "#d7af87"
                    local rose     = "#d7879f"
                    local teal     = "#87afaf"

                    return {
                        -- Seamless pitch-black canvas matching Kitty
                        Normal               = { bg = bg, fg = fg },
                        NormalNC             = { bg = bg, fg = fg },
                        SignColumn           = { bg = bg },
                        FoldColumn           = { bg = bg, fg = fg_muted },
                        EndOfBuffer          = { bg = bg, fg = bg },
                        LineNr               = { bg = bg, fg = fg_muted },
                        CursorLine           = { bg = bg_sub },
                        CursorLineNr         = { bg = bg_sub, fg = lav_hi, bold = true },
                        WinSeparator         = { fg = border, bg = bg },
                        VertSplit            = { fg = border, bg = bg },
                        Visual               = { bg = bg_sel },
                        Search               = { bg = "#3d2448", fg = "#f5effa" },
                        IncSearch            = { bg = lav, fg = bg, bold = true },
                        CurSearch            = { bg = lav_hi, fg = bg, bold = true },
                        MatchParen           = { bg = "#2a1e33", fg = lav_hi, bold = true },

                        -- Floats, Menus & Popups
                        NormalFloat          = { bg = bg_float, fg = fg },
                        FloatBorder          = { bg = bg_float, fg = border },
                        FloatTitle           = { bg = bg_float, fg = lav_hi, bold = true },
                        Pmenu                = { bg = bg_float, fg = fg },
                        PmenuSel             = { bg = bg_sel, fg = "#f5effa", bold = true },
                        PmenuSbar            = { bg = bg_sub },
                        PmenuThumb           = { bg = "#3c314c" },

                        -- Telescope
                        TelescopeNormal        = { bg = bg_float, fg = fg },
                        TelescopeBorder        = { bg = bg_float, fg = border },
                        TelescopeTitle         = { bg = bg_float, fg = lav_hi, bold = true },
                        TelescopePromptNormal  = { bg = bg_hi, fg = fg },
                        TelescopePromptBorder  = { bg = bg_hi, fg = lav },
                        TelescopePromptPrefix  = { bg = bg_hi, fg = lav_hi, bold = true },
                        TelescopeResultsNormal = { bg = bg_float, fg = fg },
                        TelescopePreviewNormal = { bg = bg_sub, fg = fg },
                        TelescopeSelection     = { bg = bg_sel, fg = "#f5effa", bold = true },
                        TelescopeMatching      = { fg = lav_hi, bold = true },

                        -- Neo-tree
                        NeoTreeNormal          = { bg = bg, fg = fg },
                        NeoTreeNormalNC        = { bg = bg, fg = fg },
                        NeoTreeEndOfBuffer     = { bg = bg, fg = bg },
                        NeoTreeWinSeparator    = { bg = bg, fg = border },
                        NeoTreeCursorLine      = { bg = bg_hi },
                        NeoTreeDirectoryName   = { fg = fg },
                        NeoTreeDirectoryIcon   = { fg = lav },
                        NeoTreeRootName        = { fg = lav_hi, bold = true },

                        -- Which-Key & Indent Guides
                        WhichKeyNormal         = { bg = bg_float },
                        WhichKeyBorder         = { bg = bg_float, fg = border },
                        WhichKeyGroup          = { fg = lav_hi },
                        WhichKey               = { fg = blue, bold = true },
                        WhichKeyDesc           = { fg = fg },
                        IblIndent              = { fg = "#17141f" },
                        IblScope               = { fg = "#4b3859" },

                        -- Alpha Dashboard
                        AlphaHeader            = { fg = lav, bold = true },
                        AlphaButtons           = { fg = fg },
                        AlphaShortcut          = { fg = lav_hi, bold = true },
                        AlphaFooter            = { fg = fg_dim, italic = true },

                        -- Markdown syntax highlights (clean writing in Neovim; visual render is in Firefox)
                        ["@markup.heading.1.markdown"] = { fg = lav_hi, bold = true },
                        ["@markup.heading.2.markdown"] = { fg = blue, bold = true },
                        ["@markup.heading.3.markdown"] = { fg = sage, bold = true },
                        ["@markup.heading.4.markdown"] = { fg = gold, bold = true },
                        ["@markup.heading.5.markdown"] = { fg = rose, bold = true },
                        ["@markup.heading.6.markdown"] = { fg = teal, bold = true },
                        ["@markup.strong.markdown_inline"] = { fg = "#f5effa", bold = true },
                        ["@markup.italic.markdown_inline"] = { fg = "#d8cce0", italic = true },
                        ["@markup.raw.markdown_inline"]    = { bg = bg_hi, fg = "#d9c2e6" },
                        ["@markup.link.label.markdown_inline"] = { fg = blue, underline = true },
                        ["@markup.link.url.markdown_inline"]   = { fg = fg_dim },
                    }
                end,
            })
            vim.cmd.colorscheme("kanagawa-dragon")
        end,
    },

    -- 2. Nerd Font Icons
    { "nvim-tree/nvim-web-devicons", lazy = true },

    -- 3. Which-Key: Interactive shortcut guide when pressing <Space>
    {
        "folke/which-key.nvim",
        event = "VeryLazy",
        opts = {
            delay = 250,
            preset = "modern",
            spec = {
                { "<leader>a", group = "Gemini IA" },
                { "<leader>c", group = "Código / LSP" },
                { "<leader>f", group = "Buscar (Telescope)" },
                { "<leader>g", group = "Git" },
                { "<leader>m", group = "Markdown (Firefox)" },
                { "<leader>s", group = "Dividir Paneles" },
                { "<leader>t", group = "Terminal" },
            },
        },
    },

    -- 4. Neo-tree: Visual File Explorer Sidebar (<leader>e or Ctrl+n)
    {
        "nvim-neo-tree/neo-tree.nvim",
        branch = "v3.x",
        cmd = "Neotree",
        dependencies = {
            "nvim-lua/plenary.nvim",
            "nvim-tree/nvim-web-devicons",
            "MunifTanjim/nui.nvim",
        },
        keys = {
            { "<leader>e", "<cmd>Neotree toggle<CR>", desc = "Abrir/cerrar explorador de archivos" },
            { "<C-n>", "<cmd>Neotree toggle<CR>", desc = "Abrir/cerrar explorador de archivos" },
        },
        opts = {
            close_if_last_window = true,
            filesystem = {
                follow_current_file = { enabled = true },
                use_libuv_file_watcher = true,
                filtered_items = {
                    hide_dotfiles = false,
                    hide_gitignored = false,
                    hide_by_name = { ".git", "node_modules", "__pycache__" },
                },
            },
            window = {
                width = 30,
                mappings = {
                    ["<space>"] = "none",
                },
            },
        },
    },

    -- 5. Bufferline: Clean Top Tabs for Open Files (Ryoku Black & Lavender)
    {
        "akinsho/bufferline.nvim",
        version = "*",
        dependencies = { "nvim-tree/nvim-web-devicons" },
        event = "VeryLazy",
        opts = {
            options = {
                mode = "buffers",
                diagnostics = "nvim_lsp",
                separator_style = "thin",
                show_buffer_close_icons = true,
                show_close_icon = false,
                indicator = { style = "icon", icon = "▎" },
                offsets = {
                    {
                        filetype = "neo-tree",
                        text = "ARCHIVOS",
                        text_align = "center",
                        separator = true,
                    },
                },
            },
            highlights = {
                fill               = { bg = "#000000" },
                background         = { bg = "#060609", fg = "#7e758c" },
                buffer_visible     = { bg = "#0d0c12", fg = "#b9b0c7" },
                buffer_selected    = { bg = "#14121b", fg = "#f2ecf5", bold = true, italic = false },
                indicator_selected = { bg = "#14121b", fg = "#b888c2" },
                separator          = { bg = "#060609", fg = "#1e1928" },
                separator_selected = { bg = "#14121b", fg = "#1e1928" },
                close_button       = { bg = "#060609", fg = "#6e667c" },
                close_button_selected = { bg = "#14121b", fg = "#b888c2" },
                modified_selected  = { bg = "#14121b", fg = "#d7af87" },
            },
        },
    },

    -- 6. Lualine: Fast, Minimal Statusline (Ryoku Sumi Palette)
    {
        "nvim-lualine/lualine.nvim",
        dependencies = { "nvim-tree/nvim-web-devicons" },
        event = "VeryLazy",
        opts = function()
            local ryoku_theme = {
                normal = {
                    a = { bg = "#b888c2", fg = "#000000", gui = "bold" },
                    b = { bg = "#14121b", fg = "#e6e0eb" },
                    c = { bg = "#050508", fg = "#9a91a8" },
                },
                insert = {
                    a = { bg = "#87af87", fg = "#000000", gui = "bold" },
                    b = { bg = "#14121b", fg = "#e6e0eb" },
                    c = { bg = "#050508", fg = "#9a91a8" },
                },
                visual = {
                    a = { bg = "#d7af87", fg = "#000000", gui = "bold" },
                    b = { bg = "#14121b", fg = "#e6e0eb" },
                    c = { bg = "#050508", fg = "#9a91a8" },
                },
                replace = {
                    a = { bg = "#d75f5f", fg = "#000000", gui = "bold" },
                    b = { bg = "#14121b", fg = "#e6e0eb" },
                    c = { bg = "#050508", fg = "#9a91a8" },
                },
                command = {
                    a = { bg = "#87afd7", fg = "#000000", gui = "bold" },
                    b = { bg = "#14121b", fg = "#e6e0eb" },
                    c = { bg = "#050508", fg = "#9a91a8" },
                },
                inactive = {
                    a = { bg = "#0b0b0f", fg = "#6e667c" },
                    b = { bg = "#0b0b0f", fg = "#6e667c" },
                    c = { bg = "#050508", fg = "#554d63" },
                },
            }

            return {
                options = {
                    theme = ryoku_theme,
                    globalstatus = true,
                    component_separators = { left = "·", right = "·" },
                    section_separators = { left = "", right = "" },
                },
                sections = {
                    lualine_a = { "mode" },
                    lualine_b = { "branch", "diff", "diagnostics" },
                    lualine_c = { { "filename", path = 1 } },
                    lualine_x = { "encoding", "filetype" },
                    lualine_y = { "progress" },
                    lualine_z = { "location" },
                },
            }
        end,
    },

    -- 7. Indent Guides
    {
        "lukas-reineke/indent-blankline.nvim",
        main = "ibl",
        event = { "BufReadPost", "BufNewFile" },
        opts = {
            indent = { char = "│" },
            scope = { enabled = true, show_start = false, show_end = false },
        },
    },

    -- 8. Clean Start Dashboard (Alpha)
    {
        "goolord/alpha-nvim",
        event = "VimEnter",
        dependencies = { "nvim-tree/nvim-web-devicons" },
        config = function()
            local alpha = require("alpha")
            local dashboard = require("alpha.themes.dashboard")

            dashboard.section.header.val = {
                "                                                     ",
                "  ███╗   ██╗███████╗ ██████╗ ██╗   ██╗██╗███╗   ███╗ ",
                "  ████╗  ██║██╔════╝██╔═══██╗██║   ██║██║████╗ ████║ ",
                "  ██╔██╗ ██║█████╗  ██║   ██║██║   ██║██║██╔████╔██║ ",
                "  ██║╚██╗██║██╔══╝  ██║   ██║╚██╗ ██╔╝██║██║╚██╔╝██║ ",
                "  ██║ ╚████║███████╗╚██████╔╝ ╚████╔╝ ██║██║ ╚═╝ ██║ ",
                "  ╚═╝  ╚═══╝╚══════╝ ╚═════╝   ╚═══╝  ╚═╝╚═╝     ╚═╝ ",
                "            Sway · Kitty · Ryoku · Joplin            ",
            }
            dashboard.section.header.opts.hl = "AlphaHeader"

            dashboard.section.buttons.val = {
                dashboard.button("f", "󰈞  Buscar archivo", "<cmd>Telescope find_files<CR>"),
                dashboard.button("g", "󰊄  Buscar texto en proyecto", "<cmd>Telescope live_grep<CR>"),
                dashboard.button("r", "󰋚  Archivos recientes", "<cmd>Telescope oldfiles<CR>"),
                dashboard.button("e", "󰙅  Explorador de archivos", "<cmd>Neotree toggle<CR>"),
                dashboard.button("a", "󰚩  Abrir Gemini CLI", "<cmd>lua require('lazy').load({ plugins = { 'toggleterm.nvim' } }); _G.toggle_gemini_cli()<CR>"),
                dashboard.button("n", "󰈔  Nuevo archivo", "<cmd>ene <BAR> startinsert<CR>"),
                dashboard.button("q", "󰅚  Salir", "<cmd>qa<CR>"),
            }
            for _, btn in ipairs(dashboard.section.buttons.val) do
                btn.opts.hl = "AlphaButtons"
                btn.opts.hl_shortcut = "AlphaShortcut"
            end

            dashboard.section.footer.val = "Tip: <Espacio> para atajos · <Espacio>mp abre vista previa Markdown en Firefox"
            dashboard.section.footer.opts.hl = "AlphaFooter"
            alpha.setup(dashboard.opts)
        end,
    },
}
