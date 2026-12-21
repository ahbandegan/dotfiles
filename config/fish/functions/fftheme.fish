function fftheme --description 'Interactive Fastfetch theme switcher with live fzf preview'
    set -l themes_dir "$HOME/.config/fastfetch/themes"
    set -l active_link "$HOME/.config/fastfetch/config.jsonc"

    if not test -d "$themes_dir"
        set_color f38ba8
        echo "Themes directory not found: $themes_dir"
        set_color normal
        return 1
    end

    # Collect available theme names
    set -l themes
    for f in "$themes_dir"/*.jsonc
        test -e "$f"; or continue
        set -a themes (basename "$f" .jsonc)
    end

    if test (count $themes) -eq 0
        set_color f38ba8
        echo "No .jsonc themes found in $themes_dir"
        set_color normal
        return 1
    end

    # Detect currently active theme
    set -l current ""
    if test -L "$active_link"
        set current (basename (readlink -f "$active_link") .jsonc)
    end

    set -l arg $argv[1]

    switch "$arg"
        case '-h' '--help' 'help'
            set_color --bold cba6f7
            echo "fftheme — Fastfetch Theme Switcher"
            set_color normal
            echo "  fftheme              Interactive picker with live preview (fzf)"
            echo "  fftheme <name>       Switch directly to a theme"
            echo "  fftheme list         List available themes"
            echo "  fftheme random       Apply a random theme"
            return 0

        case '-l' '--list' 'list'
            set_color --bold cba6f7
            echo "Available Fastfetch themes:"
            set_color normal
            for t in $themes
                if test "$t" = "$current"
                    set_color --bold a6e3a1
                    echo "  ● $t (active)"
                    set_color normal
                else
                    set_color bac2de
                    echo "  ○ $t"
                    set_color normal
                end
            end
            return 0

        case '-r' '--random' 'random'
            set arg (random choice $themes)

        case ''
            if type -q fzf
                set arg (printf '%s\n' $themes | fzf \
                    --prompt="󰉼 Fastfetch Theme ❯ " \
                    --header="Active: $current  |  ↑/↓ Preview  •  Enter Apply  •  Esc Cancel" \
                    --height=85% \
                    --layout=reverse \
                    --border=rounded \
                    --color="bg+:#313244,bg:#1e1e2e,spinner:#f5e0dc,hl:#f38ba8,fg:#cdd6f4,header:#94e2d5,info:#cba6f7,pointer:#f5e0dc,marker:#a6e3a1,fg+:#cdd6f4,prompt:#cba6f7,hl+:#f38ba8,border:#585b70" \
                    --preview="fastfetch --config $themes_dir/{}.jsonc --pipe false" \
                    --preview-window="right:76%:wrap")
                if test -z "$arg"
                    return 0
                end
            else
                echo "Select a theme:"
                for i in (seq (count $themes))
                    echo "  $i) $themes[$i]"
                end
                read -P "Number: " choice
                if test -n "$choice"; and test "$choice" -ge 1 2>/dev/null; and test "$choice" -le (count $themes)
                    set arg $themes[$choice]
                else
                    return 1
                end
            end
    end

    set -l target "$themes_dir/$arg.jsonc"
    if not test -f "$target"
        set_color f38ba8
        echo "Theme '$arg' not found. Run 'fftheme list' to see available themes."
        set_color normal
        return 1
    end

    ln -sfn "$target" "$active_link"
    set_color --bold a6e3a1
    echo "✓ Fastfetch theme set to: $arg"
    set_color normal
    fastfetch
end
