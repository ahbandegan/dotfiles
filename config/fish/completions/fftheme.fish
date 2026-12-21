# Completions for fftheme (Fastfetch theme switcher)
complete -c fftheme -f
complete -c fftheme -n '__fish_use_subcommand' -a 'list' -d 'List available themes'
complete -c fftheme -n '__fish_use_subcommand' -a 'random' -d 'Apply a random theme'
complete -c fftheme -n '__fish_use_subcommand' -a 'help' -d 'Show usage help'
complete -c fftheme -n '__fish_use_subcommand' -a '(for f in ~/.config/fastfetch/themes/*.jsonc; basename $f .jsonc; end)' -d 'Fastfetch theme'
