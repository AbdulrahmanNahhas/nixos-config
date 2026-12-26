function action_catalog
    jq '.actions | map({terminal: false, confirm: false} + .)' "$SHADOW_ACTION_CATALOG"
end

function json_summary
    jq -r 'if type == "object" then to_entries[] | "\(.key): \(.value)" else . end'
end

function run_action --argument-names action
    set -l id (printf '%s' "$action" | jq -r .id)
    set -l kind (printf '%s' "$action" | jq -r .kind)
    set -l args (printf '%s' "$action" | jq --raw-output0 '.args[]' | string split0)
    switch "$kind"
        case exec
            command $args
        case nix
            nix_action $args
        case search
            read -P 'Search: ' -l query; or return 0
            if test -n "$query"
                nix_action "$args[1]" "$query"
            end
        case status
            system_status | json_summary
            return $pipestatus[1]
        case mode
            travel "$args[1]"
        case focus
            focus_mode "$args[1]"
        case display
            display_picker
        case outputs
            displays
        case opacity
            panel_opacity pick
        case panels
            update_noctalia panels
        case wallpaper
            wallpaper_action "$args[1]" (default_arg tag $args[2])
        case folder
            ghostty -e yazi (path normalize -- "$HOME/"(string join / -- $args))
        case shortcuts
            if test (compositor) = umbriel
                umbriel msg cheatsheet-open
            else
                niri msg action show-hotkey-overlay
            end
        case session
            noctalia msg session logout
        case projects
            set -l repos (fd --hidden --no-ignore --max-depth 6 --type d --type f '^\.git$' "$HOME/Projects" --print0 | string split0)
            test $pipestatus[1] -eq 0; or return 1
            set -q repos[1]; or return 0
            set -l projects (path dirname -- $repos | sort -u)
            set -l project (choose 'Open project in Zed' $projects)
            switch $status
                case 0
                    zeditor "$project"
                case 1
                    return 0
                case '*'
                    return 1
            end
        case '*'
            shadow_error "Unknown action type: $kind"
    end
    set -l result $status
    if test $result -ne 0
        return $result
    end
    if contains -- "$id" travel restore focus presentation focus-restore wallpaper-next wallpaper-previous wallpaper-random saver balanced performance
        notify-send --app-name Shadow --expire-time 2500 Desktop (printf '%s' "$action" | jq -r .label)
    end
    return 0
end

function dispatch_action --argument-names entry id
    set -l action (action_catalog | jq -ce --arg id "$id" '.[] | select(.id == $id)')
    if not set -q action[1]
        shadow_error "Unknown action: $id"
        if test "$entry" = menu-run
            notify-send --urgency=critical 'Desktop action failed' "Unknown action: $id"
        end
        return 1
    end

    if test "$entry" != terminal; and printf '%s' "$action" | jq -e .confirm >/dev/null
        set -l choice (choose (printf '%s' "$action" | jq -r .description) Cancel Continue)
        switch $status
            case 0
                test "$choice" = Continue; or return 0
            case 1
                return 0
            case '*'
                return 1
        end
    end

    if test "$entry" = menu-run; and printf '%s' "$action" | jq -e .terminal >/dev/null
        ghostty -e shadow terminal "$id"
    else
        run_action "$action"
    end
    set -l result $status
    if test "$entry" = terminal
        if test $result -ne 0
            shadow_error "$id failed (exit $result)"
        end
        read -P 'Press Enter to close.' -l ignored
    else if test "$entry" = menu-run; and test $result -ne 0
        notify-send --urgency=critical 'Desktop action failed' "$id failed (exit $result)"
    end
    return $result
end
