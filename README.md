# 🌙 Catppuccin Mocha Dotfiles

<p align="center">
  <strong>Clean, fast, and modular Linux terminal, Vim IDE & desktop appearance configs built around <a href="https://catppuccin.com">Catppuccin Mocha</a> — featuring an interactive zero-setup installer, 30-logo Braille Fastfetch engine, live Kitty switcher, Vim 9.2 C/C++/Qt6 IDE, and native Persian / RTL support.</strong>
</p>

<p align="center">
  <img src="https://img.shields.io/badge/Theme-Catppuccin%20Mocha-cba6f7?style=for-the-badge&logo=catppuccin&logoColor=1e1e2e" alt="Catppuccin Mocha" />
  <img src="https://img.shields.io/badge/Shell-Fish-89b4fa?style=for-the-badge&logo=gnubash&logoColor=1e1e2e" alt="Fish Shell" />
  <img src="https://img.shields.io/badge/Terminal-Kitty-f5c2e7?style=for-the-badge&logo=linux&logoColor=1e1e2e" alt="Kitty Terminal" />
  <img src="https://img.shields.io/badge/Editor-Vim%209.2%20IDE-a6e3a1?style=for-the-badge&logo=vim&logoColor=1e1e2e" alt="Vim 9.2 IDE" />
  <img src="https://img.shields.io/badge/Fastfetch-26%20Themes%20%7C%2012%20Layouts%20%7C%2030%20Logos-94e2d5?style=for-the-badge" alt="Fastfetch Modular Engine" />
  <img src="https://img.shields.io/badge/License-MIT-f9e2af?style=for-the-badge" alt="MIT License" />
</p>

---

## ✨ What's Included

| Component | Path | Highlights |
| :--- | :--- | :--- |
| **Fastfetch** | [`config/fastfetch`](config/fastfetch) | Modular rice engine (`layout-engine.py`): **18 full 9-stop gradient palettes**, **8 minimal themes**, **12 distinct spec display layouts**, and **30 handcrafted high-res Braille art logos** |
| **Kitty** | [`config/kitty`](config/kitty) | **15 unified curated themes** (`custom-themes/`) with matched slanted Powerline tab bars & borders, live 24-bit RGB `fzf` preview (`theme-preview.py`), cursor trail, `JetBrainsMono Nerd Font` + `Vazirmatn` Persian fallback, scrollback search (`search.py`) |
| **Fish Shell** | [`config/fish`](config/fish) | Minimal Catppuccin Mocha prompt with Git status & command duration, interactive **`fftheme`** & **`kttheme` (`ktthme`)** switchers with cross-sync, Yazi `y` CWD wrapper, `persian.fish` RTL helpers (`fa` / `fap`), `kew` music abbreviations |
| **Vim 9.2 IDE** | [`config/vim`](config/vim) | Full **C / C++ / Qt6 / QML IDE** (`vimrc`, `after/ftplugin/make.vim`, `vsnip/make.json`) with Catppuccin Mocha + Kitty transparency, `vim-plug` (**21 plugins**), native Vim9 LSP (`clangd` + `qmlls6`), `vim-vsnip` snippets, Makefile autocomplete, NERDTree, Tagbar, FZF + ripgrep, GitGutter, Fugitive, smart CMake/Make/Qt6 build-run-debug (`F5`/`F6`/`F7`), and VS Code-friendly shortcuts |
| **Yazi** | [`config/yazi`](config/yazi) | Native Catppuccin Mocha schema (Yazi 26.x), clean 3-pane layout, crisp image previews, custom keymap & audio opener |
| **rmpc** | [`config/rmpc`](config/rmpc) | MPD TUI client styled with Catppuccin Mocha (`themes/catppuccin-mocha.ron`) |
| **Zed** | [`config/zed`](config/zed) | Dark mode (`Tailwind Syntax`), `Material Icon Theme`, JetBrains base keymap |
| **GTK 3 / 4 & Qt** | [`config/gtk-3.0`](config/gtk-3.0), [`config/gtk-4.0`](config/gtk-4.0), [`config/environment.d`](config/environment.d) | Consistent `Adwaita-dark` + `Papirus-Dark` icon theme across GTK and Qt (`QT_QPA_PLATFORMTHEME=gtk3`) |
| **Fontconfig** | [`config/fontconfig`](config/fontconfig) | System-wide `sans-serif` fallback chain: `Noto Sans` → `Vazirmatn` → `Noto Sans CJK SC` → `Noto Color Emoji` |

