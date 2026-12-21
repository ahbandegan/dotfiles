#!/usr/bin/env python3
"""Render a crisp 24-bit RGB terminal preview card for a Kitty .conf theme file."""
import os
import re
import sys

HEX_RE = re.compile(r"^#?([0-9a-fA-F]{6})$")

def parse_hex(val, default=(30, 30, 46)):
    m = HEX_RE.match(val.strip())
    if not m:
        return default
    h = m.group(1)
    return int(h[0:2], 16), int(h[2:4], 16), int(h[4:6], 16)

def fg(rgb):
    return f"\033[38;2;{rgb[0]};{rgb[1]};{rgb[2]}m"

def bg(rgb):
    return f"\033[48;2;{rgb[0]};{rgb[1]};{rgb[2]}m"

RST = "\033[0m"
BOLD = "\033[1m"

def parse_theme(path):
    cfg = {}
    with open(path, encoding="utf-8", errors="ignore") as f:
        for line in f:
            line = line.strip()
            if not line or line.startswith("#"):
                continue
            parts = line.split()
            if len(parts) >= 2 and HEX_RE.match(parts[1]):
                cfg[parts[0]] = parts[1].lower()
    return cfg

def render(path):
    name = os.path.splitext(os.path.basename(path))[0]
    cfg = parse_theme(path)

    bg_hex = cfg.get("background", "#1e1e2e")
    fg_hex = cfg.get("foreground", "#cdd6f4")
    cur_hex = cfg.get("cursor", fg_hex)
    sel_bg = cfg.get("selection_background", cfg.get("color4", "#45475a"))
    sel_fg = cfg.get("selection_foreground", bg_hex)
    tab_act_bg = cfg.get("active_tab_background", cfg.get("color4", "#89b4fa"))
    tab_act_fg = cfg.get("active_tab_foreground", bg_hex)
    tab_in_bg = cfg.get("inactive_tab_background", cfg.get("color0", "#313244"))
    tab_in_fg = cfg.get("inactive_tab_foreground", fg_hex)

    c = {}
    defaults = [
        "#45475a", "#f38ba8", "#a6e3a1", "#f9e2af",
        "#89b4fa", "#cba6f7", "#94e2d5", "#bac2de",
        "#585b70", "#f38ba8", "#a6e3a1", "#f9e2af",
        "#89b4fa", "#cba6f7", "#94e2d5", "#cdd6f4",
    ]
    for i in range(16):
        c[i] = cfg.get(f"color{i}", defaults[i])

    BG = bg(parse_hex(bg_hex))
    FG = fg(parse_hex(fg_hex))
    W = 54

    def pad_line(content, visible_len):
        pad = max(0, W - visible_len)
        return f"{BG}{FG}  {content}{BG}{' ' * pad}  {RST}"

    # Header
    print()
    print(f"  {BOLD}{fg(parse_hex(c[5]))}󰄛 Kitty Theme:{RST} {BOLD}{name}{RST}")
    print(f"  {fg(parse_hex(c[8]))}BG {bg_hex}  •  FG {fg_hex}  •  Cursor {cur_hex}{RST}")
    print()

    # Simulated Kitty Tab Bar
    t1 = f"{bg(parse_hex(tab_act_bg))}{fg(parse_hex(tab_act_fg))}{BOLD} 1  fish {RST}"
    t2 = f"{bg(parse_hex(tab_in_bg))}{fg(parse_hex(tab_in_fg))} 2 nvim {RST}"
    t3 = f"{bg(parse_hex(tab_in_bg))}{fg(parse_hex(tab_in_fg))} 3 htop {RST}"
    rest_tab = max(0, W + 4 - 26)
    print(f"  {t1}{t2}{t3}{bg(parse_hex(tab_in_bg))}{' ' * rest_tab}{RST}")

    # Simulated Terminal Window Body
    print("  " + pad_line("", 0))
    l1 = f"{fg(parse_hex(c[2]))}ghost_kernel{fg(parse_hex(c[8]))}@{fg(parse_hex(c[4]))}archlinux {fg(parse_hex(c[5]))}~/projects {fg(parse_hex(c[6]))}❯ {FG}ls -la"
    print("  " + pad_line(l1, 41))

    l2 = f"{fg(parse_hex(c[4]))}drwxr-xr-x {fg(parse_hex(c[3]))}ghost {fg(parse_hex(c[6]))}config/  {fg(parse_hex(c[2]))}run.sh*  {FG}README.md"
    print("  " + pad_line(l2, 46))

    print("  " + pad_line("", 0))
    l3 = f"{fg(parse_hex(c[5]))}def {fg(parse_hex(c[4]))}greet{FG}({fg(parse_hex(c[3]))}name{FG}):"
    print("  " + pad_line(l3, 16))

    l4 = f"    {fg(parse_hex(c[1]))}return {fg(parse_hex(c[2]))}f\"Hello, {{name}}!\"  {fg(parse_hex(c[8]))}# ready"
    print("  " + pad_line(l4, 37))

    l5 = f"    {bg(parse_hex(sel_bg))}{fg(parse_hex(sel_fg))} selected text {BG}{FG}  {bg(parse_hex(cur_hex))} {BG}"
    print("  " + pad_line(l5, 22))
    print("  " + pad_line("", 0))

    # Color Swatch Palette inside terminal BG
    row1 = " ".join(f"{bg(parse_hex(c[i]))}    {BG}" for i in range(8))
    row2 = " ".join(f"{bg(parse_hex(c[i]))}    {BG}" for i in range(8, 16))
    print("  " + pad_line(f"{fg(parse_hex(c[8]))}Normal 0-7:{BG}  {row1}", 52))
    print("  " + pad_line(f"{fg(parse_hex(c[8]))}Bright 8-15:{BG} {row2}", 52))
    print("  " + pad_line("", 0))
    print()

    # Hex table below card
    labels = ["Blk", "Red", "Grn", "Yel", "Blu", "Mag", "Cyn", "Wht"]
    for i in range(8):
        n_box = f"{bg(parse_hex(c[i]))}  {RST}"
        b_box = f"{bg(parse_hex(c[i+8]))}  {RST}"
        print(f"  {n_box} {labels[i]} {c[i]}    {b_box} Br{labels[i]} {c[i+8]}")

if __name__ == "__main__":
    if len(sys.argv) < 2 or not os.path.isfile(sys.argv[1]):
        print("Theme file not found.")
        sys.exit(1)
    render(sys.argv[1])
