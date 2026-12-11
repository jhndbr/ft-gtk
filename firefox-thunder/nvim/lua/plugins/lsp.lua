-- ============================================================================
-- LSP, Autocompletion (nvim-cmp), Snippets & Auto-Formatting (Conform)
-- Clean Neovim 0.11/0.12 native LSP setup (zero deprecation warnings)
-- ============================================================================
return {
    -- 1. Mason: Automatic LSP / Formatter Installer (:Mason)
    {
        "williamboman/mason.nvim",
        cmd = "Mason",
        opts = {
            ui = {
                border = "rounded",
                icons = {
                    package_installed = "✓",
                    package_pending = "➜",
                    package_uninstalled = "✗",
                },
            },
        },
    },

    -- 2. LSP Configuration + Mason Bridge
    {
        "neovim/nvim-lspconfig",
        event = { "BufReadPre", "BufNewFile" },
        dependencies = {
            "williamboman/mason.nvim",
            "williamboman/mason-lspconfig.nvim",
            "hrsh7th/cmp-nvim-lsp",
        },
        config = function()
            local capabilities = require("cmp_nvim_lsp").default_capabilities()

            -- Global LSP capabilities for all servers (Neovim 0.11+ native API)
            vim.lsp.config("*", {
                capabilities = capabilities,
            })

            -- Lua LS: recognize Neovim `vim` global cleanly
            vim.lsp.config("lua_ls", {
                settings = {
                    Lua = {
                        diagnostics = { globals = { "vim" } },
                        workspace = { checkThirdParty = false },
                        telemetry = { enable = false },
                    },
                },
            })

            -- Auto-install common language servers in background via Mason
            require("mason-lspconfig").setup({
                ensure_installed = {
                    "lua_ls",
                    "pyright",
                    "ts_ls",
                    "html",
                    "cssls",
                    "jsonls",
                    "bashls",
                },
                automatic_enable = true,
            })

            -- Clean diagnostic appearance
            vim.diagnostic.config({
                virtual_text = { prefix = "●", spacing = 2 },
                underline = true,
                update_in_insert = false,
                severity_sort = true,
                float = { border = "rounded", source = true },
            })

            -- Attach helpful keymaps whenever an LSP starts on a buffer
            vim.api.nvim_create_autocmd("LspAttach", {
                callback = function(ev)
                    local map = function(mode, lhs, rhs, desc)
                        vim.keymap.set(mode, lhs, rhs, { buffer = ev.buf, desc = desc })
                    end
                    map("n", "gd", vim.lsp.buf.definition, "Ir a definición")
                    map("n", "gD", vim.lsp.buf.declaration, "Ir a declaración")
                    map("n", "gr", "<cmd>Telescope lsp_references<CR>", "Ver referencias")
                    map("n", "K", vim.lsp.buf.hover, "Documentación rápida")
                    map("n", "<leader>cr", vim.lsp.buf.rename, "Renombrar símbolo")
                    map({ "n", "v" }, "<leader>ca", vim.lsp.buf.code_action, "Acciones de código (Quick Fix)")
                end,
            })
        end,
    },

    -- 3. Autocompletion (nvim-cmp + LuaSnip + VS Code Snippets)
    {
        "hrsh7th/nvim-cmp",
        event = "InsertEnter",
        dependencies = {
            "hrsh7th/cmp-nvim-lsp",
            "hrsh7th/cmp-buffer",
            "hrsh7th/cmp-path",
            "L3MON4D3/LuaSnip",
            "saadparwaiz1/cmp_luasnip",
            "rafamadriz/friendly-snippets",
        },
        config = function()
            local cmp = require("cmp")
            local luasnip = require("luasnip")
            require("luasnip.loaders.from_vscode").lazy_load()

            cmp.setup({
                snippet = {
                    expand = function(args)
                        luasnip.lsp_expand(args.body)
                    end,
                },
                window = {
                    completion = cmp.config.window.bordered(),
                    documentation = cmp.config.window.bordered(),
                },
                mapping = cmp.mapping.preset.insert({
                    ["<C-Space>"] = cmp.mapping.complete(),
                    ["<C-e>"] = cmp.mapping.abort(),
                    ["<CR>"] = cmp.mapping.confirm({ select = true }),
                    ["<Tab>"] = cmp.mapping(function(fallback)
                        if cmp.visible() then
                            cmp.select_next_item()
                        elseif luasnip.expand_or_jumpable() then
                            luasnip.expand_or_jump()
                        else
                            fallback()
                        end
                    end, { "i", "s" }),
                    ["<S-Tab>"] = cmp.mapping(function(fallback)
                        if cmp.visible() then
                            cmp.select_prev_item()
                        elseif luasnip.jumpable(-1) then
                            luasnip.jump(-1)
                        else
                            fallback()
                        end
                    end, { "i", "s" }),
                }),
                sources = cmp.config.sources({
                    { name = "nvim_lsp" },
                    { name = "luasnip" },
                    { name = "path" },
                }, {
                    { name = "buffer" },
                }),
            })
        end,
    },

    -- 4. Code Formatting (Conform)
    {
        "stevearc/conform.nvim",
        event = { "BufWritePre" },
        cmd = { "ConformInfo" },
        keys = {
            {
                "<leader>cf",
                function()
                    require("conform").format({ async = true, lsp_format = "fallback" })
                end,
                desc = "Formatear código",
            },
        },
        opts = {
            format_on_save = false, -- Manual via <leader>cf so beginners aren't surprised
            formatters_by_ft = {
                lua = { "stylua" },
                python = { "ruff_format", "black", stop_after_first = true },
                javascript = { "prettier" },
                typescript = { "prettier" },
                html = { "prettier" },
                css = { "prettier" },
                json = { "prettier" },
                sh = { "shfmt" },
            },
        },
    },
}