---

## 🚀 Installation (Zero-Setup Interactive Installer)

Clone the repository and run `./install.sh` — **everything is handled automatically**:

```bash
git clone https://github.com/ahbandegan/dotfiles.git ~/.dotfiles
cd ~/.dotfiles
chmod +x install.sh
./install.sh
```

Running `./install.sh` launches an **interactive multi-select TUI menu** where you choose exactly which configs you want:

| Key | Action |
| :--- | :--- |
| `↑` / `↓` or `j` / `k` | Navigate between options |
| `Space` | Select / deselect the highlighted option |
| `1` – `11` | Directly toggle an option by its number |
| `n` | Enter multiple numbers at once (e.g. `1 3 4`, `1-5`, or `all`) |
| `a` | Toggle **Select All / Deselect All** |
| `m` | Switch deploy mode between **`copy`** *(default)* and **`symlink`** |
| `d` | Toggle automatic dependency installation **ON** *(default)* / **OFF** |
| `Enter` | Confirm and start installing |
| `q` / `Esc` | Quit without making changes |

### What the Installer Does Automatically
Once you press `Enter`, you don't need to do any manual setup:
1. **Auto-detects your package manager** (`pacman` + `paru`/`yay` on Arch, `apt` on Debian/Ubuntu, `dnf` on Fedora, `zypper` on openSUSE) and installs only the missing dependencies for your selected modules.
2. **Backs up existing configs** safely to `~/.config/.dotfiles-backup-<timestamp>`.
3. **Copies** (or symlinks, with `--symlink`) each selected module's config files into `~/.config/` (and `~/.vimrc`, `~/.vim/after/`, `~/.vsnip/` for Vim).
4. **Runs automated post-install tasks** when relevant:
   - Downloads **`vim-plug`** and installs all **21 Vim plugins** (`PlugInstall --sync`) automatically.
   - Refreshes the system font cache (`fc-cache -f`) after installing `fontconfig` or `kitty`.
   - Bootstraps **Fisher** plugins for Fish shell.

### Non-Interactive & Power-User CLI Flags

```bash
# Install specific modules directly (auto-installs their dependencies + copies configs)
./install.sh kitty fish fastfetch vim

# Install everything automatically with no prompts
./install.sh --all -y

# Symlink configs instead of copying
./install.sh --symlink

# Copy configs only without installing system packages
./install.sh --no-deps vim kitty

# Preview what would be installed without changing anything
./install.sh --dry-run --all
```

---

## 🔥 Modular Fastfetch & Kitty Rice Engine

Everything in Fastfetch and Kitty is completely decoupled yet seamlessly synchronized: swap **color palettes**, **spec layouts**, **Braille art logos**, or **Kitty terminal styles** independently — or sync both together with a single keypress.

### 🎨 18 Full Color Palettes + 8 Minimal Themes
* **Full (9-stop gradient logo + synchronized gradient frame):** `catppuccin-mocha`, `dracula`, `tokyo-night`, `nord`, `gruvbox`, `crimson-noir`, `rose-pine`, `everforest`, `kanagawa`, `cyber-neon`, `ice-blue`, `oled-mono`, `synthwave`, `solarized-dark`, `ayu-mirage`, `onedark`, `matrix`, `sunset-ember`
* **Minimal:** `minimal-catppuccin`, `minimal-dracula`, `minimal-tokyo`, `minimal-nord`, `minimal-mono`, `minimal-rose-pine`, `minimal-cyber`, `minimal-gruvbox`

