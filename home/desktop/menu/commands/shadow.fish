function __shadow_completing
    set -l words (commandline -opc)
    test "$words[2]" = "$argv[1]"
end

complete -c shadow -f
complete -c shadow -n '__fish_use_subcommand' -a '(shadow --help | string match -rg "^shadow (\\S+)")'
complete -c shadow -n '__shadow_completing menu' -a 'root search applications wallpapers appearance nix power display audio network capture tools session'
complete -c shadow -n '__shadow_completing status' -l json
complete -c shadow -n '__shadow_completing nix' -a 'check build test switch boot update input generations rollback clean-preview clean search options optimise'
complete -c shadow -n '__shadow_completing layout' -a 'main traditional cycle refresh'
complete -c shadow -n '__shadow_completing opacity' -a 'solid soft toggle'
complete -c shadow -n '__shadow_completing mode' -a 'travel restore focus presentation focus-restore'
complete -c shadow -n '__shadow_completing wallpaper' -a 'picker status list select all next previous random history'
complete -c shadow -n '__shadow_completing wallpaper; and __fish_seen_subcommand_from list select' -a 'tag name'
complete -c shadow -n '__shadow_completing run' -a '(shadow actions | @jq@ -r \' .[] | [.id, .description] | @tsv\')'
