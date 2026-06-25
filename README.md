# terminal-theme

Switchable **tmux + [starship](https://starship.rs)** themes, kept as a set of
saved states you can flip between with one command. Three themes are included:

| Theme | tmux | starship |
|-------|------|----------|
| `original` | nord-tmux defaults + raw `tmux-mem-cpu-load` readout | the stock multi-language prompt |
| `blue` | blue "umbrella" — nord powerline, `CPU \| RAM \| LOAD` readout | blue username/dir, thin-chevron (`›`) separators |
| `orange` | orange "umbrella" — modern flat dark blocks, orange text, thin `│` bar separators | orange username/dir, thin-chevron separators |

The `blue` and `orange` themes share a small helper, `status-sys.sh`, that draws
an accurate **CPU% / RAM% / LOAD** readout on the right of the tmux status bar
(CPU% is computed from a `/proc/stat` delta cached between refreshes, so it never
blocks). `nord-overrides.conf` recolors nord-tmux's session box and window list.

---

## Requirements

- **tmux** (3.x) with [tpm](https://github.com/tmux-plugins/tpm) and these plugins
  installed (the included `tmux.conf` references them):
  - `arcticicestudio/nord-tmux`
  - `tmux-plugins/tmux-sensible`, `tmux-plugins/tmux-yank`
  - `thewtex/tmux-mem-cpu-load` (used by the `original` theme; build it per its README)
- **starship** (`curl -sS https://starship.rs/install.sh | sh`)
- A **Nerd Font** in your terminal (for the powerline `` and chevron `›` glyphs)

The `blue`/`orange` themes read CPU/RAM straight from `/proc`, so they work on
any Linux without extra plugins.

---

## Install

1. Get the repo onto the machine (clone or copy this folder), e.g.:

   ```bash
   git clone <your-remote> ~/terminal-theme
   # or use it in place wherever it already lives
   ```

2. Make the script executable (once):

   ```bash
   chmod +x terminal-theme.sh
   ```

3. Apply a theme:

   ```bash
   ./terminal-theme.sh blue
   ```

   This copies the theme's files into place:

   | from | to |
   |------|----|
   | `themes/<name>/tmux.conf` | `~/.tmux.conf` |
   | `themes/<name>/starship.toml` | `~/.config/starship.toml` |
   | `themes/<name>/status-sys.sh` | `~/.config/tmux/status-sys.sh` |
   | `themes/<name>/nord-overrides.conf` | `~/.config/tmux/nord-overrides.conf` |

   …then live-reloads tmux. Open a new shell to pick up the starship prompt.

> **Back up first** if you already have configs you care about:
> `cp ~/.tmux.conf ~/.tmux.conf.bak && cp ~/.config/starship.toml ~/.config/starship.toml.bak`

### Optional: alias

```bash
echo "alias terminal-theme='$(pwd)/terminal-theme.sh'" >> ~/.bash_aliases
# then reload: source ~/.bash_aliases   (or open a new shell)
```

---

## Usage

```bash
terminal-theme               # show usage + the current theme
terminal-theme list          # list available themes
terminal-theme current       # print the active theme
terminal-theme blue          # apply the "blue" theme
terminal-theme orange        # apply the "orange" theme
terminal-theme original      # restore the original look
```

The active theme name is remembered in `~/.config/terminal-theme.state`.

---

## Customizing / adding a theme

Each theme is just a directory under `themes/`. To add one, copy an existing
theme folder and edit:

- **`status-sys.sh`** — the CPU/RAM/LOAD readout. Change the palette variables
  near the top; the `┃`/`│`/`|` separator and label colors live in the render
  block at the bottom.
- **`nord-overrides.conf`** — the session box (`status-left`) and window list
  (`window-status-*`) colors. Generated with real powerline glyph bytes — if you
  hand-edit, keep the `` / `│` bytes intact (some editors silently drop the
  Private-Use-Area glyphs; regenerate via a script if that happens).
- **`starship.toml`** — the prompt. Module styles use hex colors that match the
  tmux palette so the two stay in sync.

Then `terminal-theme <yourname>` will pick it up automatically.
