-- ============================================================================
-- Intuitive Keymaps (Familiar Shortcuts + Clean <Space> Leader Workflow)
-- ============================================================================
local map = vim.keymap.set

-- Clear search highlight with Esc
map("n", "<Esc>", "<cmd>nohlsearch<CR>", { desc = "Limpiar resaltado de búsqueda" })

-- Save & Quit (Ctrl+S works in Normal, Insert & Visual modes!)
map({ "n", "i", "v" }, "<C-s>", "<cmd>w<CR><Esc>", { desc = "Guardar archivo" })
map("n", "<leader>w", "<cmd>w<CR>", { desc = "Guardar archivo" })
map("n", "<leader>q", "<cmd>q<CR>", { desc = "Cerrar ventana" })
map("n", "<leader>Q", "<cmd>qa<CR>", { desc = "Salir de Neovim" })

-- Ergonomic Copy / Paste / Undo / Select All (Wayland clipboard)
map({ "v", "x" }, "<C-c>", '"+y', { desc = "Copiar selección al portapapeles" })
map("i", "<C-v>", "<C-r><C-p>+", { desc = "Pegar desde portapapeles" })
map("x", "<C-v>", '"_d"+P', { desc = "Reemplazar selección con portapapeles" })
map("n", "<C-a>", "ggVG", { desc = "Seleccionar todo el documento" })
map("n", "<C-z>", "u", { desc = "Deshacer" })
map("i", "<C-z>", "<C-o>u", { desc = "Deshacer" })

-- Window / Split navigation (Ctrl + h/j/k/l)
map("n", "<C-h>", "<C-w>h", { desc = "Ir a panel izquierdo" })
map("n", "<C-j>", "<C-w>j", { desc = "Ir a panel inferior" })
map("n", "<C-k>", "<C-w>k", { desc = "Ir a panel superior" })
map("n", "<C-l>", "<C-w>l", { desc = "Ir a panel derecho" })

-- Resize splits with Ctrl + Arrows
map("n", "<C-Up>", "<cmd>resize +2<CR>", { desc = "Aumentar alto de panel" })
map("n", "<C-Down>", "<cmd>resize -2<CR>", { desc = "Reducir alto de panel" })
map("n", "<C-Left>", "<cmd>vertical resize -2<CR>", { desc = "Reducir ancho de panel" })
map("n", "<C-Right>", "<cmd>vertical resize +2<CR>", { desc = "Aumentar ancho de panel" })

-- Splits
map("n", "<leader>sv", "<cmd>vsplit<CR>", { desc = "Dividir verticalmente" })
map("n", "<leader>sh", "<cmd>split<CR>", { desc = "Dividir horizontalmente" })

-- Buffer / Tab navigation (Shift+H / Shift+L)
map("n", "<S-h>", "<cmd>bprevious<CR>", { desc = "Pestaña anterior" })
map("n", "<S-l>", "<cmd>bnext<CR>", { desc = "Pestaña siguiente" })
map("n", "<leader>x", "<cmd>bdelete<CR>", { desc = "Cerrar pestaña actual" })

-- Move lines up / down with Alt+j / Alt+k (just like VS Code!)
map("n", "<A-j>", "<cmd>m .+1<CR>==", { desc = "Mover línea abajo" })
map("n", "<A-k>", "<cmd>m .-2<CR>==", { desc = "Mover línea arriba" })
map("v", "<A-j>", ":m '>+1<CR>gv=gv", { desc = "Mover bloque abajo" })
map("v", "<A-k>", ":m '<-2<CR>gv=gv", { desc = "Mover bloque arriba" })

-- Stay in visual mode when indenting
map("v", "<", "<gv", { desc = "Quitar sangría" })
map("v", ">", ">gv", { desc = "Agregar sangría" })

-- Better paste in visual mode (don't overwrite clipboard)
map("x", "p", '"_dP', { desc = "Pegar sin perder portapapeles" })

-- Diagnostics quick navigation
map("n", "[d", function() vim.diagnostic.jump({ count = -1, float = true }) end, { desc = "Error anterior" })
map("n", "]d", function() vim.diagnostic.jump({ count = 1, float = true }) end, { desc = "Siguiente error" })
map("n", "<leader>cd", vim.diagnostic.open_float, { desc = "Ver detalle del error" })

-- Quick exit from terminal mode with Esc
map("t", "<Esc><Esc>", "<C-\\><C-n>", { desc = "Salir de modo terminal" })
