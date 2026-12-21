# ==============================================================================
# Fish Shell Configuration — Catppuccin Mocha (Clean & Fast)
# ==============================================================================

# Disable default greeting
set -g fish_greeting ""

# Full directory names in prompt
set -g fish_prompt_pwd_dir_length 0

# Environment variables (preserved)
set -gx EDITOR vim
set -gx VISUAL vim
set -gx BROWSER brave

# PATH (preserved, deduplicated)
fish_add_path -g $HOME/.local/bin

# ==============================================================================
# Catppuccin Mocha — Syntax Highlighting & Pager Colors
# ==============================================================================
set -g fish_color_normal cdd6f4
set -g fish_color_command 89b4fa
set -g fish_color_param f2cdcd
set -g fish_color_keyword f38ba8
set -g fish_color_quote a6e3a1
set -g fish_color_redirection f5c2e7
set -g fish_color_end fab387
set -g fish_color_comment 7f849c
set -g fish_color_error f38ba8
set -g fish_color_gray 6c7086
set -g fish_color_selection --background=313244
set -g fish_color_search_match --background=313244
set -g fish_color_option a6e3a1
set -g fish_color_operator f5c2e7
set -g fish_color_escape eba0ac
set -g fish_color_autosuggestion 6c7086
set -g fish_color_cancel f38ba8 --reverse
set -g fish_color_cwd f9e2af
set -g fish_color_user 94e2d5
set -g fish_color_host 89b4fa
set -g fish_color_host_remote a6e3a1
set -g fish_color_status f38ba8

set -g fish_pager_color_progress 6c7086
set -g fish_pager_color_prefix f5c2e7
set -g fish_pager_color_completion cdd6f4
set -g fish_pager_color_description 6c7086
set -g fish_pager_color_selected_background --background=313244

# ==============================================================================
# Custom Prompts — Catppuccin Mocha
# ==============================================================================
function fish_prompt --description 'Minimal Catppuccin Mocha prompt'
    set -l last_status $status

    # Compact user@host
    set_color cba6f7
    echo -n $USER
    set_color 6c7086
    echo -n '@'
    set_color b4befe
    echo -n (prompt_hostname)' '

    # Current directory
    set_color --bold 89b4fa
    echo -n (prompt_pwd)
    set_color normal

    # Git branch + dirty indicator (only inside a repo)
    if command git rev-parse --is-inside-work-tree >/dev/null 2>&1
        set -l branch (command git symbolic-ref --short HEAD 2>/dev/null; or command git rev-parse --short HEAD 2>/dev/null)
        if test -n "$branch"
            set_color 94e2d5
            echo -n '  '$branch
            set -l dirty (command git status --porcelain --ignore-submodules=dirty 2>/dev/null | head -n 1)
            if test -n "$dirty"
                set_color f9e2af
                echo -n ' ●'
            end
            set_color normal
        end
    end

    # Prompt symbol (turns Red on non-zero exit)
    if test $last_status -eq 0
        set_color cba6f7
    else
        set_color --bold f38ba8
    end
    echo -n ' ❯ '
    set_color normal
end

function fish_right_prompt --description 'Minimal Catppuccin Mocha right prompt'
    set -l last_status $status
    set -l has_output 0

    # Non-zero exit code
    if test $last_status -ne 0
        set_color --bold f38ba8
        echo -n '✘ '$last_status
        set_color normal
        set has_output 1
    end

    # Last command execution time (shown when >= 1s)
    if set -q CMD_DURATION; and test $CMD_DURATION -ge 1000
        if test $has_output -eq 1
            echo -n '  '
        end
        if test $CMD_DURATION -ge 60000
            set -l mins (math "floor($CMD_DURATION / 60000)")
            set -l rem (math "floor(($CMD_DURATION % 60000) / 1000)")
            set_color f9e2af
            echo -n '󱎫 '$mins'm '$rem's'
        else
            set -l secs (math -s1 "$CMD_DURATION / 1000")
            set_color 7f849c
            echo -n '󱎫 '$secs's'
        end
        set_color normal
    end
end

# ==============================================================================
# Yazi Wrapper (updates CWD on exit)
# ==============================================================================
function y --description 'Launch Yazi and cd on exit'
    set -l tmp (mktemp -t "yazi-cwd.XXXXXX")
    yazi $argv --cwd-file="$tmp"
    if set -l cwd (command cat -- "$tmp"); and test -n "$cwd"; and test "$cwd" != "$PWD"
        builtin cd -- "$cwd"
    end
    rm -f -- "$tmp"
end

# ==============================================================================
# Interactive Session Setup, Preserved Aliases & Practical Abbreviations
# ==============================================================================
if status is-interactive
    # Startup fetch (uses ~/.config/fastfetch/config.jsonc)
    if type -q fastfetch
        fastfetch
    end

    # Zoxide smart directory jumping (does not override cd)
    if type -q zoxide
        zoxide init fish | source
    end

    # Existing aliases (preserved)
    alias mpk="mpv --vo=kitty --vo-kitty-use-shm=yes --profile=sw-fast"
    alias mpt="mpv --vo=tct"
    alias clear="clear && printf '\033c'"
    alias debian='sudo docker start -ai debian'

    # Practical, non-destructive abbreviations
    abbr -a ll 'ls -lh --color=auto'
    abbr -a la 'ls -lha --color=auto'
    abbr -a .. 'cd ..'
    abbr -a ... 'cd ../..'
    abbr -a gs 'git status -sb'
    abbr -a gd 'git diff'
    abbr -a gl 'git log --oneline -n 15'
    abbr -a gc 'git commit -m'
    abbr -a gp 'git push'
    abbr -a reload 'source ~/.config/fish/config.fish'
end
