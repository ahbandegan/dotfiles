# Completions for fftheme (Fastfetch theme, spec layout, Braille logo & Kitty-pair switcher)
complete -c fftheme -f
complete -c fftheme -n '__fish_use_subcommand' -s h -l help -d 'Show usage help'
complete -c fftheme -n '__fish_use_subcommand' -s l -l list -d 'List available themes'
complete -c fftheme -n '__fish_use_subcommand' -s r -l random -d 'Apply a random theme'
complete -c fftheme -n '__fish_use_subcommand' -s s -l sync -d 'Also sync Kitty terminal theme'
complete -c fftheme -n '__fish_use_subcommand' -a 'full' -d 'Pick from Full themes only'
complete -c fftheme -n '__fish_use_subcommand' -a 'minimal' -d 'Pick from Minimal themes only'
complete -c fftheme -n '__fish_use_subcommand' -a 'layout' -d 'Switch spec display layout (12 templates)'
complete -c fftheme -n '__fish_use_subcommand' -a 'pair' -d 'Pick & sync both Fastfetch and Kitty'
complete -c fftheme -n '__fish_use_subcommand' -a 'sync' -d 'Sync Kitty to active Fastfetch theme'
complete -c fftheme -n '__fish_use_subcommand' -a 'status' -d 'Show active rice status dashboard'
complete -c fftheme -n '__fish_use_subcommand' -a 'logo' -d 'Switch Braille ASCII art logo'
complete -c fftheme -n '__fish_use_subcommand' -a 'list' -d 'List available themes'
complete -c fftheme -n '__fish_use_subcommand' -a 'random' -d 'Apply a random theme'
complete -c fftheme -n '__fish_use_subcommand' -a 'help' -d 'Show usage help'
complete -c fftheme -n '__fish_use_subcommand' -a '(for f in ~/.config/fastfetch/themes/*.jsonc; basename $f .jsonc; end)' -d 'Fastfetch theme'

complete -c fftheme -s s -l sync -d 'Also sync Kitty terminal theme'

# Subcommand completions for `fftheme random`
complete -c fftheme -n '__fish_seen_subcommand_from random' -a 'full' -d 'Random Full theme'
complete -c fftheme -n '__fish_seen_subcommand_from random' -a 'minimal' -d 'Random Minimal theme'

# Subcommand completions for `fftheme layout`
complete -c fftheme -n '__fish_seen_subcommand_from layout' -s h -l help -d 'Show layout help'
complete -c fftheme -n '__fish_seen_subcommand_from layout' -s l -l list -d 'List available layouts'
complete -c fftheme -n '__fish_seen_subcommand_from layout' -s r -l random -d 'Apply a random layout'
complete -c fftheme -n '__fish_seen_subcommand_from layout' -a 'list' -d 'List available layouts'
complete -c fftheme -n '__fish_seen_subcommand_from layout' -a 'random' -d 'Apply a random layout'
complete -c fftheme -n '__fish_seen_subcommand_from layout' -a '(python3 ~/.config/fastfetch/layout-engine.py list)'

# Subcommand completions for `fftheme logo`
complete -c fftheme -n '__fish_seen_subcommand_from logo' -s h -l help -d 'Show logo help'
complete -c fftheme -n '__fish_seen_subcommand_from logo' -s l -l list -d 'List available Braille logos'
complete -c fftheme -n '__fish_seen_subcommand_from logo' -s r -l random -d 'Apply a random Braille logo'
complete -c fftheme -n '__fish_seen_subcommand_from logo' -a 'list' -d 'List available Braille logos'
complete -c fftheme -n '__fish_seen_subcommand_from logo' -a 'random' -d 'Apply a random Braille logo'
complete -c fftheme -n '__fish_seen_subcommand_from logo' -a '(for f in ~/.config/fastfetch/logos/*.txt; basename $f .txt; end)' -d 'Braille ASCII logo'
