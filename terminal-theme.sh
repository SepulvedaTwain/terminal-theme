#!/usr/bin/env bash
# terminal-theme — switch the tmux + starship "theme" between saved states.
#
#   terminal-theme              show usage + current theme
#   terminal-theme list         list available themes
#   terminal-theme current      print the currently applied theme
#   terminal-theme <name>       apply a theme (original | blue | orange)
#
# Applying a theme copies its files into place and live-reloads tmux:
#   tmux.conf            -> ~/.tmux.conf
#   starship.toml        -> ~/.config/starship.toml
#   status-sys.sh        -> ~/.config/tmux/status-sys.sh      (blue/orange only)
#   nord-overrides.conf  -> ~/.config/tmux/nord-overrides.conf (blue/orange only)
set -euo pipefail

REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
THEMES="$REPO/themes"
STATEFILE="$HOME/.config/terminal-theme.state"

list_themes() { for d in "$THEMES"/*/; do [ -d "$d" ] && basename "$d"; done; }

usage() {
  echo "terminal-theme — switch tmux + starship themes"
  echo
  echo "usage: terminal-theme {list|current|<name>}"
  echo
  echo "themes:"
  while read -r t; do echo "  - $t"; done < <(list_themes)
  [ -f "$STATEFILE" ] && echo && echo "current: $(cat "$STATEFILE")"
}

cmd="${1:-}"
case "$cmd" in
  ""|-h|--help|help) usage; exit 0 ;;
  list)              list_themes; exit 0 ;;
  current)           { [ -f "$STATEFILE" ] && cat "$STATEFILE"; } || echo "unknown"; exit 0 ;;
esac

d="$THEMES/$cmd"
if [ ! -d "$d" ]; then
  echo "error: no such theme '$cmd'" >&2
  echo >&2
  usage >&2
  exit 1
fi

cp "$d/tmux.conf"     "$HOME/.tmux.conf"
cp "$d/starship.toml" "$HOME/.config/starship.toml"
mkdir -p "$HOME/.config/tmux"
if [ -f "$d/status-sys.sh" ]; then
  cp "$d/status-sys.sh" "$HOME/.config/tmux/status-sys.sh"
  chmod +x "$HOME/.config/tmux/status-sys.sh"
fi
if [ -f "$d/nord-overrides.conf" ]; then
  cp "$d/nord-overrides.conf" "$HOME/.config/tmux/nord-overrides.conf"
fi

# live-reload tmux if a server is running
if command -v tmux >/dev/null 2>&1 && tmux info >/dev/null 2>&1; then
  tmux source-file "$HOME/.tmux.conf" >/dev/null 2>&1 || true
  tmux refresh-client -S >/dev/null 2>&1 || true
fi

echo "$cmd" > "$STATEFILE"
echo "Applied theme: $cmd"
echo "(tmux reloaded live; open a new shell to refresh the starship prompt)"
