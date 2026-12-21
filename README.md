# 🌙 Catppuccin Mocha Dotfiles

<p align="center">
  <strong>Clean, fast, and cohesive dark Linux appearance configs built around <a href="https://catppuccin.com">Catppuccin Mocha</a> — with native Persian / RTL font & terminal support.</strong>
</p>

<p align="center">
  <img src="https://img.shields.io/badge/Theme-Catppuccin%20Mocha-cba6f7?style=for-the-badge&logo=catppuccin&logoColor=1e1e2e" alt="Catppuccin Mocha" />
  <img src="https://img.shields.io/badge/Shell-Fish-89b4fa?style=for-the-badge&logo=gnubash&logoColor=1e1e2e" alt="Fish Shell" />
  <img src="https://img.shields.io/badge/Terminal-Kitty-f5c2e7?style=for-the-badge&logo=linux&logoColor=1e1e2e" alt="Kitty Terminal" />
  <img src="https://img.shields.io/badge/License-MIT-a6e3a1?style=for-the-badge" alt="MIT License" />
</p>

---

## ✨ What's Included

| Component | Path | Highlights |
| :--- | :--- | :--- |
| **Kitty** | [`config/kitty`](config/kitty) | Catppuccin Mocha palette, 10 extra custom themes (`custom-themes/`), slanted powerline tabs, cursor trail, `JetBrainsMono Nerd Font` + `Vazirmatn` Persian fallback, interactive scrollback search (`search.py`) |
| **Fish Shell** | [`config/fish`](config/fish) | Minimal Catppuccin Mocha prompt with Git status & command duration, Yazi `y` CWD wrapper, `fftheme` interactive Fastfetch switcher, `persian.fish` RTL helpers (`fa` / `fap`), `kew` music abbreviations |
| **Fastfetch** | [`config/fastfetch`](config/fastfetch) | Custom Braille ASCII logo + 6 switchable themes (`catppuccin-mocha`, `dracula`, `tokyo-night`, `nord`, `gruvbox`, `crimson-noir`) |
| **Yazi** | [`config/yazi`](config/yazi) | Native Catppuccin Mocha schema (Yazi 26.x), clean 3-pane layout, crisp image previews, custom keymap & audio opener |
| **rmpc** | [`config/rmpc`](config/rmpc) | MPD TUI client styled with Catppuccin Mocha (`themes/catppuccin-mocha.ron`) |
| **Zed** | [`config/zed`](config/zed) | Dark mode (`Tailwind Syntax`), `Material Icon Theme`, JetBrains base keymap |
| **GTK 3 / 4 & Qt** | [`config/gtk-3.0`](config/gtk-3.0), [`config/gtk-4.0`](config/gtk-4.0), [`config/environment.d`](config/environment.d) | Consistent `Adwaita-dark` + `Papirus-Dark` icon theme across GTK and Qt (`QT_QPA_PLATFORMTHEME=gtk3`) |
| **Fontconfig** | [`config/fontconfig`](config/fontconfig) | System-wide `sans-serif` fallback chain: `Noto Sans` → `Vazirmatn` → `Noto Sans CJK SC` → `Noto Color Emoji` |

---

## 🎨 Palette

Built around **Catppuccin Mocha** for visual consistency across terminal, shell, file manager, and music player:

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

### Core Tools
* [Kitty](https://sw.kovidgoyal.net/kitty/)
* [Fish](https://fishshell.com/)
* [Fastfetch](https://github.com/fastfetch-cli/fastfetch) + [fzf](https://github.com/junegunn/fzf) *(for `fftheme` live preview)*
* [Yazi](https://yazi-rs.github.io/)
* [rmpc](https://mierak.github.io/rmpc/) *(optional, MPD client)*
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

## 🚀 Installation

Clone the repository and run the included installer (existing configs are automatically backed up to `~/.config/.dotfiles-backup-<timestamp>`):

```bash
git clone https://github.com/ahbandegan/dotfiles.git ~/.dotfiles
cd ~/.dotfiles
chmod +x install.sh
./install.sh
```

### Selective Install or Copy Mode

```bash
# Install only specific configs (symlinked by default)
./install.sh kitty fish fastfetch yazi

# Copy files instead of symlinking
./install.sh --copy
```

After installing fontconfig, refresh the font cache:

```bash
fc-cache -fv
```

---

## ⌨️ Useful Shortcuts & Helpers

### Kitty
| Shortcut | Action |
| :--- | :--- |
| `Ctrl + F` | Interactive scrollback search (`search.py`) |
| `Ctrl + Shift + H` / `N` | Horizontal / vertical split in current directory |
| `Ctrl + Shift + Q` | Close current pane/window |
| `Ctrl + Shift + M` | Open `kew` music player tab |
| `Ctrl + Shift + P` | Open RTL Persian Fish tab (`bicon.bin fish`) |
| `Ctrl + Shift + F5` | Reload `kitty.conf` |

### Fish
| Command | Action |
| :--- | :--- |
| `fftheme` | Interactive Fastfetch theme switcher with live `fzf` preview |
| `fftheme <name>` | Switch directly (`catppuccin-mocha`, `dracula`, `tokyo-night`, `nord`, `gruvbox`, `crimson-noir`) |
| `fftheme random` | Apply a random Fastfetch theme |
| `y` | Launch Yazi and `cd` into the last visited directory on exit |
| `fa [cmd\|text]` | Run a command or render Persian text with RTL support |
| `fap` | Pipe Persian text through `fribidi` |

---

## 📁 Structure

```text
.
├── config/
│   ├── environment.d/   # Qt -> GTK3 dark theme integration
│   ├── fastfetch/       # Logo + 6 switchable themes
│   ├── fish/            # Prompt, functions, completions & conf.d
│   ├── fontconfig/      # Noto + Vazirmatn + Emoji fallback
│   ├── gtk-3.0/         # Adwaita-dark + Papirus-Dark
│   ├── gtk-4.0/         # Adwaita-dark + Papirus-Dark
│   ├── kitty/           # Config, Catppuccin Mocha theme, 10 custom themes & kittens
│   ├── rmpc/            # MPD TUI config & Catppuccin Mocha theme
│   ├── yazi/            # Layout, native Catppuccin Mocha theme & keymap
│   └── zed/             # Editor appearance settings
├── install.sh           # Backup-safe symlink/copy installer
└── LICENSE
```

---

## 📄 License

Distributed under the [MIT License](LICENSE).
