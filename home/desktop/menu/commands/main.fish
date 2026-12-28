# Entry point for the packaged wrapper and offline tests.
set -l commands_dir (path dirname (status filename))
set -q SHADOW_ACTION_CATALOG[1]; or set -gx SHADOW_ACTION_CATALOG "$commands_dir/../plugins/shadow-actions/catalog.json"
set -q SHADOW_NOCTALIA_PLUGIN_SOURCE[1]; or set -gx SHADOW_NOCTALIA_PLUGIN_SOURCE "$commands_dir/../plugins"
set -q SHADOW_NOCTALIA_BASE[1]; or set -gx SHADOW_NOCTALIA_BASE "$commands_dir/../../noctalia/config.toml"
set -q SHADOW_TOML_PYTHON[1]; or set -gx SHADOW_TOML_PYTHON python3
set -g shadow_commands_dir "$commands_dir"
set -g shadow_entry (status filename)

for script in common actions system power wallpaper layout
    source "$commands_dir/$script.fish"; or exit
end

function shadow_help
    printf '%s\n' \
        'shadow menu [category]         Open the desktop menu or a category' \
        'shadow status [--json]         Running system, battery, GPU and storage summary' \
        'shadow actions                 Action catalog as JSON' \
        'shadow nix ACTION [ARGS]       check/build/test/switch/boot/update/input/generations/rollback/clean-preview/clean/search/options/optimise' \
        'shadow panels                  Show or hide the bar and dock together' \
        'shadow opacity [MODE]          solid/soft/toggle; omit MODE for picker' \
        'shadow mode NAME               travel/restore/focus/presentation/focus-restore' \
        'shadow wallpaper ACTION [KIND] picker/status/list/select/all/next/previous/random/history' \
        'shadow run ID                  Run an action by its stable catalog ID'
end

function open_menu --argument-names verb category
    set -l context
    switch "$category"
        case applications
        case search
            set context /actions
        case root
            set context /menu
        case '*'
            set context "/menu $category"
    end
    noctalia msg "$verb" launcher $context
end

function shadow_mode --argument-names mode
    switch "$mode"
        case focus presentation
            focus_mode "$mode"
        case focus-restore
            focus_mode restore
        case '*'
            travel "$mode"
    end
end

function shadow_main
    if contains -- "$argv[1]" -h --help; or contains -- "$argv[2]" -h --help
        shadow_help
        return 0
    end

    switch (default_arg menu $argv[1])
        case toggle
            open_menu panel-toggle (default_arg root $argv[2])
        case menu
            open_menu panel-open (default_arg root $argv[2])
        case status
            if contains -- --json $argv[2..-1]
                system_status
            else
                system_status | json_summary
            end
        case actions
            action_catalog
        case nix
            nix_action (default_arg generations $argv[2]) $argv[3..-1]
        case mode
            shadow_mode (default_arg travel $argv[2])
        case opacity
            panel_opacity (default_arg pick $argv[2])
        case panels
            update_noctalia panels
        case noctalia-migrate
            update_noctalia migrate
        case noctalia-update-locked
            update_noctalia_locked $argv[2..-1]
        case wallpaper
            wallpaper_action (default_arg status $argv[2]) (default_arg tag $argv[3])
        case wallpaper-change-locked
            wallpaper_change_locked $argv[2..-1]
        case run menu-run terminal
            dispatch_action "$argv[1]" "$argv[2]"
        case '*'
            shadow_help >&2
            return 1
    end
end

shadow_main $argv
