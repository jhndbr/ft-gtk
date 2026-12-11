#!/usr/bin/env bash
# Aplica la apariencia Ryoku (Black & Purple) y configuraciones a:
# Firefox, Thunderbird, Kitty, Joplin CLI (+ parche base64), Neovim (+ preview Markdown en Firefox) y Joplin Desktop.
#
# Uso:
#   ./apply.sh                                    # Auto-detecta y aplica todo
#   ./apply.sh --firefox [RUTA_PERFIL]            # Solo Firefox
#   ./apply.sh --thunderbird [RUTA_PERFIL]        # Solo Thunderbird/Betterbird
#   ./apply.sh --kitty [RUTA_CONFIG]              # Solo Kitty (+ minimal-term.sh si existe)
#   ./apply.sh --joplin [RUTA_CONFIG]             # Solo Joplin Desktop (legacy)
#   ./apply.sh --joplin-cli [RUTA_CONFIG]         # Solo Joplin CLI (+ parche vista previa)
#   ./apply.sh --nvim [RUTA_CONFIG]               # Solo Neovim (+ preview Markdown en Firefox)
#   ./apply.sh --md-preview                       # Solo servidor/assets offline del preview Markdown

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

DO_FF=0
DO_TB=0
DO_KITTY=0
DO_JP=0
DO_JP_CLI=0
DO_NVIM=0
DO_MDPREV=0
AUTO_MODE=0
FF_PROFILE=""
TB_PROFILE=""
KITTY_DIR=""
JP_DIR=""
JP_CLI_DIR=""
NVIM_DIR=""

