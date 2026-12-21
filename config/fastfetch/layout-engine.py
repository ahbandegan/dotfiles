#!/usr/bin/env python3
"""Modular Fastfetch layout & palette generator.
Renders any of the 18 color palettes in any of the 12 spec display layouts.
"""
import json
import os
import sys

THEMES_DIR = os.path.expanduser("~/.config/fastfetch/themes")
LAYOUT_FILE = os.path.expanduser("~/.config/fastfetch/.layout")

LAYOUTS = [
    ("sections",   "Boxed card with titled sections (Environment / Hardware / Status)"),
    ("clean-box",  "Boxed card with clean unlabeled horizontal dividers"),
    ("dash-card",  "Bold thick frame (┏━┃┗) with dashed dividers & ▰▱ bars"),
    ("cyber-grid", "Double-line futuristic frame (╔═║╚) with diamond ◆ swatches"),
    ("retro-term", "Classic sharp TUI box (┌─│└) with [####----] ASCII bars"),
    ("tree",       "Unix tree hierarchy (├─ / └─) with gradient branch lines"),
    ("accent-bar", "Modern thick gradient left rail (▎) without horizontal lines"),
    ("pills",      "Rounded Nerd Font pill badges ( icon ) & block bars"),
    ("hud",        "Sci-fi telemetry HUD with ◈ headers & ▰▱ energy bars"),
    ("zen-icons",  "Ultra-clean icon-only keys (zero text labels) & dotted rail"),
    ("compact",    "Compact 11-line floating mini-box with core hardware & OS"),
    ("minimal",    "Ultra-clean 8-line frameless minimalist layout"),
]

