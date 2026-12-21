function kttheme --description 'Interactive Kitty terminal theme, opacity & font switcher with live RGB preview'
    set -l custom_dir "$HOME/.config/kitty/custom-themes"
    set -l all_dir "$HOME/.config/kitty/themes"
    set -l kitty_conf "$HOME/.config/kitty/kitty.conf"
    set -l active_link "$HOME/.config/kitty/theme.conf"
    set -l preview_script "$HOME/.config/kitty/theme-preview.py"

    # Detect currently active Kitty theme
    set -l current "catppuccin-mocha"
    if test -L "$active_link"
        set current (basename (readlink -f "$active_link") .conf)
    end

    # Collect curated custom themes
    set -l custom_themes
    if test -d "$custom_dir"
        for f in "$custom_dir"/*.conf
            test -e "$f"; or continue
            set -a custom_themes (basename "$f" .conf)
        end
    end

    # Collect all themes (custom + built-in)
    set -l all_entries
    for f in "$custom_dir"/*.conf
        test -e "$f"; or continue
        set -a all_entries "custom/"(basename "$f" .conf)
    end
    if test -d "$all_dir"
        for f in "$all_dir"/*.conf
            test -e "$f"; or continue
            set -a all_entries (basename "$f" .conf)
        end
    end

    # Parse --sync / -s flag
    set -l do_sync_ff 0
    set -l clean_args
    for a in $argv
        if test "$a" = "--sync"; or test "$a" = "-s"
            set do_sync_ff 1
        else
            set -a clean_args "$a"
        end
    end

    set -l arg $clean_args[1]
    set -l target ""
    set -l chosen_name ""

    switch "$arg"
        case '-h' '--help' 'help'
            set_color --bold cba6f7
            echo "kttheme (ktthme) — Kitty Terminal Theme & Style Switcher"
            set_color normal
            echo ""
            set_color --bold f5e0dc
            echo "USAGE:"
            set_color normal
            echo "  kttheme [command | theme-name] [--sync]"
            echo "  ktthme  [command | theme-name] [--sync]   (shortcut alias)"
            echo ""
            set_color --bold 89b4fa
            echo "COMMANDS:"
            set_color normal
            echo "  kttheme                  Interactive picker for curated themes (live RGB preview)"
            echo "  kttheme all              Interactive picker for all 360+ Kitty themes"
            echo "  kttheme <name>           Apply a specific theme directly (live reloads Kitty)"
            echo "  kttheme sync             Auto-match Kitty theme to your active Fastfetch theme"
            echo "  kttheme opacity [val]    Change Kitty background opacity (0.50-1.00 or menu)"
            echo "  kttheme font [size]      Change Kitty font size (e.g. 11.5, 12, 13 or menu)"
            echo "  kttheme status           Show active Kitty, Opacity, Font & Fastfetch status"
            echo "  kttheme list, -l         List curated themes (use 'list all' for all 360+)"
            echo "  kttheme random, -r       Apply a random curated theme ('random all' for any)"
            echo ""
            set_color --bold f9e2af
            echo "OPTIONS & FZF HOTKEYS:"
            set_color normal
            echo "  -s, --sync               Also switch Fastfetch to match the chosen Kitty theme"
            echo "  -h, --help, help         Show this help message"
            echo "  Enter  (inside fzf)      Apply Kitty theme only"
            echo "  Ctrl-F (inside fzf)      Apply Kitty theme AND sync Fastfetch"
            echo ""
            set_color --bold a6e3a1
            echo "EXAMPLES:"
            set_color normal
            echo "  kttheme dracula --sync"
            echo "  kttheme all"
            echo "  kttheme opacity 0.88"
            echo "  kttheme font 13"
            echo "  ktthme sync"
            return 0

        case 'status'
            if functions -q fftheme
                fftheme status
                return $status
            end
            echo "Active Kitty theme: $current"
            return 0

        case 'opacity'
            set -l val $clean_args[2]
            if test -z "$val"
                set -l cur_op (awk '/^background_opacity/{print $2; exit}' "$kitty_conf" 2>/dev/null)
                set -l presets "0.75" "0.80" "0.85" "0.90" "0.93" "0.96" "1.00"
                if type -q fzf
                    set val (printf '%s\n' $presets | fzf \
                        --prompt="󰖲 Kitty Opacity ❯ " \
                        --header="Current: $cur_op  |  Lower = more transparent  •  1.00 = solid" \
                        --height=40% \
                        --layout=reverse \
                        --border=rounded \
                        --color="bg+:#313244,bg:#1e1e2e,fg:#cdd6f4,header:#94e2d5,pointer:#f5e0dc,prompt:#cba6f7,border:#585b70")
                    if test -z "$val"
                        return 0
                    end
                else
                    read -P "Opacity (0.50 - 1.00, current $cur_op): " val
                end
            end

            if not string match -rq '^(0\.[5-9][0-9]?|1(\.00?)?)$' "$val"
                set_color f38ba8
                echo "Invalid opacity '$val'. Use a number between 0.50 and 1.00 (e.g. 0.90)."
                set_color normal
                return 1
            end

            sed -i -E "s|^background_opacity[[:space:]]+.*|background_opacity         $val|" "$kitty_conf"
            if pgrep -x kitty >/dev/null 2>&1
                pkill -USR1 -x kitty 2>/dev/null
            end
            set_color --bold a6e3a1
            echo "✓ Kitty background_opacity set to: $val (reloaded live)"
            set_color normal
            return 0

        case 'font'
            set -l val $clean_args[2]
            if test -z "$val"
                set -l cur_fs (awk '/^font_size/{print $2; exit}' "$kitty_conf" 2>/dev/null)
                set -l presets "10.0" "11.0" "11.5" "12.0" "12.5" "13.0" "14.0" "15.0"
                if type -q fzf
                    set val (printf '%s\n' $presets | fzf \
                        --prompt="󰛖 Kitty Font Size ❯ " \
                        --header="Current: "$cur_fs"pt  |  Enter Apply live" \
                        --height=40% \
                        --layout=reverse \
                        --border=rounded \
                        --color="bg+:#313244,bg:#1e1e2e,fg:#cdd6f4,header:#94e2d5,pointer:#f5e0dc,prompt:#89b4fa,border:#585b70")
                    if test -z "$val"
                        return 0
                    end
                else
                    read -P "Font size (8 - 28, current $cur_fs): " val
                end
            end

            if not string match -rq '^([8-9]|1[0-9]|2[0-8])(\.[0-9])?$' "$val"
                set_color f38ba8
                echo "Invalid font size '$val'. Use a number between 8 and 28 (e.g. 12.0)."
                set_color normal
                return 1
            end

            sed -i -E "s|^font_size[[:space:]]+.*|font_size        $val|" "$kitty_conf"
            if pgrep -x kitty >/dev/null 2>&1
                pkill -USR1 -x kitty 2>/dev/null
            end
            set_color --bold a6e3a1
            echo "✓ Kitty font_size set to: "$val"pt (reloaded live)"
            set_color normal
            return 0

        case '-l' '--list' 'list'
            if test "$clean_args[2]" = "all"
                set_color --bold cba6f7
                echo "All Kitty Themes ("(count $all_entries)"):"
                set_color normal
                for t in $all_entries
                    set -l clean (string replace 'custom/' '' "$t")
                    if test "$clean" = "$current"
                        set_color --bold a6e3a1
                        echo "  ● $t (active)"
                        set_color normal
                    else
                        set_color bac2de
                        echo "  ○ $t"
                        set_color normal
                    end
                end
            else
                set_color --bold cba6f7
                echo "Curated Kitty Themes ("(count $custom_themes)"):"
                set_color normal
                for t in $custom_themes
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
                echo ""
                set_color 94e2d5
                echo "Active: $current  (run 'kttheme all' or 'kttheme list all' to browse 360+ more)"
                set_color normal
            end
            return 0

        case '-r' '--random' 'random'
            if test "$clean_args[2]" = "all"
                set -l pick (random choice $all_entries)
                if string match -q 'custom/*' "$pick"
                    set chosen_name (string replace 'custom/' '' "$pick")
                    set target "$custom_dir/$chosen_name.conf"
                else
                    set chosen_name "$pick"
                    set target "$all_dir/$chosen_name.conf"
                end
            else
                set chosen_name (random choice $custom_themes)
                set target "$custom_dir/$chosen_name.conf"
            end

        case 'sync'
            set -l ff_link "$HOME/.config/fastfetch/config.jsonc"
            if not test -L "$ff_link"
                set_color f38ba8
                echo "Could not detect active Fastfetch theme."
                set_color normal
                return 1
            end
            set -l ff_name (basename (readlink -f "$ff_link") .jsonc)
            set -l base_name (string replace 'minimal-' '' "$ff_name")
            switch "$base_name"
                case 'catppuccin-mocha' 'catppuccin'
                    set chosen_name "catppuccin-mocha"
                    set target "$custom_dir/catppuccin-mocha.conf"
                case 'dracula'
                    set chosen_name "dracula"
                    set target "$custom_dir/dracula.conf"
                case 'tokyo-night' 'tokyo'
                    set chosen_name "tokyo-night"
                    set target "$custom_dir/tokyo-night.conf"
                case 'nord'
                    set chosen_name "nord"
                    set target "$custom_dir/nord.conf"
                case 'gruvbox'
                    set chosen_name "gruvbox"
                    set target "$custom_dir/gruvbox.conf"
                case 'cyber-neon'
                    set chosen_name "cyber-neon"
                    set target "$custom_dir/cyber-neon.conf"
                case 'ice-blue'
                    set chosen_name "ice-blue"
                    set target "$custom_dir/ice-blue.conf"
                case 'oled-mono' 'mono'
                    set chosen_name "oled-black"
                    set target "$custom_dir/oled-black.conf"
                case 'crimson-noir'
                    set chosen_name "crimson-noir"
                    set target "$custom_dir/crimson-noir.conf"
                case 'rose-pine'
                    set chosen_name "rose-pine"
                    set target "$custom_dir/rose-pine.conf"
                case 'everforest'
                    set chosen_name "everforest"
                    set target "$custom_dir/everforest.conf"
                case 'kanagawa'
                    set chosen_name "kanagawa"
                    set target "$custom_dir/kanagawa.conf"
                case '*'
                    set_color f9e2af
                    echo "No exact Kitty match for Fastfetch theme '$ff_name'. Opening picker..."
                    set_color normal
                    kttheme
                    return $status
            end

        case 'all'
            if type -q fzf
                set -l fzf_out (printf '%s\n' $all_entries | fzf \
                    --expect=ctrl-f \
                    --prompt="󰄛 All Kitty Themes ❯ " \
                    --header="Active: $current  |  Enter Apply  •  Ctrl-F Apply+Sync Fastfetch" \
                    --height=88% \
                    --layout=reverse \
                    --border=rounded \
                    --color="bg+:#313244,bg:#1e1e2e,spinner:#f5e0dc,hl:#f38ba8,fg:#cdd6f4,header:#94e2d5,info:#cba6f7,pointer:#f5e0dc,marker:#a6e3a1,fg+:#cdd6f4,prompt:#89b4fa,hl+:#f38ba8,border:#585b70" \
                    --preview="bash -c 'p=\"\$1\"; if [[ \"\$p\" == custom/* ]]; then python3 \"$preview_script\" \"$custom_dir/\${p#custom/}.conf\"; else python3 \"$preview_script\" \"$all_dir/\$p.conf\"; fi' _ {}" \
                    --preview-window="right:68%:wrap")
                if test (count $fzf_out) -lt 2
                    return 0
                end
                if test "$fzf_out[1]" = "ctrl-f"
                    set do_sync_ff 1
                end
                set -l pick "$fzf_out[2]"
                if test -z "$pick"
                    return 0
                end
                if string match -q 'custom/*' "$pick"
                    set chosen_name (string replace 'custom/' '' "$pick")
                    set target "$custom_dir/$chosen_name.conf"
                else
                    set chosen_name "$pick"
                    set target "$all_dir/$chosen_name.conf"
                end
            else
                echo "fzf is required for 'kttheme all'. Use 'kttheme list all' and 'kttheme <name>'."
                return 1
            end

        case ''
            if type -q fzf
                set -l fzf_out (printf '%s\n' $custom_themes | fzf \
                    --expect=ctrl-f \
                    --prompt="󰄛 Kitty Theme ❯ " \
                    --header="Active: $current  |  Enter Apply  •  Ctrl-F Apply+Sync FF  •  'kttheme all' 360+" \
                    --height=88% \
                    --layout=reverse \
                    --border=rounded \
                    --color="bg+:#313244,bg:#1e1e2e,spinner:#f5e0dc,hl:#f38ba8,fg:#cdd6f4,header:#94e2d5,info:#cba6f7,pointer:#f5e0dc,marker:#a6e3a1,fg+:#cdd6f4,prompt:#cba6f7,hl+:#f38ba8,border:#585b70" \
                    --preview="python3 $preview_script $custom_dir/{}.conf" \
                    --preview-window="right:68%:wrap")
                if test (count $fzf_out) -lt 2
                    return 0
                end
                if test "$fzf_out[1]" = "ctrl-f"
                    set do_sync_ff 1
                end
                set chosen_name "$fzf_out[2]"
                if test -z "$chosen_name"
                    return 0
                end
                set target "$custom_dir/$chosen_name.conf"
            else
                echo "Select a Kitty theme:"
                for i in (seq (count $custom_themes))
                    echo "  $i) $custom_themes[$i]"
                end
                read -P "Number: " choice
                if test -n "$choice"; and test "$choice" -ge 1 2>/dev/null; and test "$choice" -le (count $custom_themes)
                    set chosen_name $custom_themes[$choice]
                    set target "$custom_dir/$chosen_name.conf"
                else
                    return 1
                end
            end

        case '*'
            set chosen_name "$arg"
            if test -f "$custom_dir/$arg.conf"
                set target "$custom_dir/$arg.conf"
            else if test -f "$all_dir/$arg.conf"
                set target "$all_dir/$arg.conf"
            else
                set -l found (find "$custom_dir" "$all_dir" -maxdepth 1 -iname "$arg.conf" 2>/dev/null | head -n 1)
                if test -n "$found"
                    set target "$found"
                    set chosen_name (basename "$found" .conf)
                end
            end
    end

    if test -z "$target"; or not test -f "$target"
        set_color f38ba8
        echo "Kitty theme '$arg' not found. Run 'kttheme list' or 'kttheme --help'."
        set_color normal
        return 1
    end

    ln -sfn "$target" "$active_link"

    # Live-reload all running Kitty windows immediately via SIGUSR1
    if pgrep -x kitty >/dev/null 2>&1
        pkill -USR1 -x kitty 2>/dev/null
    end

    set_color --bold a6e3a1
    echo "✓ Kitty theme set to: $chosen_name (reloaded live)"
    set_color normal

    if test $do_sync_ff -eq 1
        set -l ff_match ""
        switch (string lower "$chosen_name")
            case 'catppuccin-mocha' 'catppuccin'
                set ff_match "catppuccin-mocha"
            case 'dracula'
                set ff_match "dracula"
            case 'tokyo-night'
                set ff_match "tokyo-night"
            case 'nord'
                set ff_match "nord"
            case 'gruvbox' 'gruvbox-dark'
                set ff_match "gruvbox"
            case 'cyber-neon'
                set ff_match "cyber-neon"
            case 'ice-blue'
                set ff_match "ice-blue"
            case 'oled-black'
                set ff_match "oled-mono"
            case 'crimson-noir' 'bloody_dark'
                set ff_match "crimson-noir"
            case 'rose-pine'
                set ff_match "rose-pine"
            case 'everforest' 'everforest_dark_hard' 'everforest_dark_medium'
                set ff_match "everforest"
            case 'kanagawa' 'kanagawa_dragon'
                set ff_match "kanagawa"
        end
        if test -n "$ff_match"; and functions -q fftheme
            fftheme "$ff_match"
        end
    end
end
