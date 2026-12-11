# Ryoku Dotfiles — Firefox, Thunderbird, Kitty, Joplin CLI & Neovim

Configuración replicable con estética **Ryoku Sumi (Negro `#000000` + Lavanda `#b888c2`)** pensada para **Wayland / Sway**.

## Contenido

- `firefox/` — Tema Ryoku Black & Purple (`userChrome.css`, `userContent.css`, `user.js`).
- `thunderbird/` — Tema Ryoku Sumi pulido para Thunderbird (`userChrome.css`, `userContent.css`, `user.js`).
- `kitty/` — Configuración monocromática `#000000` (`kitty.conf`) + wrapper `minimal-term.sh` para Sway.
- `joplin-cli/` — Configuración de Joplin CLI (`settings.json`, editor `nvim`, sincronización OneDrive) + parche automático contra cuelgues por imágenes base64 en vista previa.
- `nvim/` — Configuración de Neovim (Kanagawa Dragon afinado a `#000000` + lavanda, LSP, Telescope, Neo-tree, copiar/pegar cómodo con `Ctrl+C`/`Ctrl+V`/`Ctrl+A`/`Ctrl+Z`, navegación suave en Markdown).
- `md-preview/` — Servidor local y assets **100% offline** (`Marked`, `KaTeX` + fuentes, `Mermaid`, `Highlight.js`) para visualizar notas `.md` y adjuntos `:/id` de Joplin en vivo desde **Firefox** (`<Espacio> mp`).
- `joplin/` y `ex-thunderbird/` — Respaldos de configuraciones anteriores (Joplin Desktop y Rekindle).

## Instalación en una PC nueva (Arch Linux)

1. Instalar paquetes base:
   ```bash
   sudo pacman -S firefox thunderbird kitty neovim tree-sitter-cli nodejs npm python git ripgrep fd wl-clipboard
   ```

2. Instalar **Joplin CLI** (compatible con npm 12 / Arch):
   ```bash
   SHARP_IGNORE_GLOBAL_LIBVIPS=1 NPM_CONFIG_PREFIX="$HOME/.joplin-bin" npm install -g joplin --allow-scripts=keytar,sharp,sqlite3
   mkdir -p "$HOME/.local/bin"
   ln -sf "$HOME/.joplin-bin/bin/joplin" "$HOME/.local/bin/joplin"
   ln -sf "$HOME/.joplin-bin/bin/joplin" "$HOME/.local/bin/joplin-cli"
   ```

3. Aplicar toda la configuración:
   ```bash
   ./apply.sh
   ```
   O por componente:
   ```bash
   ./apply.sh --firefox
   ./apply.sh --thunderbird
   ./apply.sh --kitty
   ./apply.sh --joplin-cli
   ./apply.sh --nvim
   ./apply.sh --md-preview
   ```

4. Sincronizar notas en Joplin CLI:
   ```bash
   joplin sync
   ```
   *(Si migrás desde Joplin Desktop en la misma PC, podés copiar `~/.config/joplin-desktop/database.sqlite` y `resources/` hacia `~/.config/joplin/`.)*

## Atajos clave

### Joplin CLI (`joplin`)
- `Tab` / `Shift + Tab`: cambiar de panel (libretas / notas / vista previa).
- `z`: expandir `[+]` / colapsar `[-]` sub-libretas.
- `Enter`: abrir la nota seleccionada en `nvim`.
- `:sync`: sincronizar con OneDrive.

### Neovim + Preview en Firefox
- `<Espacio> mp` (o `:MarkdownPreview`): abrir/cerrar vista previa en vivo en **Firefox** (KaTeX, Mermaid con zoom al hacer clic, imágenes `:/id` de Joplin, scroll sincronizado, botón copiar en código).
- `Ctrl + S`: guardar · `<Espacio> q`: cerrar y volver a Joplin.
- `Ctrl + C` (Visual) / `Ctrl + V` (Insertar/Visual) / `Ctrl + A` / `Ctrl + Z`: copiar, pegar, seleccionar todo, deshacer.
- `<Espacio>`: menú `which-key` con todos los atajos.