### 📐 12 Spec Display Layouts (`fftheme layout`)
Switch how specs are framed across all 18 palettes via [`layout-engine.py`](config/fastfetch/layout-engine.py):

| Layout | Style |
| :--- | :--- |
| `sections` | Full boxed card with titled dividers (`Environment` / `Hardware` / `Status`) |
| `clean-box` | Full boxed card with clean unlabeled dividers |
| `dash-card` | Heavy bold frame (`┏━┃┗`), dashed inner dividers (`┠┄┄`), `▰▱` bars & `■` swatches |
| `cyber-grid` | Futuristic double-line frame (`╔═║╚`), `[████░░░░]` bars & `◆` diamond swatches |
| `retro-term` | Classic sharp-cornered TUI (`┌─│└`) with `[####----]` ASCII bars |
| `tree` | Unix `tree` branch hierarchy (`├──` / `│   ├──` / `└──`) |
| `accent-bar` | Thick gradient left bar (`▎`) with airy group spacing |
| `pills` | Rounded Nerd Font colored pill badges (` icon `) |
| `hud` | Sci-fi telemetry HUD (`◢◤`, `◈ CORE / TELEMETRY / LINK`, `▰▱` energy bars) |
| `zen-icons` | Ultra-clean icon-only keys with a dotted gradient vertical rail (`┆`) |
| `compact` | Tight 11-line floating mini-box with core hardware & OS specs |
| `minimal` | 8-line frameless minimalist layout (`›`) |

### 🖼️ 30 High-Res Gradient Braille Art Logos (`fftheme logo`)
All 30 logos in [`config/fastfetch/logos/`](config/fastfetch/logos) use `$1`–`$9` gradient markers so every logo automatically adapts to the active theme's 9-stop vertical gradient:

> `samurai` · `oni` · `kitsune` · `ronin` · `torii` · `katana` · `fuji` · `shuriken` · `dragon` · `phoenix` · `wolf` · `owl` · `raven` · `reaper` · `skull` · `knight` · `crown` · `sword` · `anubis` · `cyber` · `kernel` · `arch` · `astronaut` · `eclipse` · `saturn` · `crystal` · `hourglass` · `compass` · `eye` · `yinyang`

---

## 💻 Vim 9.2 Full IDE (`config/vim`)

A fast, zero-bloat **C / C++ / Qt6 / QML** IDE configuration styled in **Catppuccin Mocha** with seamless Kitty background transparency:

* **Files Installed:** `~/.vimrc`, `~/.vim/after/ftplugin/make.vim` (native Makefile autocomplete & TAB indentation), and `~/.vsnip/make.json` (ready-to-use C, C++, Qt6 MOC, CMake+Ninja & static library Makefile snippets).
* **Native Vim9 LSP:** `yegappan/lsp` configured for **`clangd`** (C/C++/Qt6) and **`qmlls6`** (QML) with inline diagnostics, hover docs, fuzzy autocomplete, and `vim-vsnip` + `friendly-snippets` expansion (`Tab` / `Shift+Tab`).
* **Smart Build, Run & Debug:** Auto-detects `CMakeLists.txt` (Ninja + `compile_commands.json`), `*.pro` (`qmake6`), `Makefile`, or standalone C/C++/Qt6 files.