usage() {
  cat <<'EOF'
Uso: ./apply.sh [opciones]
  (sin opciones)               Auto-detecta y aplica Firefox, Thunderbird, Kitty, Joplin CLI y Neovim (+ preview Firefox)
  --firefox [RUTA_PERFIL]      Aplica solo a Firefox (o a la ruta indicada)
  --thunderbird [RUTA_PERFIL]  Aplica solo a Thunderbird/Betterbird (o a la ruta indicada)
  --kitty [RUTA_CONFIG]        Aplica solo a Kitty (y actualiza ~/.local/bin/minimal-term.sh si existe)
  --joplin [RUTA_CONFIG]       Aplica solo a Joplin Desktop (si todavía lo usás)
  --joplin-cli [RUTA_CONFIG]   Aplica solo a Joplin CLI (+ parche de vista previa base64)
  --nvim [RUTA_CONFIG]         Aplica solo a Neovim (+ instala preview Markdown offline para Firefox)
  --md-preview                 Instala solo el servidor y assets offline del preview Markdown en Firefox
  -h, --help                   Muestra esta ayuda
EOF
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --firefox)
      DO_FF=1
      if [[ $# -gt 1 && "${2:-}" != --* ]]; then FF_PROFILE="$2"; shift; fi
      ;;
    --thunderbird)
      DO_TB=1
      if [[ $# -gt 1 && "${2:-}" != --* ]]; then TB_PROFILE="$2"; shift; fi
      ;;
    --kitty)
      DO_KITTY=1
      if [[ $# -gt 1 && "${2:-}" != --* ]]; then KITTY_DIR="$2"; shift; fi
      ;;
    --joplin)
      DO_JP=1
      if [[ $# -gt 1 && "${2:-}" != --* ]]; then JP_DIR="$2"; shift; fi
      ;;
    --joplin-cli)
      DO_JP_CLI=1
      if [[ $# -gt 1 && "${2:-}" != --* ]]; then JP_CLI_DIR="$2"; shift; fi
      ;;
    --nvim)
      DO_NVIM=1
      if [[ $# -gt 1 && "${2:-}" != --* ]]; then NVIM_DIR="$2"; shift; fi
      ;;
    --md-preview)
      DO_MDPREV=1
      ;;
    -h|--help)
      usage; exit 0
      ;;
    *)
      echo "Opción desconocida: $1" >&2; usage; exit 1
      ;;
  esac
  shift
done

if [[ $DO_FF -eq 0 && $DO_TB -eq 0 && $DO_KITTY -eq 0 && $DO_JP -eq 0 && $DO_JP_CLI -eq 0 && $DO_NVIM -eq 0 && $DO_MDPREV -eq 0 ]]; then
  AUTO_MODE=1
  DO_FF=1
  DO_TB=1
  DO_KITTY=1
  DO_JP_CLI=1
  DO_NVIM=1
  DO_MDPREV=1
fi

find_profile() {
  local base ini p
  for base in "$@"; do
    ini="$base/profiles.ini"
    [[ -f "$ini" ]] || continue
    p="$(awk -F= '/^\[Install/{f=1; next} /^\[/{f=0} f && /^Default=/{print $2; exit}' "$ini")"
    if [[ -z "$p" ]]; then
      p="$(awk -F= '/^\[Profile/{p=""} /^Path=/{p=$2} /^Default=1/{if(p!=""){print p; exit}}' "$ini")"
    fi
    if [[ -n "$p" ]]; then
      if [[ "$p" = /* ]]; then
        [[ -d "$p" ]] && { echo "$p"; return 0; }
      else
        [[ -d "$base/$p" ]] && { echo "$base/$p"; return 0; }
      fi
    fi
  done
  return 1
}

merge_user_js() {
  local src="$1" dst="$2" marker="$3"
  if [[ ! -f "$dst" ]]; then
    {
      echo "// BEGIN $marker"
      cat "$src"
      echo "// END $marker"
    } > "$dst"
    return
  fi

  local tmp
  tmp="$(mktemp)"
  awk -v b="// BEGIN $marker" -v e="// END $marker" '
    $0 == b { skip=1; next }
    $0 == e { skip=0; next }
    !skip { print }
  ' "$dst" > "$tmp"

  {
    grep -vxFf "$src" "$tmp" || true
    echo "// BEGIN $marker"
    cat "$src"
    echo "// END $marker"
  } > "$dst"
  rm -f "$tmp"
}

apply_firefox() {
  local profile="$FF_PROFILE"
  if [[ -z "$profile" ]]; then
    profile="$(find_profile \
      "${XDG_CONFIG_HOME:-$HOME/.config}/mozilla/firefox" \
      "$HOME/.mozilla/firefox" \
      "$HOME/.var/app/org.mozilla.firefox/.mozilla/firefox" \
      "$HOME/.var/app/org.mozilla.firefox/config/mozilla/firefox" || true)"
  fi

  if [[ -z "$profile" || ! -d "$profile" ]]; then
    echo "[firefox] No se encontró perfil. Pasá la ruta con --firefox /ruta/al/perfil" >&2
    [[ $AUTO_MODE -eq 1 ]] && return 0 || return 1
  fi

  mkdir -p "$profile/chrome/includes"
  cp -f "$SCRIPT_DIR/firefox/chrome/userChrome.css" "$profile/chrome/userChrome.css"
  cp -f "$SCRIPT_DIR/firefox/chrome/userContent.css" "$profile/chrome/userContent.css"
  cp -f "$SCRIPT_DIR/firefox/chrome/includes/"*.css "$profile/chrome/includes/"
  merge_user_js "$SCRIPT_DIR/firefox/user.js" "$profile/user.js" "RYOKU-FIREFOX-THEME"

  echo "[firefox] Apariencia aplicada en: $profile"
}

apply_thunderbird() {
  local profile="$TB_PROFILE"
  if [[ -z "$profile" ]]; then
    profile="$(find_profile \
      "$HOME/.thunderbird" \
      "${XDG_CONFIG_HOME:-$HOME/.config}/thunderbird" \
      "$HOME/.betterbird" \
      "$HOME/.var/app/org.mozilla.Thunderbird/.thunderbird" \
      "$HOME/.var/app/eu.betterbird.Betterbird/.thunderbird" || true)"
  fi

  if [[ -z "$profile" || ! -d "$profile" ]]; then
    echo "[thunderbird] No se encontró perfil. Pasá la ruta con --thunderbird /ruta/al/perfil" >&2
    [[ $AUTO_MODE -eq 1 ]] && return 0 || return 1
  fi

  # Si había Rekindle instalado, lo respaldamos para que no pise userChrome.css
  if [[ -f "$profile/extensions/acoltzz@rekindle.xpi" || -f "$profile/chrome/rekindle-local.css" ]]; then
    mkdir -p "$profile/backup-rekindle"
    [[ -f "$profile/extensions/acoltzz@rekindle.xpi" ]] && mv "$profile/extensions/acoltzz@rekindle.xpi" "$profile/backup-rekindle/"
    [[ -f "$profile/chrome/rekindle-local.css" ]] && mv "$profile/chrome/rekindle-local.css" "$profile/backup-rekindle/"
    echo "[thunderbird] Rekindle anterior respaldado en: $profile/backup-rekindle"
  fi

  mkdir -p "$profile/chrome"
  cp -f "$SCRIPT_DIR/thunderbird/chrome/userChrome.css" "$profile/chrome/userChrome.css"
  cp -f "$SCRIPT_DIR/thunderbird/chrome/userContent.css" "$profile/chrome/userContent.css"
  merge_user_js "$SCRIPT_DIR/thunderbird/user.js" "$profile/user.js" "RYOKU-THUNDERBIRD-THEME"

  local prof_name
  prof_name="$(basename "$profile")"
  rm -rf "${XDG_CACHE_HOME:-$HOME/.cache}/thunderbird/$prof_name/startupCache" \
         "${XDG_CACHE_HOME:-$HOME/.cache}/betterbird/$prof_name/startupCache" 2>/dev/null || true

  echo "[thunderbird] Apariencia aplicada en: $profile"
}

apply_kitty() {
  local dir="${KITTY_DIR:-${XDG_CONFIG_HOME:-$HOME/.config}/kitty}"
  mkdir -p "$dir"
  cp -f "$SCRIPT_DIR/kitty/kitty.conf" "$dir/kitty.conf"
  echo "[kitty] Configuración aplicada en: $dir/kitty.conf"

  if [[ -f "$SCRIPT_DIR/kitty/minimal-term.sh" && -d "$HOME/.local/bin" ]]; then
    cp -f "$SCRIPT_DIR/kitty/minimal-term.sh" "$HOME/.local/bin/minimal-term.sh"
    chmod +x "$HOME/.local/bin/minimal-term.sh"
    echo "[kitty] Wrapper Sway actualizado en: $HOME/.local/bin/minimal-term.sh"
  fi
}

apply_joplin() {
  local dir="$JP_DIR"
  if [[ -z "$dir" ]]; then
    for cand in \
      "${XDG_CONFIG_HOME:-$HOME/.config}/joplin-desktop" \
      "$HOME/.var/app/net.cozic.joplin_desktop/config/joplin-desktop"; do
      if [[ -d "$cand" ]]; then
        dir="$cand"
        break
      fi
    done
  fi

  if [[ -z "$dir" || ! -d "$dir" ]]; then
    echo "[joplin] No se encontró Joplin Desktop. Pasá la ruta con --joplin /ruta/joplin-desktop" >&2
    return 1
  fi

  cp -f "$SCRIPT_DIR/joplin/userchrome.css" "$dir/userchrome.css"
  cp -f "$SCRIPT_DIR/joplin/userstyle.css" "$dir/userstyle.css"

  echo "[joplin] Apariencia aplicada en: $dir"
}

patch_joplin_cli() {
  local jp_root="$HOME/.joplin-bin/lib/node_modules/joplin"
  local note_widget="$jp_root/gui/NoteWidget.js"
  local md_renderer="$jp_root/node_modules/tkwidgets/framework/markdownRenderer.js"

  [[ -d "$jp_root" ]] || return 0
  command -v python3 >/dev/null 2>&1 || return 0

  python3 - "$note_widget" "$md_renderer" <<'PY'
import os, sys

note_widget, md_renderer = sys.argv[1:3]

if os.path.isfile(note_widget):
    with open(note_widget, "r", encoding="utf-8") as f:
        src = f.read()
    old = "this.text = this.note_ ? `${this.note_.title}\\n\\n${this.note_.body}` : '';"
    new = (
        "const rawBody = this.note_ ? (this.note_.body || '') : '';\n"
        "                    const safeBody = rawBody.replace(\n"
        "                        /!\\[([^\\]]*)\\]\\(data:image\\/([a-zA-Z0-9.+-]+);base64,[A-Za-z0-9+/=\\s]+\\)/g,\n"
        "                        (_m, alt, fmt) => `[Imagen embebida (${fmt})${alt ? ': ' + alt : ''} — Enter para ver en nvim]`\n"
        "                    ).replace(\n"
        "                        /data:image\\/([a-zA-Z0-9.+-]+);base64,[A-Za-z0-9+/=]{128,}/g,\n"
        "                        (_m, fmt) => `[imagen base64 ${fmt} — Enter para ver en nvim]`\n"
        "                    );\n"
        "                    this.text = this.note_ ? `${this.note_.title}\\n\\n${safeBody}` : '';"
    )
    if old in src and "safeBody" not in src:
        with open(note_widget, "w", encoding="utf-8") as f:
            f.write(src.replace(old, new, 1))
        print("[joplin-cli] Parcheado NoteWidget.js (imágenes base64 en vista previa)")

if os.path.isfile(md_renderer):
    with open(md_renderer, "r", encoding="utf-8") as f:
        src = f.read()
    old = (
        "\tconst linkUrlRegex = /\\[(.*?)\\]\\((.*?)\\)/gi;\n"
        "\tconst urlTitleRegex = /(.*?)\\s+\"(.*?)\"/; // i.e. for link like [Belgium](https://simple.wikipedia.org/wiki/Belgium \"Belgium\")\n"
        "\treturn text.replace(linkUrlRegex, function(match, p1, p2) {\n"
        "\t\tlet url = p2.trim();"
    )
    new = (
        "\tconst linkUrlRegex = /\\[([^\\]]*)\\]\\(([^)]*)\\)/gi;\n"
        "\tconst urlTitleRegex = /^(\\S+)\\s+\"([^\"]*)\"$/; // i.e. for link like [Belgium](https://simple.wikipedia.org/wiki/Belgium \"Belgium\")\n"
        "\treturn text.replace(linkUrlRegex, function(match, p1, p2) {\n"
        "\t\tlet url = p2.trim();\n"
        "\t\tif (url.length > 4096) return '[' + p1.trim() + '](imagen/enlace largo)';"
    )
    if old in src:
        with open(md_renderer, "w", encoding="utf-8") as f:
            f.write(src.replace(old, new, 1))
        print("[joplin-cli] Parcheado markdownRenderer.js (anti-backtracking en URLs largas)")
PY
}

apply_joplin_cli() {
  local dir="${JP_CLI_DIR:-${XDG_CONFIG_HOME:-$HOME/.config}/joplin}"
  local src="$SCRIPT_DIR/joplin-cli/settings.json"
  local dst="$dir/settings.json"
  local nvim_bin

  mkdir -p "$dir"
  nvim_bin="$(command -v nvim >/dev/null 2>&1 && echo "nvim" || echo "nvim")"

  if command -v python3 >/dev/null 2>&1; then
    python3 - "$src" "$dst" "$nvim_bin" <<'PY'
import json, os, sys
src, dst, nvim_bin = sys.argv[1:4]
with open(src, "r", encoding="utf-8") as f:
    data = json.load(f)
data["editor"] = nvim_bin
if os.path.exists(dst):
    try:
        with open(dst, "r", encoding="utf-8") as f:
            existing = json.load(f)
        if "api.token" in existing:
            data["api.token"] = existing["api.token"]
    except Exception:
        pass
with open(dst, "w", encoding="utf-8") as f:
    json.dump(data, f, indent="\t", ensure_ascii=False)
    f.write("\n")
PY
  else
    cp -f "$src" "$dst"
  fi

  patch_joplin_cli

  echo "[joplin-cli] Configuración aplicada en: $dst (editor: $nvim_bin)"
  if ! command -v joplin >/dev/null 2>&1 && ! command -v joplin-cli >/dev/null 2>&1; then
    echo "[joplin-cli] Nota: si aún no instalaste joplin-cli, ejecutá:"
    echo "  SHARP_IGNORE_GLOBAL_LIBVIPS=1 NPM_CONFIG_PREFIX=\"\$HOME/.joplin-bin\" npm install -g joplin --allow-scripts=keytar,sharp,sqlite3"
    echo "  ln -sf \"\$HOME/.joplin-bin/bin/joplin\" \"\$HOME/.local/bin/joplin\" && ln -sf \"\$HOME/.joplin-bin/bin/joplin\" \"\$HOME/.local/bin/joplin-cli\""
    echo "  ./apply.sh --joplin-cli   # (para aplicar también el parche de vista previa)"
  fi
}

apply_md_preview() {
  mkdir -p "$HOME/.local/bin" "$HOME/.local/share/md-preview/vendor"
  cp -f "$SCRIPT_DIR/md-preview/md-preview-server.mjs" "$HOME/.local/bin/md-preview-server.mjs"
  chmod +x "$HOME/.local/bin/md-preview-server.mjs"
  cp -a "$SCRIPT_DIR/md-preview/vendor/." "$HOME/.local/share/md-preview/vendor/"
  echo "[md-preview] Servidor y assets offline instalados en: $HOME/.local/bin/md-preview-server.mjs"
}

apply_nvim() {
  local dir="${NVIM_DIR:-${XDG_CONFIG_HOME:-$HOME/.config}/nvim}"
  mkdir -p "$dir"
  # Limpiar plugin viejo de render en terminal si existía de una instalación previa
  rm -f "$dir/lua/plugins/markdown.lua"
  cp -a "$SCRIPT_DIR/nvim/." "$dir/"
  echo "[nvim] Configuración aplicada en: $dir"
  apply_md_preview
  echo "[nvim] Nota: al abrir nvim por primera vez, lazy.nvim instalará los plugins automáticamente (<Espacio>mp abre el preview en Firefox)."
}

[[ $DO_FF -eq 1 ]] && apply_firefox
[[ $DO_TB -eq 1 ]] && apply_thunderbird
[[ $DO_KITTY -eq 1 ]] && apply_kitty
[[ $DO_JP -eq 1 ]] && apply_joplin
[[ $DO_JP_CLI -eq 1 ]] && apply_joplin_cli
[[ $DO_NVIM -eq 1 ]] && apply_nvim
[[ $DO_MDPREV -eq 1 && $DO_NVIM -eq 0 ]] && apply_md_preview
echo "Listo. Reiniciá las aplicaciones para ver los cambios."