# 18 curated color palettes (9 gradient stops + semantic accent colors)
PALETTES = {
    "catppuccin-mocha": {
        "label": "{##f5c2e7}Catppuccin {##cba6f7}Mocha",
        "grad": ["#f5c2e7", "#e0b4ef", "#cba6f7", "#c0b2fb", "#b4befe", "#9fb9fc", "#89b4fa", "#7ec0f3", "#74c7ec"],
        "output": "#cdd6f4", "muted": "#6c7086", "track": "#45475a", "sep": "#cba6f7",
        "c1": "#89b4fa", "c2": "#94e2d5", "c3": "#a6e3a1", "c4": "#f9e2af",
        "c5": "#cba6f7", "c6": "#f5c2e7", "c7": "#fab387", "c8": "#f38ba8",
        "p_green": "#a6e3a1", "p_yellow": "#f9e2af", "p_red": "#f38ba8",
        "user": "#f5c2e7", "host": "#b4befe",
    },
    "dracula": {
        "label": "{##ff79c6}Dra{##bd93f9}cula",
        "grad": ["#ff79c6", "#ef7fd2", "#df85df", "#ce8cec", "#bd93f9", "#b1a8fa", "#a4bdfb", "#98d3fc", "#8be9fd"],
        "output": "#f8f8f2", "muted": "#6272a4", "track": "#44475a", "sep": "#bd93f9",
        "c1": "#bd93f9", "c2": "#8be9fd", "c3": "#50fa7b", "c4": "#f1fa8c",
        "c5": "#ff79c6", "c6": "#8be9fd", "c7": "#ffb86c", "c8": "#ff5555",
        "p_green": "#50fa7b", "p_yellow": "#f1fa8c", "p_red": "#ff5555",
        "user": "#ff79c6", "host": "#bd93f9",
    },
    "tokyo-night": {
        "label": "{##7dcfff}Tokyo {##bb9af7}Night",
        "grad": ["#7dcfff", "#7cc4fd", "#7bb9fb", "#7badf9", "#7aa2f7", "#8aa0f7", "#9a9ef7", "#ab9cf7", "#bb9af7"],
        "output": "#c0caf5", "muted": "#565f89", "track": "#3b4261", "sep": "#7aa2f7",
        "c1": "#7aa2f7", "c2": "#7dcfff", "c3": "#9ece6a", "c4": "#e0af68",
        "c5": "#bb9af7", "c6": "#2ac3de", "c7": "#ff9e64", "c8": "#f7768e",
        "p_green": "#9ece6a", "p_yellow": "#e0af68", "p_red": "#f7768e",
        "user": "#bb9af7", "host": "#7dcfff",
    },
    "nord": {
        "label": "{##8fbcbb}Nord {##88c0d0}Frost",
        "grad": ["#8fbcbb", "#8cbec6", "#88c0d0", "#85b6cb", "#83acc6", "#81a1c1", "#7596ba", "#6a8cb3", "#5e81ac"],
        "output": "#eceff4", "muted": "#4c566a", "track": "#434c5e", "sep": "#88c0d0",
        "c1": "#81a1c1", "c2": "#88c0d0", "c3": "#a3be8c", "c4": "#ebcb8b",
        "c5": "#b48ead", "c6": "#8fbcbb", "c7": "#d08770", "c8": "#bf616a",
        "p_green": "#a3be8c", "p_yellow": "#ebcb8b", "p_red": "#bf616a",
        "user": "#88c0d0", "host": "#81a1c1",
    },
    "gruvbox": {
        "label": "{##fabd2f}Gruvbox {##fe8019}Dark",
        "grad": ["#fabd2f", "#fbad29", "#fc9e24", "#fd8f1e", "#fe8019", "#fd7220", "#fc6427", "#fc572d", "#fb4934"],
        "output": "#ebdbb2", "muted": "#7c6f64", "track": "#504945", "sep": "#fe8019",
        "c1": "#83a598", "c2": "#8ec07c", "c3": "#b8bb26", "c4": "#fabd2f",
        "c5": "#d3869b", "c6": "#8ec07c", "c7": "#fe8019", "c8": "#fb4934",
        "p_green": "#b8bb26", "p_yellow": "#fabd2f", "p_red": "#fb4934",
        "user": "#fe8019", "host": "#fabd2f",
    },
    "crimson-noir": {
        "label": "{##e63946}Crimson {##a1a1aa}Noir",
        "grad": ["#fb7185", "#f45f74", "#ef4f62", "#ea4353", "#e63946", "#d12f3d", "#b82534", "#9e1c2b", "#851523"],
        "output": "#e4e4e7", "muted": "#71717a", "track": "#3f3f46", "sep": "#e63946",
        "c1": "#e63946", "c2": "#ff6b6b", "c3": "#a1a1aa", "c4": "#f59e0b",
        "c5": "#ef4444", "c6": "#fb7185", "c7": "#f97316", "c8": "#e63946",
        "p_green": "#a1a1aa", "p_yellow": "#f59e0b", "p_red": "#e63946",
        "user": "#e63946", "host": "#f4f4f5",
    },
    "rose-pine": {
        "label": "{##ebbcba}Rosé {##c4a7e7}Pine",
        "grad": ["#ebbcba", "#e0b5c8", "#d5afd7", "#c4a7e7", "#b5b6e2", "#a8c3dd", "#9ccfd8", "#67a1b3", "#31748f"],
        "output": "#e0def4", "muted": "#6e6a86", "track": "#403d52", "sep": "#ebbcba",
        "c1": "#ebbcba", "c2": "#9ccfd8", "c3": "#9ccfd8", "c4": "#f6c177",
        "c5": "#c4a7e7", "c6": "#ebbcba", "c7": "#f6c177", "c8": "#eb6f92",
        "p_green": "#9ccfd8", "p_yellow": "#f6c177", "p_red": "#eb6f92",
        "user": "#ebbcba", "host": "#c4a7e7",
    },
    "everforest": {
        "label": "{##a7c080}Ever{##83c092}forest",
        "grad": ["#dbbc7f", "#c4be80", "#a7c080", "#95c089", "#83c092", "#81bda2", "#7fbbb3", "#6da496", "#5c8d76"],
        "output": "#d3c6aa", "muted": "#859289", "track": "#475258", "sep": "#a7c080",
        "c1": "#a7c080", "c2": "#83c092", "c3": "#a7c080", "c4": "#dbbc7f",
        "c5": "#d699b6", "c6": "#7fbbb3", "c7": "#e69875", "c8": "#e67e80",
        "p_green": "#a7c080", "p_yellow": "#dbbc7f", "p_red": "#e67e80",
        "user": "#dbbc7f", "host": "#a7c080",
    },
    "kanagawa": {
        "label": "{##e6c384}Kana{##7e9cd8}gawa",
        "grad": ["#e6c384", "#f2b175", "#ffa066", "#e88f80", "#d27e99", "#b37ea8", "#957fb8", "#898ec8", "#7e9cd8"],
        "output": "#dcd7ba", "muted": "#727169", "track": "#363646", "sep": "#d27e99",
        "c1": "#7e9cd8", "c2": "#7fb4ca", "c3": "#98bb6c", "c4": "#e6c384",
        "c5": "#d27e99", "c6": "#7fb4ca", "c7": "#ffa066", "c8": "#e46876",
        "p_green": "#98bb6c", "p_yellow": "#e6c384", "p_red": "#e46876",
        "user": "#e6c384", "host": "#7e9cd8",
    },
    "cyber-neon": {
        "label": "{##00ffcc}Cyber {##ff00ff}Neon",
        "grad": ["#00ffcc", "#00e5e0", "#00ccff", "#33aaff", "#7777ff", "#bb44ff", "#ff00ff", "#ff00aa", "#ff0055"],
        "output": "#e6fff9", "muted": "#ff00ff", "track": "#1f2937", "sep": "#ff00ff",
        "c1": "#00ffcc", "c2": "#00ccff", "c3": "#00ff88", "c4": "#ffee00",
        "c5": "#ff00ff", "c6": "#00ffd5", "c7": "#ffee00", "c8": "#ff0055",
        "p_green": "#00ff88", "p_yellow": "#ffee00", "p_red": "#ff0055",
        "user": "#00ffcc", "host": "#00ccff",
    },
    "ice-blue": {
        "label": "{##bae6fd}Ice {##38bdf8}Blue",
        "grad": ["#e6f1ff", "#bae6fd", "#7dd3fc", "#5cc8fa", "#38bdf8", "#22d3ee", "#60a5fa", "#818cf8", "#a78bfa"],
        "output": "#e6f1ff", "muted": "#334155", "track": "#1e293b", "sep": "#38bdf8",
        "c1": "#7dd3fc", "c2": "#22d3ee", "c3": "#4ade80", "c4": "#facc15",
        "c5": "#a78bfa", "c6": "#67e8f9", "c7": "#facc15", "c8": "#ff6b6b",
        "p_green": "#4ade80", "p_yellow": "#facc15", "p_red": "#ff6b6b",
        "user": "#7dd3fc", "host": "#a78bfa",
    },
    "oled-mono": {
        "label": "{##ffffff}OLED {##71717a}Mono",
        "grad": ["#ffffff", "#e4e4e7", "#d4d4d8", "#b8b8c0", "#a1a1aa", "#8a8a93", "#71717a", "#5c5c64", "#4a4a52"],
        "output": "#f4f4f5", "muted": "#52525b", "track": "#27272a", "sep": "#71717a",
        "c1": "#ffffff", "c2": "#d4d4d8", "c3": "#a1a1aa", "c4": "#d4d4d8",
        "c5": "#e4e4e7", "c6": "#d4d4d8", "c7": "#d4d4d8", "c8": "#e4e4e7",
        "p_green": "#e4e4e7", "p_yellow": "#a1a1aa", "p_red": "#ffffff",
        "user": "#ffffff", "host": "#a1a1aa",
    },
    "synthwave": {
        "label": "{##ff7edb}Synth{##36f9f6}wave '84",
        "grad": ["#fede5d", "#ff9b54", "#ff7edb", "#f953c6", "#d946ef", "#9d4edd", "#6c5ce7", "#48bfe3", "#36f9f6"],
        "output": "#f8f8ff", "muted": "#726a95", "track": "#34294f", "sep": "#ff7edb",
        "c1": "#36f9f6", "c2": "#ff7edb", "c3": "#72f1b8", "c4": "#fede5d",
        "c5": "#ff7edb", "c6": "#36f9f6", "c7": "#ff8b39", "c8": "#fe4450",
        "p_green": "#72f1b8", "p_yellow": "#fede5d", "p_red": "#fe4450",
        "user": "#ff7edb", "host": "#36f9f6",
    },
    "solarized-dark": {
        "label": "{##2aa198}Solarized {##268bd2}Dark",
        "grad": ["#b58900", "#859900", "#589d4c", "#2aa198", "#2896b5", "#268bd2", "#497ecb", "#6c71c4", "#8c5eb0"],
        "output": "#eee8d5", "muted": "#586e75", "track": "#073642", "sep": "#2aa198",
        "c1": "#268bd2", "c2": "#2aa198", "c3": "#859900", "c4": "#b58900",
        "c5": "#6c71c4", "c6": "#2aa198", "c7": "#cb4b16", "c8": "#dc322f",
        "p_green": "#859900", "p_yellow": "#b58900", "p_red": "#dc322f",
        "user": "#2aa198", "host": "#268bd2",
    },
    "ayu-mirage": {
        "label": "{##ffcc66}Ayu {##73d0ff}Mirage",
        "grad": ["#ffcc66", "#ffad66", "#f28779", "#df9bb4", "#d4bfff", "#a4c8ff", "#73d0ff", "#84dbe5", "#95e6cb"],
        "output": "#cbccc6", "muted": "#5c6773", "track": "#33415e", "sep": "#ffcc66",
        "c1": "#73d0ff", "c2": "#95e6cb", "c3": "#bae67e", "c4": "#ffcc66",
        "c5": "#d4bfff", "c6": "#73d0ff", "c7": "#ffad66", "c8": "#f28779",
        "p_green": "#bae67e", "p_yellow": "#ffcc66", "p_red": "#f28779",
        "user": "#ffcc66", "host": "#73d0ff",
    },
    "onedark": {
        "label": "{##61afef}One {##c678dd}Dark Pro",
        "grad": ["#56b6c2", "#5cb2d8", "#61afef", "#7d9fe9", "#988fe3", "#b083e0", "#c678dd", "#d372a9", "#e06c75"],
        "output": "#abb2bf", "muted": "#5c6370", "track": "#3e4451", "sep": "#61afef",
        "c1": "#61afef", "c2": "#56b6c2", "c3": "#98c379", "c4": "#e5c07b",
        "c5": "#c678dd", "c6": "#56b6c2", "c7": "#d19a66", "c8": "#e06c75",
        "p_green": "#98c379", "p_yellow": "#e5c07b", "p_red": "#e06c75",
        "user": "#61afef", "host": "#c678dd",
    },
    "matrix": {
        "label": "{##b7ffca}Mat{##00e676}rix",
        "grad": ["#d4ffe0", "#a6ffbe", "#73ff9b", "#40f97b", "#00e676", "#00c853", "#00a844", "#008535", "#006628"],
        "output": "#d4ffe0", "muted": "#2d6a4f", "track": "#1b4332", "sep": "#00e676",
        "c1": "#73ff9b", "c2": "#00e676", "c3": "#a6ffbe", "c4": "#52b788",
        "c5": "#40f97b", "c6": "#00c853", "c7": "#74c69d", "c8": "#00e676",
        "p_green": "#00e676", "p_yellow": "#73ff9b", "p_red": "#d4ffe0",
        "user": "#a6ffbe", "host": "#00e676",
    },
    "sunset-ember": {
        "label": "{##ffe066}Sunset {##e83f6f}Ember",
        "grad": ["#ffe066", "#ffc255", "#ff9e4a", "#ff7847", "#f5535e", "#e83f6f", "#c92f76", "#9f2278", "#721b7a"],
        "output": "#fff1e6", "muted": "#7d5a6a", "track": "#3d2438", "sep": "#ff7847",
        "c1": "#ffe066", "c2": "#ff9e4a", "c3": "#ffb703", "c4": "#ffe066",
        "c5": "#e83f6f", "c6": "#ff7847", "c7": "#ff9e4a", "c8": "#e83f6f",
        "p_green": "#ffe066", "p_yellow": "#ff9e4a", "p_red": "#e83f6f",
        "user": "#ffe066", "host": "#e83f6f",
    },
}

