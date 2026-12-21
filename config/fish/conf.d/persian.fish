# ==============================================================================
# Persian / RTL helpers for Kitty + Fish
# ==============================================================================

function fa --description 'Run Fish, a command, or print Persian text with RTL support (bicon/fribidi)'
    if test (count $argv) -eq 0
        if type -q bicon.bin
            bicon.bin fish
        else
            echo "bicon نصب نیست."
            return 1
        end
    else if type -q -- $argv[1]
        if type -q bicon.bin
            bicon.bin $argv
        else
            $argv | fribidi --nopad
        end
    else
        printf '%s\n' (string join ' ' $argv) | fribidi --nopad
    end
end

function fap --description 'Render Persian RTL text via fribidi (pipe or file)'
    if test (count $argv) -eq 0
        fribidi --nopad
    else
        fribidi --nopad $argv
    end
end
