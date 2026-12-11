-- ============================================================================
-- Gemini AI Integration inside Neovim (CodeCompanion.nvim)
-- Works natively with GEMINI_API_KEY for Chat, Inline Edits & Code Actions.
-- (And for Google Account login without API key, use <leader>ag for Gemini CLI!)
-- ============================================================================
return {
    {
        "olimorris/codecompanion.nvim",
        dependencies = {
            "nvim-lua/plenary.nvim",
            "nvim-treesitter/nvim-treesitter",
        },
        cmd = {
            "CodeCompanion",
            "CodeCompanionChat",
            "CodeCompanionActions",
            "CodeCompanionCmd",
        },
        keys = {
            { "<leader>ac", "<cmd>CodeCompanionChat Toggle<CR>", mode = { "n", "v" }, desc = "Chat con Gemini" },
            { "<leader>aa", "<cmd>CodeCompanionActions<CR>", mode = { "n", "v" }, desc = "Acciones Gemini IA" },
            { "<leader>ai", ":CodeCompanion ", mode = { "n", "v" }, desc = "Editar código inline con Gemini" },
            { "<leader>ae", "<cmd>CodeCompanion /explain<CR>", mode = "v", desc = "Explicar código seleccionado" },
            { "<leader>af", "<cmd>CodeCompanion /fix<CR>", mode = "v", desc = "Corregir código seleccionado" },
        },
        opts = {
            opts = {
                language = "Spanish",
            },
            strategies = {
                chat = {
                    adapter = "gemini",
                },
                inline = {
                    adapter = "gemini",
                },
                cmd = {
                    adapter = "gemini",
                },
            },
            adapters = {
                http = {
                    gemini = function()
                        return require("codecompanion.adapters").extend("gemini", {
                            env = {
                                api_key = "GEMINI_API_KEY",
                            },
                            schema = {
                                model = {
                                    default = "gemini-2.5-flash",
                                },
                            },
                        })
                    end,
                },
            },
            display = {
                chat = {
                    window = {
                        layout = "vertical",
                        width = 0.38,
                    },
                },
            },
        },
    },
}