def lerp_hex(h1, h2, t):
    r1, g1, b1 = int(h1[1:3], 16), int(h1[3:5], 16), int(h1[5:7], 16)
    r2, g2, b2 = int(h2[1:3], 16), int(h2[3:5], 16), int(h2[5:7], 16)
    r = int(round(r1 + (r2 - r1) * t))
    g = int(round(g1 + (g2 - g1) * t))
    b = int(round(b1 + (b2 - b1) * t))
    return f"#{r:02x}{g:02x}{b:02x}"

def grad_at(grad, idx, total):
    if total <= 1:
        return grad[0]
    pos = (idx / (total - 1)) * (len(grad) - 1)
    lo = int(pos)
    hi = min(len(grad) - 1, lo + 1)
    return lerp_hex(grad[lo], grad[hi], pos - lo)

def build_config(palette_name, layout_name):
    p = PALETTES.get(palette_name, PALETTES["catppuccin-mocha"])
    g = p["grad"]
    logo_colors = {str(i + 1): g[i] for i in range(9)}

    base = {
        "$schema": "https://github.com/fastfetch-cli/fastfetch/raw/dev/doc/json_schema.json",
        "logo": {
            "type": "file",
            "source": "~/.config/fastfetch/logo-gradient.txt",
            "color": logo_colors,
            "padding": {"top": 1, "left": 2, "right": 3},
        },
        "display": {
            "separator": " 󰁔 ",
            "color": {
                "keys": p["c1"],
                "title": p["user"],
                "output": p["output"],
                "separator": p["sep"],
            },
            "bar": {
                "char": {"elapsed": "━", "total": "─"},
                "border": {"left": "", "right": ""},
                "width": 10,
                "color": {"elapsed": "auto", "total": p["track"]},
            },
            "percent": {
                "type": 3,
                "ndigits": 0,
                "color": {"green": p["p_green"], "yellow": p["p_yellow"], "red": p["p_red"]},
            },
        },
    }

    if layout_name in ("sections", "clean-box"):
        n = 23
        def rc(i): return "{#" + grad_at(g, i, n) + "}"
        titled = (layout_name == "sections")
        div1 = f"{rc(5)}├── {{#{g[0]}}}󰇄 Environment {rc(5)}─────────────────────────────" if titled else f"{rc(5)}├──────────────────────────────────────────────"
        div2 = f"{rc(10)}├── {{#{g[2]}}} Hardware {rc(10)}────────────────────────────────" if titled else f"{rc(10)}├──────────────────────────────────────────────"
        div3 = f"{rc(15)}├── {{#{g[4]}}}󰀂 Status {rc(15)}──────────────────────────────────" if titled else f"{rc(15)}├──────────────────────────────────────────────"
        base["modules"] = [
            "break",
            {"type": "title", "format": f"{rc(0)}╭── {{#{g[2]}}}  {{#{p['user']}}}{{user-name}}{{#{p['muted']}}}@{{#{p['host']}}}{{host-name}} {rc(1)}─────────────────"},
            {"type": "os",       "key": f"{rc(1)}│  {{#{p['c1']}}} OS      "},
            {"type": "kernel",   "key": f"{rc(2)}│  {{#{p['c2']}}} Kernel  ", "format": "{release}"},
            {"type": "uptime",   "key": f"{rc(3)}│  {{#{p['c3']}}}󰅐 Uptime  "},
            {"type": "packages", "key": f"{rc(4)}│  {{#{p['c4']}}}󰏖 Packages"},
            {"type": "custom",   "format": div1},
            {"type": "shell",    "key": f"{rc(6)}│  {{#{p['c5']}}} Shell   "},
            {"type": "terminal", "key": f"{rc(7)}│  {{#{p['c6']}}} Terminal"},
            {"type": "wm",       "key": f"{rc(8)}│  {{#{p['c1']}}} WM      "},
            {"type": "custom",   "key": f"{rc(9)}│  {{#{p['c5']}}}󰉼 Theme   ", "format": p["label"]},
            {"type": "custom",   "format": div2},
            {"type": "cpu",      "key": f"{rc(11)}│  {{#{p['c2']}}} CPU     ", "format": "{name} ({cores-logical})"},
            {"type": "gpu",      "key": f"{rc(12)}│  {{#{p['c3']}}}󰢮 GPU     ", "format": "{name}"},
            {"type": "memory",   "key": f"{rc(13)}│  {{#{p['c7']}}} Memory  ", "format": "{percentage-bar}  {used} / {total} ({percentage})"},
            {"type": "disk",     "key": f"{rc(14)}│  {{#{p['c8']}}}󰋊 Disk    ", "folders": "/", "format": "{size-percentage-bar}  {size-used} / {size-total} ({size-percentage})"},
            {"type": "custom",   "format": div3},
            {"type": "battery",  "key": f"{rc(16)}│  {{#{p['c3']}}}󰁹 Battery "},
            {"type": "localip",  "key": f"{rc(17)}│  {{#{p['c2']}}}󰩟 LocalIP ", "showPrefixLen": False, "compact": True},
            {"type": "datetime", "key": f"{rc(18)}│  {{#{p['c4']}}}󰃰 Date    ", "format": "{year}-{month-pretty}-{day-pretty}  {hour-pretty}:{minute-pretty}"},
            {"type": "media",    "key": f"{rc(19)}│  {{#{p['c6']}}}󰎆 Media   ", "format": "{artist} - {title}"},
            {"type": "custom",   "format": f"{rc(20)}├──────────────────────────────────────────────"},
            {"type": "colors",   "key": f"{rc(21)}│  {{#{p['c6']}}} Colors  ", "symbol": "circle"},
            {"type": "custom",   "format": f"{rc(22)}╰──────────────────────────────────────────────"},
        ]

    elif layout_name == "dash-card":
        n = 23
        def rc(i): return "{#" + grad_at(g, i, n) + "}"
        base["display"]["separator"] = " ❯ "
        base["display"]["bar"] = {
            "char": {"elapsed": "▰", "total": "▱"},
            "border": {"left": "", "right": ""},
            "width": 10,
            "color": {"elapsed": "auto", "total": p["track"]},
        }
        base["modules"] = [
            "break",
            {"type": "title", "format": f"{rc(0)}┏━━ {{#{g[2]}}}  {{#{p['user']}}}{{user-name}}{{#{p['muted']}}}@{{#{p['host']}}}{{host-name}} {rc(1)}━━━━━━━━━━━━━━━━━"},
            {"type": "os",       "key": f"{rc(1)}┃  {{#{p['c1']}}} OS      "},
            {"type": "kernel",   "key": f"{rc(2)}┃  {{#{p['c2']}}} Kernel  ", "format": "{release}"},
            {"type": "uptime",   "key": f"{rc(3)}┃  {{#{p['c3']}}}󰅐 Uptime  "},
            {"type": "packages", "key": f"{rc(4)}┃  {{#{p['c4']}}}󰏖 Packages"},
            {"type": "custom",   "format": f"{rc(5)}┠┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄"},
            {"type": "shell",    "key": f"{rc(6)}┃  {{#{p['c5']}}} Shell   "},
            {"type": "terminal", "key": f"{rc(7)}┃  {{#{p['c6']}}} Terminal"},
            {"type": "wm",       "key": f"{rc(8)}┃  {{#{p['c1']}}} WM      "},
            {"type": "custom",   "key": f"{rc(9)}┃  {{#{p['c5']}}}󰉼 Theme   ", "format": p["label"]},
            {"type": "custom",   "format": f"{rc(10)}┠┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄"},
            {"type": "cpu",      "key": f"{rc(11)}┃  {{#{p['c2']}}} CPU     ", "format": "{name} ({cores-logical})"},
            {"type": "gpu",      "key": f"{rc(12)}┃  {{#{p['c3']}}}󰢮 GPU     ", "format": "{name}"},
            {"type": "memory",   "key": f"{rc(13)}┃  {{#{p['c7']}}} Memory  ", "format": "{percentage-bar}  {used} / {total} ({percentage})"},
            {"type": "disk",     "key": f"{rc(14)}┃  {{#{p['c8']}}}󰋊 Disk    ", "folders": "/", "format": "{size-percentage-bar}  {size-used} / {size-total} ({size-percentage})"},
            {"type": "custom",   "format": f"{rc(15)}┠┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄"},
            {"type": "battery",  "key": f"{rc(16)}┃  {{#{p['c3']}}}󰁹 Battery "},
            {"type": "localip",  "key": f"{rc(17)}┃  {{#{p['c2']}}}󰩟 LocalIP ", "showPrefixLen": False, "compact": True},
            {"type": "datetime", "key": f"{rc(18)}┃  {{#{p['c4']}}}󰃰 Date    ", "format": "{year}-{month-pretty}-{day-pretty}  {hour-pretty}:{minute-pretty}"},
            {"type": "media",    "key": f"{rc(19)}┃  {{#{p['c6']}}}󰎆 Media   ", "format": "{artist} - {title}"},
            {"type": "custom",   "format": f"{rc(20)}┠┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄"},
            {"type": "colors",   "key": f"{rc(21)}┃  {{#{p['c6']}}} Colors  ", "symbol": "square"},
            {"type": "custom",   "format": f"{rc(22)}┗━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"},
        ]

    elif layout_name == "cyber-grid":
        n = 23
        def rc(i): return "{#" + grad_at(g, i, n) + "}"
        base["display"]["separator"] = " » "
        base["display"]["bar"] = {
            "char": {"elapsed": "█", "total": "░"},
            "border": {"left": "[", "right": "]"},
            "width": 10,
            "color": {"elapsed": "auto", "total": p["track"]},
        }
        base["modules"] = [
            "break",
            {"type": "title", "format": f"{rc(0)}╔══ {{#{g[2]}}}  {{#{p['user']}}}{{user-name}}{{#{p['muted']}}}@{{#{p['host']}}}{{host-name}} {rc(1)}═════════════════"},
            {"type": "os",       "key": f"{rc(1)}║  {{#{p['c1']}}} OS      "},
            {"type": "kernel",   "key": f"{rc(2)}║  {{#{p['c2']}}} Kernel  ", "format": "{release}"},
            {"type": "uptime",   "key": f"{rc(3)}║  {{#{p['c3']}}}󰅐 Uptime  "},
            {"type": "packages", "key": f"{rc(4)}║  {{#{p['c4']}}}󰏖 Packages"},
            {"type": "custom",   "format": f"{rc(5)}╠══ {{#{g[0]}}}ENV {rc(5)}═══════════════════════════════════════"},
            {"type": "shell",    "key": f"{rc(6)}║  {{#{p['c5']}}} Shell   "},
            {"type": "terminal", "key": f"{rc(7)}║  {{#{p['c6']}}} Terminal"},
            {"type": "wm",       "key": f"{rc(8)}║  {{#{p['c1']}}} WM      "},
            {"type": "custom",   "key": f"{rc(9)}║  {{#{p['c5']}}}󰉼 Theme   ", "format": p["label"]},
            {"type": "custom",   "format": f"{rc(10)}╠══ {{#{g[2]}}}SYS {rc(10)}═══════════════════════════════════════"},
            {"type": "cpu",      "key": f"{rc(11)}║  {{#{p['c2']}}} CPU     ", "format": "{name} ({cores-logical})"},
            {"type": "gpu",      "key": f"{rc(12)}║  {{#{p['c3']}}}󰢮 GPU     ", "format": "{name}"},
            {"type": "memory",   "key": f"{rc(13)}║  {{#{p['c7']}}} Memory  ", "format": "{percentage-bar} {used}/{total} ({percentage})"},
            {"type": "disk",     "key": f"{rc(14)}║  {{#{p['c8']}}}󰋊 Disk    ", "folders": "/", "format": "{size-percentage-bar} {size-used}/{size-total} ({size-percentage})"},
            {"type": "custom",   "format": f"{rc(15)}╠══ {{#{g[4]}}}NET {rc(15)}═══════════════════════════════════════"},
            {"type": "battery",  "key": f"{rc(16)}║  {{#{p['c3']}}}󰁹 Battery "},
            {"type": "localip",  "key": f"{rc(17)}║  {{#{p['c2']}}}󰩟 LocalIP ", "showPrefixLen": False, "compact": True},
            {"type": "datetime", "key": f"{rc(18)}║  {{#{p['c4']}}}󰃰 Date    ", "format": "{year}-{month-pretty}-{day-pretty}  {hour-pretty}:{minute-pretty}"},
            {"type": "media",    "key": f"{rc(19)}║  {{#{p['c6']}}}󰎆 Media   ", "format": "{artist} - {title}"},
            {"type": "custom",   "format": f"{rc(20)}╠══════════════════════════════════════════════"},
            {"type": "colors",   "key": f"{rc(21)}║  {{#{p['c6']}}} Colors  ", "symbol": "diamond"},
            {"type": "custom",   "format": f"{rc(22)}╚══════════════════════════════════════════════"},
        ]

    elif layout_name == "retro-term":
        n = 21
        def rc(i): return "{#" + grad_at(g, i, n) + "}"
        base["display"]["separator"] = " : "
        base["display"]["bar"] = {
            "char": {"elapsed": "#", "total": "-"},
            "border": {"left": "[", "right": "]"},
            "width": 10,
            "color": {"elapsed": "auto", "total": p["track"]},
        }
        base["modules"] = [
            "break",
            {"type": "title", "format": f"{rc(0)}┌──[ {{#{p['user']}}}{{user-name}}{{#{p['muted']}}}@{{#{p['host']}}}{{host-name}} {rc(0)}]──────────────────"},
            {"type": "os",       "key": f"{rc(1)}│ {{#{p['c1']}}}OS      "},
            {"type": "kernel",   "key": f"{rc(2)}│ {{#{p['c2']}}}KERNEL  ", "format": "{release}"},
            {"type": "uptime",   "key": f"{rc(3)}│ {{#{p['c3']}}}UPTIME  "},
            {"type": "packages", "key": f"{rc(4)}│ {{#{p['c4']}}}PKGS    "},
            {"type": "custom",   "format": f"{rc(5)}├──────────────────────────────────────────────"},
            {"type": "shell",    "key": f"{rc(6)}│ {{#{p['c5']}}}SHELL   "},
            {"type": "terminal", "key": f"{rc(7)}│ {{#{p['c6']}}}TERM    "},
            {"type": "wm",       "key": f"{rc(8)}│ {{#{p['c1']}}}WM      "},
            {"type": "custom",   "key": f"{rc(9)}│ {{#{p['c5']}}}THEME   ", "format": p["label"]},
            {"type": "custom",   "format": f"{rc(10)}├──────────────────────────────────────────────"},
            {"type": "cpu",      "key": f"{rc(11)}│ {{#{p['c2']}}}CPU     ", "format": "{name} ({cores-logical})"},
            {"type": "gpu",      "key": f"{rc(12)}│ {{#{p['c3']}}}GPU     ", "format": "{name}"},
            {"type": "memory",   "key": f"{rc(13)}│ {{#{p['c7']}}}MEMORY  ", "format": "{percentage-bar} {used}/{total} ({percentage})"},
            {"type": "disk",     "key": f"{rc(14)}│ {{#{p['c8']}}}DISK    ", "folders": "/", "format": "{size-percentage-bar} {size-used}/{size-total} ({size-percentage})"},
            {"type": "localip",  "key": f"{rc(15)}│ {{#{p['c2']}}}LOCALIP ", "showPrefixLen": False, "compact": True},
            {"type": "datetime", "key": f"{rc(16)}│ {{#{p['c4']}}}DATE    ", "format": "{year}-{month-pretty}-{day-pretty} {hour-pretty}:{minute-pretty}"},
            {"type": "custom",   "format": f"{rc(18)}├──────────────────────────────────────────────"},
            {"type": "colors",   "key": f"{rc(19)}│ {{#{p['c6']}}}PALETTE ", "symbol": "square"},
            {"type": "custom",   "format": f"{rc(20)}└──────────────────────────────────────────────"},
        ]

    elif layout_name == "tree":
        n = 21
        def rc(i): return "{#" + grad_at(g, i, n) + "}"
        base["display"]["separator"] = " ─ "
        base["modules"] = [
            "break",
            {"type": "title",    "format": f"{{#{g[0]}}} {{#{p['user']}}}{{user-name}}{{#{p['muted']}}}@{{#{p['host']}}}{{host-name}}"},
            {"type": "custom",   "format": f"{rc(1)}├── {{#{g[1]}}}󰌽 System"},
            {"type": "os",       "key": f"{rc(2)}│   ├── {{#{p['c1']}}}OS      "},
            {"type": "kernel",   "key": f"{rc(3)}│   ├── {{#{p['c2']}}}Kernel  ", "format": "{release}"},
            {"type": "uptime",   "key": f"{rc(4)}│   ├── {{#{p['c3']}}}Uptime  "},
            {"type": "packages", "key": f"{rc(5)}│   └── {{#{p['c4']}}}Packages"},
            {"type": "custom",   "format": f"{rc(6)}├── {{#{g[3]}}}󰇄 Session"},
            {"type": "shell",    "key": f"{rc(7)}│   ├── {{#{p['c5']}}}Shell   "},
            {"type": "terminal", "key": f"{rc(8)}│   ├── {{#{p['c6']}}}Terminal"},
            {"type": "wm",       "key": f"{rc(9)}│   ├── {{#{p['c1']}}}WM      "},
            {"type": "custom",   "key": f"{rc(10)}│   └── {{#{p['c5']}}}Theme   ", "format": p["label"]},
            {"type": "custom",   "format": f"{rc(11)}├── {{#{g[5]}}} Hardware"},
            {"type": "cpu",      "key": f"{rc(12)}│   ├── {{#{p['c2']}}}CPU     ", "format": "{name} ({cores-logical})"},
            {"type": "gpu",      "key": f"{rc(13)}│   ├── {{#{p['c3']}}}GPU     ", "format": "{name}"},
            {"type": "memory",   "key": f"{rc(14)}│   ├── {{#{p['c7']}}}Memory  ", "format": "{percentage-bar} {used} / {total}"},
            {"type": "disk",     "key": f"{rc(15)}│   └── {{#{p['c8']}}}Disk    ", "folders": "/", "format": "{size-percentage-bar} {size-used} / {size-total}"},
            {"type": "custom",   "format": f"{rc(16)}└── {{#{g[7]}}}󰀂 Live"},
            {"type": "localip",  "key": f"{rc(17)}    ├── {{#{p['c2']}}}LocalIP ", "showPrefixLen": False, "compact": True},
            {"type": "datetime", "key": f"{rc(18)}    ├── {{#{p['c4']}}}Date    ", "format": "{year}-{month-pretty}-{day-pretty}  {hour-pretty}:{minute-pretty}"},
            {"type": "colors",   "key": f"{rc(20)}    └── {{#{p['c6']}}}Colors  ", "symbol": "circle"},
        ]

    elif layout_name == "accent-bar":
        n = 18
        def rc(i): return "{#" + grad_at(g, i, n) + "}"
        base["modules"] = [
            "break",
            {"type": "title",    "format": f"{rc(0)}▎ {{#{g[1]}}}  {{#{p['user']}}}{{user-name}}{{#{p['muted']}}}@{{#{p['host']}}}{{host-name}}"},
            "break",
            {"type": "os",       "key": f"{rc(2)}▎ {{#{p['c1']}}} OS      "},
            {"type": "kernel",   "key": f"{rc(3)}▎ {{#{p['c2']}}} Kernel  ", "format": "{release}"},
            {"type": "uptime",   "key": f"{rc(4)}▎ {{#{p['c3']}}}󰅐 Uptime  "},
            {"type": "packages", "key": f"{rc(5)}▎ {{#{p['c4']}}}󰏖 Packages"},
            {"type": "shell",    "key": f"{rc(6)}▎ {{#{p['c5']}}} Shell   "},
            {"type": "terminal", "key": f"{rc(7)}▎ {{#{p['c6']}}} Terminal"},
            {"type": "wm",       "key": f"{rc(8)}▎ {{#{p['c1']}}} WM      "},
            {"type": "custom",   "key": f"{rc(9)}▎ {{#{p['c5']}}}󰉼 Theme   ", "format": p["label"]},
            "break",
            {"type": "cpu",      "key": f"{rc(11)}▎ {{#{p['c2']}}} CPU     ", "format": "{name} ({cores-logical})"},
            {"type": "gpu",      "key": f"{rc(12)}▎ {{#{p['c3']}}}󰢮 GPU     ", "format": "{name}"},
            {"type": "memory",   "key": f"{rc(13)}▎ {{#{p['c7']}}} Memory  ", "format": "{percentage-bar}  {used} / {total} ({percentage})"},
            {"type": "disk",     "key": f"{rc(14)}▎ {{#{p['c8']}}}󰋊 Disk    ", "folders": "/", "format": "{size-percentage-bar}  {size-used} / {size-total} ({size-percentage})"},
            {"type": "localip",  "key": f"{rc(15)}▎ {{#{p['c2']}}}󰩟 LocalIP ", "showPrefixLen": False, "compact": True},
            {"type": "datetime", "key": f"{rc(16)}▎ {{#{p['c4']}}}󰃰 Date    ", "format": "{year}-{month-pretty}-{day-pretty}  {hour-pretty}:{minute-pretty}"},
            "break",
            {"type": "colors",   "key": f"{rc(17)}▎ {{#{p['c6']}}} Colors  ", "symbol": "circle"},
        ]

    elif layout_name == "pills":
        def pill(col, icon, text):
            return f"{{#{col}}}{{#7}} {icon} {text} {{#27}}{{#}}"
        base["display"]["separator"] = "  "
        base["display"]["bar"] = {
            "char": {"elapsed": "█", "total": "─"},
            "border": {"left": "", "right": ""},
            "width": 10,
            "color": {"elapsed": "auto", "total": p["track"]},
        }
        base["modules"] = [
            "break",
            {"type": "title",    "format": f"{{#{g[0]}}}{{#7}}  {{user-name}}@{{host-name}} {{#27}}{{#}}"},
            "break",
            {"type": "os",       "key": pill(p["c1"], "", "OS  ")},
            {"type": "kernel",   "key": pill(p["c2"], "", "KRN "), "format": "{release}"},
            {"type": "uptime",   "key": pill(p["c3"], "󰅐", "UP  ")},
            {"type": "packages", "key": pill(p["c4"], "󰏖", "PKG ")},
            {"type": "shell",    "key": pill(p["c5"], "", "SH  ")},
            {"type": "terminal", "key": pill(p["c6"], "", "TRM ")},
            {"type": "wm",       "key": pill(p["c1"], "", "WM  ")},
            {"type": "custom",   "key": pill(p["c5"], "󰉼", "THM "), "format": p["label"]},
            "break",
            {"type": "cpu",      "key": pill(p["c2"], "", "CPU "), "format": "{name} ({cores-logical})"},
            {"type": "gpu",      "key": pill(p["c3"], "󰢮", "GPU "), "format": "{name}"},
            {"type": "memory",   "key": pill(p["c7"], "", "MEM "), "format": "{percentage-bar} {used} / {total}"},
            {"type": "disk",     "key": pill(p["c8"], "󰋊", "DSK "), "folders": "/", "format": "{size-percentage-bar} {size-used} / {size-total}"},
            {"type": "localip",  "key": pill(p["c2"], "󰩟", "NET "), "showPrefixLen": False, "compact": True},
            {"type": "datetime", "key": pill(p["c4"], "󰃰", "CLK "), "format": "{year}-{month-pretty}-{day-pretty}  {hour-pretty}:{minute-pretty}"},
            "break",
            {"type": "colors",   "key": pill(p["c6"], "", "CLR "), "symbol": "circle"},
        ]

    elif layout_name == "hud":
        n = 21
        def rc(i): return "{#" + grad_at(g, i, n) + "}"
        base["display"]["separator"] = " ▸ "
        base["display"]["bar"] = {
            "char": {"elapsed": "▰", "total": "▱"},
            "border": {"left": "", "right": ""},
            "width": 10,
            "color": {"elapsed": "auto", "total": p["track"]},
        }
        base["modules"] = [
            "break",
            {"type": "title",    "format": f"{rc(0)}◢◤ {{#{p['user']}}}{{user-name}}{{#{p['muted']}}} // {{#{p['host']}}}{{host-name}} {rc(1)}◥◣"},
            {"type": "custom",   "format": f"{rc(2)}◈ CORE ────────────────────────────────────────"},
            {"type": "os",       "key": f"{rc(3)}  ▕ {{#{p['c1']}}} OS      "},
            {"type": "kernel",   "key": f"{rc(4)}  ▕ {{#{p['c2']}}} Kernel  ", "format": "{release}"},
            {"type": "uptime",   "key": f"{rc(5)}  ▕ {{#{p['c3']}}}󰅐 Uptime  "},
            {"type": "packages", "key": f"{rc(6)}  ▕ {{#{p['c4']}}}󰏖 Packages"},
            {"type": "shell",    "key": f"{rc(7)}  ▕ {{#{p['c5']}}} Shell   "},
            {"type": "wm",       "key": f"{rc(8)}  ▕ {{#{p['c1']}}} WM      "},
            {"type": "custom",   "key": f"{rc(9)}  ▕ {{#{p['c5']}}}󰉼 Theme   ", "format": p["label"]},
            {"type": "custom",   "format": f"{rc(10)}◈ TELEMETRY ───────────────────────────────────"},
            {"type": "cpu",      "key": f"{rc(11)}  ▕ {{#{p['c2']}}} CPU     ", "format": "{name} ({cores-logical})"},
            {"type": "gpu",      "key": f"{rc(12)}  ▕ {{#{p['c3']}}}󰢮 GPU     ", "format": "{name}"},
            {"type": "memory",   "key": f"{rc(13)}  ▕ {{#{p['c7']}}} Memory  ", "format": "{percentage-bar} {used} / {total} ({percentage})"},
            {"type": "disk",     "key": f"{rc(14)}  ▕ {{#{p['c8']}}}󰋊 Disk    ", "folders": "/", "format": "{size-percentage-bar} {size-used} / {size-total} ({size-percentage})"},
            {"type": "custom",   "format": f"{rc(15)}◈ LINK ────────────────────────────────────────"},
            {"type": "localip",  "key": f"{rc(16)}  ▕ {{#{p['c2']}}}󰩟 IP      ", "showPrefixLen": False, "compact": True},
            {"type": "datetime", "key": f"{rc(17)}  ▕ {{#{p['c4']}}}󰃰 Time    ", "format": "{year}-{month-pretty}-{day-pretty}  {hour-pretty}:{minute-pretty}"},
            {"type": "media",    "key": f"{rc(18)}  ▕ {{#{p['c6']}}}󰎆 Media   ", "format": "{artist} - {title}"},
            {"type": "colors",   "key": f"{rc(19)}  ▕ {{#{p['c6']}}} Palette ", "symbol": "diamond"},
            {"type": "custom",   "format": f"{rc(20)}◥◣ ──────────────────────────────────────── ◢◤"},
        ]

    elif layout_name == "zen-icons":
        n = 15
        def rc(i): return "{#" + grad_at(g, i, n) + "}"
        base["display"]["separator"] = "  "
        base["display"]["bar"]["width"] = 10
        base["modules"] = [
            "break",
            "break",
            {"type": "title",    "format": f"{{#{g[0]}}}  {{#{p['user']}}}{{user-name}}{{#{p['muted']}}}@{{#{p['host']}}}{{host-name}}"},
            "break",
            {"type": "os",       "key": f"{rc(1)}┆ {{#{p['c1']}}}󰣇"},
            {"type": "kernel",   "key": f"{rc(2)}┆ {{#{p['c2']}}}", "format": "{release}"},
            {"type": "uptime",   "key": f"{rc(3)}┆ {{#{p['c3']}}}󰅐"},
            {"type": "packages", "key": f"{rc(4)}┆ {{#{p['c4']}}}󰏖"},
            {"type": "shell",    "key": f"{rc(5)}┆ {{#{p['c5']}}}"},
            {"type": "terminal", "key": f"{rc(6)}┆ {{#{p['c6']}}}"},
            {"type": "wm",       "key": f"{rc(7)}┆ {{#{p['c1']}}}"},
            {"type": "cpu",      "key": f"{rc(8)}┆ {{#{p['c2']}}}", "format": "{name}"},
            {"type": "gpu",      "key": f"{rc(9)}┆ {{#{p['c3']}}}󰢮", "format": "{name}"},
            {"type": "memory",   "key": f"{rc(10)}┆ {{#{p['c7']}}}", "format": "{percentage-bar} {used} / {total}"},
            {"type": "disk",     "key": f"{rc(11)}┆ {{#{p['c8']}}}󰋊", "folders": "/", "format": "{size-percentage-bar} {size-used} / {size-total}"},
            {"type": "datetime", "key": f"{rc(12)}┆ {{#{p['c4']}}}󰃰", "format": "{year}-{month-pretty}-{day-pretty}  {hour-pretty}:{minute-pretty}"},
            "break",
            {"type": "colors",   "key": f"{rc(14)}┆ {{#{p['c6']}}}", "symbol": "circle"},
        ]

    elif layout_name == "compact":
        n = 12
        def rc(i): return "{#" + grad_at(g, i, n) + "}"
        base["logo"]["padding"]["top"] = 0
        base["display"]["bar"]["width"] = 8
        base["modules"] = [
            "break",
            {"type": "title",  "format": f"{rc(0)}╭── {{#{g[2]}}}  {{#{p['user']}}}{{user-name}}{{#{p['muted']}}}@{{#{p['host']}}}{{host-name}} {rc(1)}────────────"},
            {"type": "os",     "key": f"{rc(1)}│ {{#{p['c1']}}} OS    "},
            {"type": "kernel", "key": f"{rc(2)}│ {{#{p['c2']}}} Kernel", "format": "{release}"},
            {"type": "uptime", "key": f"{rc(3)}│ {{#{p['c3']}}}󰅐 Uptime"},
            {"type": "shell",  "key": f"{rc(4)}│ {{#{p['c5']}}} Shell "},
            {"type": "wm",     "key": f"{rc(5)}│ {{#{p['c1']}}} WM    "},
            {"type": "cpu",    "key": f"{rc(6)}│ {{#{p['c2']}}} CPU   ", "format": "{name}"},
            {"type": "gpu",    "key": f"{rc(7)}│ {{#{p['c3']}}}󰢮 GPU   ", "format": "{name}"},
            {"type": "memory", "key": f"{rc(8)}│ {{#{p['c7']}}} Memory", "format": "{percentage-bar} {used} / {total}"},
            {"type": "disk",   "key": f"{rc(9)}│ {{#{p['c8']}}}󰋊 Disk  ", "folders": "/", "format": "{size-percentage-bar} {size-used} / {size-total}"},
            {"type": "colors", "key": f"{rc(10)}│ {{#{p['c6']}}} Colors", "symbol": "circle"},
            {"type": "custom", "format": f"{rc(11)}╰─────────────────────────────────────────"},
        ]

    elif layout_name == "minimal":
        base["logo"]["padding"]["top"] = 0
        base["display"]["separator"] = " › "
        base["display"]["color"]["separator"] = p["muted"]
        base["display"]["bar"]["width"] = 8
        base["modules"] = [
            "break",
            "break",
            {"type": "title",  "format": f"{{#{g[0]}}}  {{#{p['user']}}}{{user-name}}{{#{p['muted']}}}@{{#{p['host']}}}{{host-name}}"},
            {"type": "os",     "key": f"{{#{p['c1']}}}󰣇 os    "},
            {"type": "kernel", "key": f"{{#{p['c2']}}} kernel", "format": "{release}"},
            {"type": "uptime", "key": f"{{#{p['c3']}}}󰅐 uptime"},
            {"type": "wm",     "key": f"{{#{p['c5']}}} wm    "},
            {"type": "memory", "key": f"{{#{p['c7']}}} mem   ", "format": "{percentage-bar} {used} / {total}"},
            {"type": "disk",   "key": f"{{#{p['c8']}}}󰋊 disk  ", "folders": "/", "format": "{size-used} / {size-total} ({size-percentage})"},
            {"type": "colors", "key": f"{{#{p['c6']}}} colors", "symbol": "circle"},
        ]
    else:
        raise ValueError(f"Unknown layout: {layout_name}")

    return base