### Vim Keybindings (`<Leader>` = `Space`)
| Shortcut | Action |
| :--- | :--- |
| `F5` / `F6` / `F7` | Build & Run / Build only / Launch integrated **GDB Termdebug** |
| `F8` / `<leader>h` | Switch between `.h`/`.hpp` and `.c`/`.cpp` (`clangd`) |
| `Ctrl+B` / `<leader>e` | Toggle **NERDTree** file explorer |
| `<leader>O` | Toggle **Tagbar** code outline |
| `Ctrl+P` / `Ctrl+O` | Fuzzy find files (`fzf` + `ripgrep`) |
| `<leader>f` / `<leader>b` / `<leader>l` | Live Ripgrep project search / Buffers / Lines |
| `gd` / `gD` / `gi` / `gr` / `K` | Go to Definition / Declaration / Implementation / References / Hover |
| `<leader>r` / `<leader>a` / `<leader>m` | LSP Rename / Code Action / Format (`clang-format` LLVM) |
| `[d` / `]d` / `<leader>d` / `<leader>D` | Prev/Next diagnostic / Show current or all diagnostics |
| `Ctrl+S` / `Ctrl+Z` / `Ctrl+Y` / `Ctrl+/` | Save / Undo / Redo / Toggle comment |
| `Alt+↑` / `Alt+↓` | Move lines or visual selection up/down |
| `Tab` / `Shift+Tab` | Next / Previous buffer |
| `Ctrl+\` / `<leader>t` | Open bottom integrated terminal split |

---

## 🎨 Base Palette

Built around **Catppuccin Mocha** as the default baseline across terminal, shell, editor, file manager, and music player:

| Role | Hex | Preview |
| :--- | :---: | :---: |
| Base | `#1e1e2e` | ![#1e1e2e](https://placehold.co/24x16/1e1e2e/1e1e2e.png) |
| Surface 0 | `#313244` | ![#313244](https://placehold.co/24x16/313244/313244.png) |
| Text | `#cdd6f4` | ![#cdd6f4](https://placehold.co/24x16/cdd6f4/cdd6f4.png) |
| Mauve | `#cba6f7` | ![#cba6f7](https://placehold.co/24x16/cba6f7/cba6f7.png) |
| Blue | `#89b4fa` | ![#89b4fa](https://placehold.co/24x16/89b4fa/89b4fa.png) |
| Teal | `#94e2d5` | ![#94e2d5](https://placehold.co/24x16/94e2d5/94e2d5.png) |
| Green | `#a6e3a1` | ![#a6e3a1](https://placehold.co/24x16/a6e3a1/a6e3a1.png) |
| Yellow | `#f9e2af` | ![#f9e2af](https://placehold.co/24x16/f9e2af/f9e2af.png) |
| Red | `#f38ba8` | ![#f38ba8](https://placehold.co/24x16/f38ba8/f38ba8.png) |

---

## 📦 Dependencies

> **Note:** `./install.sh` automatically installs the packages needed for whichever modules you select. Below is the full reference list.

### Core Tools
* [Kitty](https://sw.kovidgoyal.net/kitty/)
* [Fish](https://fishshell.com/)
* [Fastfetch](https://github.com/fastfetch-cli/fastfetch) + [fzf](https://github.com/junegunn/fzf) + **Python 3** *(for `fftheme` / `kttheme` live previews & `layout-engine.py`)*
* [Vim 9.x](https://www.vim.org/) + `git`, `curl`, `ripgrep`, `fzf`, `ctags`, `xclip`, `clang` (`clangd` & `clang-format`), `gcc`, `gdb`, `cmake`, `ninja`, `make` *(optional: `qt6-languageserver` for QML LSP)*
* [Yazi](https://yazi-rs.github.io/) + `ffmpeg`, `7zip`, `jq`, `poppler`, `fd`, `ripgrep`, `imagemagick`
* [rmpc](https://mierak.github.io/rmpc/) + `mpd` *(optional, MPD client)*
* [Zed](https://zed.dev/) *(optional)*
* [zoxide](https://github.com/ajeetdsouza/zoxide) *(optional, smart `cd`)*

### Fonts & Icons
* **JetBrainsMono Nerd Font** + **Symbols Nerd Font Mono**
* **Vazirmatn** *(Persian / Arabic rendering)*
* **Noto Sans**, **Noto Sans CJK**, **Noto Color Emoji**
* **Papirus Dark** icon theme

### Persian / RTL Terminal Helpers *(optional)*
* `bicon` and/or `fribidi` for `fa` and `fap` commands in Fish (`Ctrl+Shift+P` in Kitty opens a dedicated RTL Fish tab).

---

## ⌨️ Commands, Switchers & Shortcuts

### Fastfetch Switcher (`fftheme`)
| Command | Action |
| :--- | :--- |
| `fftheme` | Interactive `fzf` picker for all themes (`Enter` apply · `Ctrl-K` apply & sync Kitty) |
| `fftheme full` / `minimal` | Interactive picker filtered to **Full** (18) or **Minimal** (8) themes |
| `fftheme layout` | Interactive picker for all **12 spec display layouts** with live preview |
| `fftheme logo` | Interactive picker for all **30 Braille art logos** with live preview |
| `fftheme pair` | Pick a theme and sync **both Fastfetch and Kitty** together |
| `fftheme <name> [--sync]` | Apply a theme directly (add `--sync` / `-s` to also switch Kitty) |
| `fftheme sync` | Sync Kitty terminal colors to match the active Fastfetch theme |
| `fftheme random [full\|minimal]` | Apply a random theme (or `fftheme logo random` / `fftheme layout random`) |
| `fftheme status` | Show active Fastfetch theme, layout, Braille logo, Kitty theme, opacity & font size |
| `fftheme --help` | Show full usage help & examples |

### Kitty Switcher (`kttheme` / `ktthme`)
| Command | Action |
| :--- | :--- |
| `kttheme` / `ktthme` | Interactive picker for curated Kitty themes with live 24-bit RGB preview (`Ctrl-F` syncs Fastfetch) |
| `kttheme all` | Browse all themes in `custom-themes/` + `~/.config/kitty/themes/` with live RGB preview |
| `kttheme <name> [--sync]` | Apply a theme & live-reload all open Kitty windows via `SIGUSR1` |
| `kttheme sync` | Auto-match Kitty to the currently active Fastfetch theme |
| `kttheme opacity [0.50-1.00]` | Change `background_opacity` live (interactive presets or direct value) |
| `kttheme font [size]` | Change `font_size` live (interactive presets or direct value) |
| `kttheme status` / `--help` | Show active status dashboard or full help |

### Kitty Shortcuts & Fish Helpers
| Shortcut / Command | Action |
| :--- | :--- |
| `Ctrl + F` | Interactive scrollback search (`search.py`) |
| `Ctrl + Shift + H` / `N` | Horizontal / vertical split in current directory |
| `Ctrl + Shift + Q` | Close current pane/window |
| `Ctrl + Shift + M` | Open `kew` music player tab |
| `Ctrl + Shift + P` | Open RTL Persian Fish tab (`bicon.bin fish`) |
| `Ctrl + Shift + F5` | Reload `kitty.conf` |
| `y` | Launch Yazi and `cd` into the last visited directory on exit |
| `fa [cmd\|text]` / `fap` | Run a command or render/pipe Persian text with RTL support |

---

## 📁 Structure

```text
.
├── config/
│   ├── environment.d/   # Qt -> GTK3 dark theme integration
│   ├── fastfetch/       # layout-engine.py, 26 themes (18 full + 8 minimal) & 30 Braille logos
│   ├── fish/            # Prompt, fftheme, kttheme/ktthme, completions & conf.d
│   ├── fontconfig/      # Noto + Vazirmatn + Emoji fallback
│   ├── gtk-3.0/         # Adwaita-dark + Papirus-Dark
│   ├── gtk-4.0/         # Adwaita-dark + Papirus-Dark
│   ├── kitty/           # Config, 15 unified custom themes, RGB previewer & kittens
│   ├── rmpc/            # MPD TUI config & Catppuccin Mocha theme
│   ├── vim/             # Vim 9.2 IDE (vimrc, Makefile ftplugin autocomplete, vsnip snippets)
│   ├── yazi/            # Layout, native Catppuccin Mocha theme & keymap
│   └── zed/             # Editor appearance settings
├── install.sh           # Interactive multi-select TUI + auto-dependency & backup-safe installer
└── LICENSE
```

---

## 📄 License

Distributed under the [MIT License](LICENSE).
