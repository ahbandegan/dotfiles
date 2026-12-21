function fftheme --description 'Interactive Fastfetch theme, spec layout, Braille logo & Kitty-pair switcher'
    set -l themes_dir "$HOME/.config/fastfetch/themes"
    set -l logos_dir "$HOME/.config/fastfetch/logos"
    set -l active_link "$HOME/.config/fastfetch/config.jsonc"
    set -l active_logo_link "$HOME/.config/fastfetch/logo-gradient.txt"
    set -l layout_engine "$HOME/.config/fastfetch/layout-engine.py"
    set -l layout_file "$HOME/.config/fastfetch/.layout"
    set -l kitty_link "$HOME/.config/kitty/theme.conf"

    if not test -d "$themes_dir"
        set_color f38ba8
        echo "Themes directory not found: $themes_dir"
        set_color normal
        return 1
    end

    # Collect available theme names
    set -l themes
    set -l full_themes
    set -l minimal_themes
    for f in "$themes_dir"/*.jsonc
        test -e "$f"; or continue
        set -l name (basename "$f" .jsonc)
        set -a themes "$name"
        if string match -q 'minimal-*' "$name"
            set -a minimal_themes "$name"
        else
            set -a full_themes "$name"
        end
    end

    if test (count $themes) -eq 0
        set_color f38ba8
        echo "No .jsonc themes found in $themes_dir"
        set_color normal
        return 1
    end

    # Collect available logo names
    set -l logos
    if test -d "$logos_dir"
        for f in "$logos_dir"/*.txt
            test -e "$f"; or continue
            set -a logos (basename "$f" .txt)
        end
    end

    # Detect current state
    set -l current ""
    if test -L "$active_link"
        set current (basename (readlink -f "$active_link") .jsonc)
    end

    set -l current_logo ""
    if test -L "$active_logo_link"
        set current_logo (basename (readlink -f "$active_logo_link") .txt)
    end

    set -l current_layout "sections"
    if test -f "$layout_file"
        set current_layout (string trim (cat "$layout_file"))
    end

    set -l current_kitty ""
    if test -L "$kitty_link"
        set current_kitty (basename (readlink -f "$kitty_link") .conf)
    end

    # Check for --sync / -s flag anywhere in args
    set -l do_sync 0
    set -l clean_args
    for a in $argv
        if test "$a" = "--sync"; or test "$a" = "-s"
            set do_sync 1
        else
            set -a clean_args "$a"
        end
    end

    set -l arg $clean_args[1]

    switch "$arg"
        case '-h' '--help' 'help'
            set_color --bold cba6f7
            echo "fftheme — Fastfetch Theme, Spec Layout, Braille Logo & Rice Switcher"
            set_color normal
            echo ""
            set_color --bold f5e0dc
            echo "USAGE:"
            set_color normal
            echo "  fftheme [command | theme-name] [--sync]"
            echo ""
            set_color --bold 89b4fa
            echo "THEME MENUS:"
            set_color normal
            echo "  fftheme                  Interactive picker for ALL themes (live fzf preview)"
            echo "  fftheme full             Interactive picker for Full themes only"
            echo "  fftheme minimal          Interactive picker for Minimal themes only"
            echo "  fftheme pair             Pick a theme & switch BOTH Fastfetch + Kitty together"
            echo "  fftheme <name>           Apply a specific theme directly"
            echo "  fftheme sync             Sync Kitty terminal colors to your active Fastfetch theme"
            echo "  fftheme list, -l         List all themes (full & minimal), layout & active logo"
            echo "  fftheme random, -r       Apply a random theme ('random full' or 'random minimal')"
            echo "  fftheme status           Show active Fastfetch, Layout, Logo & Kitty dashboard"
            echo ""
            set_color --bold f5c2e7
            echo "SPEC LAYOUT MENU (قالب نمایش مشخصات):"
            set_color normal
            echo "  fftheme layout           Interactive picker for 12 spec layouts (live preview)"
            echo "  fftheme layout <name>    Apply any layout across all 18 color palettes"
            echo "  fftheme layout list, -l  List all 12 available spec display layouts"
            echo "  fftheme layout random    Apply a random spec layout"
            echo ""
            set_color --bold 94e2d5
            echo "LOGO COMMANDS:"
            set_color normal
            echo "  fftheme logo             Interactive Braille art picker (live preview)"
            echo "  fftheme logo <name>      Apply a specific Braille logo directly"
            echo "  fftheme logo list, -l    List all available Braille logos"
            echo "  fftheme logo random, -r  Apply a random Braille logo"
            echo ""
            set_color --bold f9e2af
            echo "OPTIONS & FZF HOTKEYS:"
            set_color normal
            echo "  -s, --sync               Also sync Kitty to match the chosen Fastfetch theme"
            echo "  -h, --help, help         Show this help message"
            echo "  Enter  (inside fzf)      Apply Fastfetch theme only"
            echo "  Ctrl-K (inside fzf)      Apply Fastfetch theme AND sync Kitty live"
            echo ""
            set_color --bold a6e3a1
            echo "EXAMPLES:"
            set_color normal
            echo "  fftheme full"
            echo "  fftheme layout"
            echo "  fftheme layout cyber-grid"
            echo "  fftheme logo oni"
            echo "  fftheme pair"
            echo "  fftheme tokyo-night --sync"
            return 0

        case 'status'
            set -l mode "Full"
            if string match -q 'minimal-*' "$current"
                set mode "Minimal"
            end
            set -l opacity (awk '/^background_opacity/{print $2; exit}' "$HOME/.config/kitty/kitty.conf" 2>/dev/null)
            set -l fsize (awk '/^font_size/{print $2; exit}' "$HOME/.config/kitty/kitty.conf" 2>/dev/null)

            set_color --bold cba6f7
            echo "╭── 󰉼 Rice Status ─────────────────────────────"
            set_color f5c2e7; echo -n "│  "; set_color 89b4fa; echo -n "󰏘 Fastfetch  "; set_color 6c7086; echo -n " 󰁔 "; set_color --bold cdd6f4; echo -n "$current"; set_color normal; echo " ($mode)"
            set_color cba6f7; echo -n "│  "; set_color f5c2e7; echo -n "󰕮 Spec Layout"; set_color 6c7086; echo -n " 󰁔 "; set_color --bold cdd6f4; echo "$current_layout"; set_color normal
            set_color b4befe; echo -n "│  "; set_color 94e2d5; echo -n "󰸉 Braille Art"; set_color 6c7086; echo -n " 󰁔 "; set_color --bold cdd6f4; echo -n "$current_logo"; set_color normal; echo " ("(count $logos)" available)"
            set_color 89b4fa; echo -n "│  "; set_color a6e3a1; echo -n "󰄛 Kitty Theme"; set_color 6c7086; echo -n " 󰁔 "; set_color --bold cdd6f4; echo "$current_kitty"; set_color normal
            set_color 74c7ec; echo -n "│  "; set_color f9e2af; echo -n "󰖲 Kitty Look "; set_color 6c7086; echo -n " 󰁔 "; set_color normal; echo "opacity $opacity  •  font "$fsize"pt"
            set_color --bold 74c7ec
            echo "╰──────────────────────────────────────────────"
            set_color normal
            return 0

        case 'sync'
            if functions -q kttheme
                kttheme sync
                return $status
            else
                set_color f38ba8
                echo "kttheme function not found."
                set_color normal
                return 1
            end

        case 'layout'
            if not test -f "$layout_engine"
                set_color f38ba8
                echo "Layout engine not found: $layout_engine"
                set_color normal
                return 1
            end

            set -l layout_names (python3 "$layout_engine" list | cut -f1)
            set -l layout_arg $clean_args[2]

            switch "$layout_arg"
                case '-h' '--help' 'help'
                    set_color --bold f5c2e7
                    echo "fftheme layout — Fastfetch Spec Display Layout Switcher"
                    set_color normal
                    echo "  fftheme layout           Interactive picker with live preview (fzf)"
                    echo "  fftheme layout <name>    Apply a layout to all color palettes"
                    echo "  fftheme layout list, -l  List all available layouts"
                    echo "  fftheme layout random    Apply a random layout"
                    return 0

                case '-l' '--list' 'list'
                    set_color --bold f5c2e7
                    echo "Available Spec Display Layouts:"
                    set_color normal
                    for line in (python3 "$layout_engine" list)
                        set -l parts (string split \t -- "$line")
                        set -l lname $parts[1]
                        set -l ldesc $parts[2]
                        if test "$lname" = "$current_layout"
                            set_color --bold a6e3a1
                            printf "  ● %-12s %s (active)\n" "$lname" "$ldesc"
                            set_color normal
                        else
                            set_color bac2de
                            printf "  ○ %-12s %s\n" "$lname" "$ldesc"
                            set_color normal
                        end
                    end
                    return 0

                case '-r' '--random' 'random'
                    set layout_arg (random choice $layout_names)

                case ''
                    if type -q fzf
                        set -l pick (python3 "$layout_engine" list | fzf \
                            --delimiter='\t' \
                            --with-nth=1 \
                            --prompt="󰕮 Spec Layout ❯ " \
                            --header="Active Layout: $current_layout  |  Theme: $current  |  ↑/↓ Preview  •  Enter Apply" \
                            --height=88% \
                            --layout=reverse \
                            --border=rounded \
                            --color="bg+:#313244,bg:#1e1e2e,spinner:#f5e0dc,hl:#f38ba8,fg:#cdd6f4,header:#94e2d5,info:#cba6f7,pointer:#f5e0dc,marker:#a6e3a1,fg+:#cdd6f4,prompt:#f5c2e7,hl+:#f38ba8,border:#585b70" \
                            --preview="bash -c 'tmp=\$(mktemp /tmp/fflayout.XXXXXX.jsonc); python3 \"$layout_engine\" preview \"$current\" \"\$1\" > \"\$tmp\"; fastfetch --config \"\$tmp\" --pipe false; rm -f \"\$tmp\"' _ {1}" \
                            --preview-window="right:76%:wrap")
                        if test -z "$pick"
                            return 0
                        end
                        set layout_arg (string split \t -- "$pick")[1]
                    else
                        echo "Select a layout:"
                        for i in (seq (count $layout_names))
                            echo "  $i) $layout_names[$i]"
                        end
                        read -P "Number: " choice
                        if test -n "$choice"; and test "$choice" -ge 1 2>/dev/null; and test "$choice" -le (count $layout_names)
                            set layout_arg $layout_names[$choice]
                        else
                            return 1
                        end
                    end
            end

            if not contains -- "$layout_arg" $layout_names
                set_color f38ba8
                echo "Layout '$layout_arg' not found. Run 'fftheme layout list'."
                set_color normal
                return 1
            end

            python3 "$layout_engine" apply "$layout_arg"
            # If user was on a minimal-* theme, switch active link to its base full theme so new layout shows immediately
            if string match -q 'minimal-*' "$current"
                set -l base_p (string replace 'minimal-' '' "$current")
                switch "$base_p"
                    case 'catppuccin'
                        set base_p 'catppuccin-mocha'
                    case 'tokyo'
                        set base_p 'tokyo-night'
                    case 'mono'
                        set base_p 'oled-mono'
                end
                if test -f "$themes_dir/$base_p.jsonc"
                    ln -sfn "$themes_dir/$base_p.jsonc" "$active_link"
                end
            end

            set_color --bold a6e3a1
            echo "✓ Spec display layout set to: $layout_arg (applied across all 18 palettes)"
            set_color normal
            fastfetch
            return 0

        case 'logo'
            if test (count $logos) -eq 0
                set_color f38ba8
                echo "No logos found in $logos_dir"
                set_color normal
                return 1
            end

            set -l logo_arg $clean_args[2]
            switch "$logo_arg"
                case '-h' '--help' 'help'
                    set_color --bold 94e2d5
                    echo "fftheme logo — Fastfetch Braille Logo Switcher"
                    set_color normal
                    echo "  fftheme logo             Interactive picker with live preview (fzf)"
                    echo "  fftheme logo <name>      Switch directly to a logo"
                    echo "  fftheme logo list, -l    List all available Braille logos"
                    echo "  fftheme logo random, -r  Apply a random Braille logo"
                    return 0

                case '-l' '--list' 'list'
                    set_color --bold 94e2d5
                    echo "Available Braille Art Logos ("(count $logos)"):"
                    set_color normal
                    for l in $logos
                        if test "$l" = "$current_logo"
                            set_color --bold a6e3a1
                            echo "  ● $l (active)"
                            set_color normal
                        else
                            set_color bac2de
                            echo "  ○ $l"
                            set_color normal
                        end
                    end
                    return 0

                case '-r' '--random' 'random'
                    set logo_arg (random choice $logos)

                case ''
                    if type -q fzf
                        set logo_arg (printf '%s\n' $logos | fzf \
                            --prompt="󰸉 Braille Logo ❯ " \
                            --header="Active Logo: $current_logo  |  Theme: $current  |  ↑/↓ Preview  •  Enter Apply" \
                            --height=88% \
                            --layout=reverse \
                            --border=rounded \
                            --color="bg+:#313244,bg:#1e1e2e,spinner:#f5e0dc,hl:#f38ba8,fg:#cdd6f4,header:#94e2d5,info:#cba6f7,pointer:#f5e0dc,marker:#a6e3a1,fg+:#cdd6f4,prompt:#94e2d5,hl+:#f38ba8,border:#585b70" \
                            --preview="fastfetch --logo $logos_dir/{}.txt --pipe false" \
                            --preview-window="right:76%:wrap")
                        if test -z "$logo_arg"
                            return 0
                        end
                    else
                        echo "Select a logo:"
                        for i in (seq (count $logos))
                            echo "  $i) $logos[$i]"
                        end
                        read -P "Number: " choice
                        if test -n "$choice"; and test "$choice" -ge 1 2>/dev/null; and test "$choice" -le (count $logos)
                            set logo_arg $logos[$choice]
                        else
                            return 1
                        end
                    end
            end

            set -l target_logo "$logos_dir/$logo_arg.txt"
            if not test -f "$target_logo"
                set_color f38ba8
                echo "Logo '$logo_arg' not found. Run 'fftheme logo list' to see available logos."
                set_color normal
                return 1
            end

            ln -sfn "$target_logo" "$active_logo_link"
            set_color --bold a6e3a1
            echo "✓ Fastfetch Braille logo set to: $logo_arg"
            set_color normal
            fastfetch
            return 0

        case '-l' '--list' 'list'
            set_color --bold cba6f7
            echo "Full Themes ("(count $full_themes)") [layout: $current_layout]:"
            set_color normal
            for t in $full_themes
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

            if test (count $minimal_themes) -gt 0
                echo ""
                set_color --bold 89b4fa
                echo "Minimal Themes ("(count $minimal_themes)"):"
                set_color normal
                for t in $minimal_themes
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
            end

            echo ""
            set_color --bold 94e2d5
            echo "Layout: $current_layout  |  Logo: $current_logo  |  Kitty: $current_kitty"
            set_color normal
            return 0

        case '-r' '--random' 'random'
            switch "$clean_args[2]"
                case 'full'
                    set arg (random choice $full_themes)
                case 'minimal'
                    set arg (random choice $minimal_themes)
                case '*'
                    set arg (random choice $themes)
            end

        case 'full' 'minimal' 'pair' ''
            set -l pool $themes
            set -l prompt_label "󰉼 Fastfetch Theme ❯ "
            set -l prompt_color "#cba6f7"
            set -l header_text "Active: $current  |  Layout: $current_layout  |  Enter Apply  •  Ctrl-K Sync Kitty"

            switch "$arg"
                case 'full'
                    set pool $full_themes
                    set prompt_label "󰉼 Full Theme ❯ "
                    set prompt_color "#f5c2e7"
                case 'minimal'
                    set pool $minimal_themes
                    set prompt_label "󰉼 Minimal Theme ❯ "
                    set prompt_color "#89b4fa"
                case 'pair'
                    set pool $themes
                    set do_sync 1
                    set prompt_label "󰄛 Pair (FF + Kitty) ❯ "
                    set prompt_color "#a6e3a1"
                    set header_text "Active FF: $current  |  Kitty: $current_kitty  |  Enter Sync Both"
            end

            if test (count $pool) -eq 0
                set_color f38ba8
                echo "No themes found in this category."
                set_color normal
                return 1
            end

            if type -q fzf
                set -l fzf_out (printf '%s\n' $pool | fzf \
                    --expect=ctrl-k \
                    --prompt="$prompt_label" \
                    --header="$header_text" \
                    --height=88% \
                    --layout=reverse \
                    --border=rounded \
                    --color="bg+:#313244,bg:#1e1e2e,spinner:#f5e0dc,hl:#f38ba8,fg:#cdd6f4,header:#94e2d5,info:#cba6f7,pointer:#f5e0dc,marker:#a6e3a1,fg+:#cdd6f4,prompt:$prompt_color,hl+:#f38ba8,border:#585b70" \
                    --preview="fastfetch --config $themes_dir/{}.jsonc --pipe false" \
                    --preview-window="right:76%:wrap")
                if test (count $fzf_out) -lt 2
                    return 0
                end
                if test "$fzf_out[1]" = "ctrl-k"
                    set do_sync 1
                end
                set arg "$fzf_out[2]"
                if test -z "$arg"
                    return 0
                end
            else
                echo "Select a theme:"
                for i in (seq (count $pool))
                    echo "  $i) $pool[$i]"
                end
                read -P "Number: " choice
                if test -n "$choice"; and test "$choice" -ge 1 2>/dev/null; and test "$choice" -le (count $pool)
                    set arg $pool[$choice]
                else
                    return 1
                end
            end
    end

    set -l target "$themes_dir/$arg.jsonc"
    if not test -f "$target"
        set_color f38ba8
        echo "Theme '$arg' not found. Run 'fftheme list' or 'fftheme --help'."
        set_color normal
        return 1
    end

    ln -sfn "$target" "$active_link"
    set_color --bold a6e3a1
    echo "✓ Fastfetch theme set to: $arg"
    set_color normal

    if test $do_sync -eq 1; and functions -q kttheme
        kttheme sync
    end

    fastfetch
end