def main():
    if len(sys.argv) < 2:
        sys.exit(1)
    cmd = sys.argv[1]
    if cmd == "list":
        for name, desc in LAYOUTS:
            print(f"{name}\t{desc}")
    elif cmd == "preview":
        palette = sys.argv[2]
        layout = sys.argv[3]
        if palette.startswith("minimal-"):
            m = palette[len("minimal-"):]
            palette = {"catppuccin": "catppuccin-mocha", "tokyo": "tokyo-night", "mono": "oled-mono", "cyber": "cyber-neon"}.get(m, m)
        cfg = build_config(palette, layout)
        print(json.dumps(cfg, indent=2, ensure_ascii=False))
    elif cmd == "apply":
        layout = sys.argv[2]
        valid = [x[0] for x in LAYOUTS]
        if layout not in valid:
            print(f"Unknown layout: {layout}", file=sys.stderr)
            sys.exit(1)
        for palette_name in PALETTES:
            cfg = build_config(palette_name, layout)
            out_path = os.path.join(THEMES_DIR, f"{palette_name}.jsonc")
            with open(out_path, "w", encoding="utf-8") as f:
                json.dump(cfg, f, indent=2, ensure_ascii=False)
                f.write("\n")
        with open(LAYOUT_FILE, "w", encoding="utf-8") as f:
            f.write(layout + "\n")
    else:
        sys.exit(1)

if __name__ == "__main__":
    main()
