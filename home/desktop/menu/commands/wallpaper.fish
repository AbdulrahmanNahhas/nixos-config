function wallpaper_library
    set -l directory "$HOME/Pictures/Wallpapers"
    if set -q WALLPAPER_DIRECTORY[1]
        set directory "$WALLPAPER_DIRECTORY"
    end
    if not test -d "$directory"
        shadow_error "Wallpaper directory missing: $directory"
        return 1
    end
    set -l images
    for file in "$directory"/*
        if test -f "$file"; and string match -qri '\.(jpg|jpeg|png|webp|avif|gif)$' -- "$file"
            set -a images "$file"
        end
    end
    if not set -q images[1]
        shadow_error 'No images found'
        return 1
    end
    printf '%s\0' $images | sort -zV | jq -Rsc '
        split("\u0000") | map(select(length > 0) | . as $path |
        (split("/") | last | sub("[.][^.]+$"; "") | split(" - ") | map(trim)) as $parts |
        {path: $path, name: $parts[0], tags: ($parts[1:] | map(select(length > 0 and (test("^[0-9]+$") | not)) | ascii_downcase))})'
end

function wallpaper_state
    set -l file (shadow_state)/wallpaper.json
    if test -e "$file"
        read_json "$file" '{}'
        return
    end

    # Import the previous filter and history on the first successful change.
    set -l filter all
    set -l legacy (noctalia_state)/wallpaper-tag/filter
    if test -f "$legacy"
        read -l saved <"$legacy"; or return
        set filter (string trim -- "$saved")
    end
    set -l past (read_json (shadow_state)/wallpapers.json '[]'); or return
    set -l bag (read_json (shadow_state)/shuffle.json '{}'); or return
    jq -cn --arg filter "$filter" --argjson history "$past" --argjson bag "$bag" '
        {$filter, $history, remaining: (if $bag.filter == $filter then $bag.remaining // [] else [] end)}'
end

function change_wallpaper
    set -l state (shadow_state)
    mkdir -p "$state"; or return
    flock --exclusive --timeout 5 "$state/.wallpaper.lock" (status fish-path) \
        --no-config "$shadow_entry" wallpaper-change-locked $argv
end

function wallpaper_filter_picker --argument-names action kind
    set -l images (wallpaper_library); or return
    set -l values
    switch "$kind"
        case tag
            set values (printf '%s' "$images" | jq -r '[.[].tags[]] | unique[]'); or return
        case name
            set values (printf '%s' "$images" | jq -r '.[].name' | sort -uV)
        case '*'
            shadow_error 'Expected tag or name'
            return 1
    end
    if test "$action" = list
        printf '%s\n' 'All wallpapers' $values
        return
    end

    set -l filter all
    set -l selected (choose "Filter wallpapers by $kind" 'All wallpapers' $values)
    switch $status
        case 1
            return 0
        case 2
            return 1
    end
    if test "$selected" != 'All wallpapers'
        set -l key (jq -nr --arg selected "$selected" '$selected | ascii_downcase'); or return
        set filter "$kind:$key"
    end
    change_wallpaper next "$filter"
end

function wallpaper_history_picker
    set -l state (wallpaper_state); or return
    set -l choices
    for file in (printf '%s' "$state" | jq --raw-output0 '.history | reverse[]' | string split0)
        if test -f "$file"
            set -a choices "$file"
        end
    end
    if not set -q choices[1]
        shadow_error 'No available images in wallpaper history'
        return 1
    end
    set -l selected (choose 'Wallpaper history' $choices)
    switch $status
        case 0
            change_wallpaper restore "$selected"
        case 1
            return 0
        case '*'
            return 1
    end
end

function wallpaper_candidates --argument-names filter
    set -l images (wallpaper_library); or return
    printf '%s' "$images" | jq -c --arg filter "$filter" '
        ($filter | split(":")) as $parts | ($parts[1:] | join(":")) as $value |
        map(select($filter == "all" or
        (if $parts[0] == "name" then (.name | ascii_downcase) == $value else .tags | index($value) != null end)) | .path)'
end

function shuffle_wallpapers --argument-names candidates state
    # Put recently shown matches in the second half of a fresh round.
    set -l pools (jq -cn --argjson candidates "$candidates" --argjson state "$state" '
        ($candidates | INDEX(.)) as $available |
        ($state.history | map(select($available[.] != null)) |
            reverse | .[:($candidates | length / 2 | floor)]) as $recent |
        ($candidates - $recent), $recent'); or return
    for pool in $pools
        printf '%s' "$pool" | jq --raw-output0 '.[]' | shuf -z
        test "$pipestatus" = '0 0 0'; or return 1
    end
end

function wallpaper_change_locked --argument-names action value
    umask 077
    set -l state (wallpaper_state); or return
    set -l current (noctalia msg wallpaper-get | string collect)
    test $pipestatus[1] -eq 0; or return 1
    set -l filter (printf '%s' "$state" | jq -r '.filter'); or return
    set -l remaining
    set -l target "$value"

    if test "$action" = restore
        test -f "$target"; or return 1
        set remaining (printf '%s' "$state" | jq --raw-output0 '.remaining[]' | string split0)
    else
        if test -n "$value"
            set filter "$value"
        end
        set -l candidates (wallpaper_candidates "$filter"); or return
        if test "$candidates" = '[]'
            shadow_error "No images match $filter; choose another filter"
            return 1
        end
        set remaining (printf '%s' "$state" | jq --raw-output0 \
            --arg filter "$filter" --arg current "$current" --argjson candidates "$candidates" '
            ($candidates | INDEX(.)) as $available |
            select(.filter == $filter) | .remaining[] |
            select(. != $current and $available[.] != null)' | string split0)
        test $pipestatus[2] -eq 0; or return 1

        if test "$action" = previous
            # Keep the CLI's filename-ordered Previous action.
            set target (printf '%s' "$candidates" | jq --raw-output0 --arg current "$current" \
                '.[((index($current) // 0) - 1)]' | string split0)
            test $pipestatus[2] -eq 0; or return 1
        else
            if not set -q remaining[1]
                set -l recent (printf '%s' "$state" | jq -c --arg current "$current" \
                    '.history |= (map(select(. != $current)) + [$current])'); or return
                set remaining (shuffle_wallpapers "$candidates" "$recent" | string split0)
                test $pipestatus[1] -eq 0; or return 1
            end
            set target "$remaining[1]"
        end
    end

    set -l updated (printf '%s\0' $remaining | jq -Rsc \
        --argjson state "$state" --arg filter "$filter" --arg current "$current" --arg target "$target" '
        { $filter,
          remaining: (split("\u0000") | map(select(length > 0 and . != $current and . != $target))),
          history: ($state.history | map(select(. != "" and . != $current and . != $target)) |
            . + (if $current == "" or $current == $target then [] else [$current] end)
              + [$target] | .[-100:]) }'); or return
    if test "$target" != "$current"; and not noctalia msg wallpaper-set "$target"
        shadow_error 'Wallpaper did not apply; the saved rotation was not changed'
        return 1
    end
    printf '%s\n' "$updated" | atomic_write (shadow_state)/wallpaper.json
end

function wallpaper_action --argument-names action kind
    switch "$action"
        case status
            wallpaper_state | jq -r '.filter'
            return $pipestatus[1]
        case picker
            noctalia msg panel-open wallpaper
        case select list
            wallpaper_filter_picker "$action" "$kind"
        case history
            wallpaper_history_picker
        case all
            change_wallpaper next all
        case next random
            change_wallpaper next
        case previous
            change_wallpaper previous
        case '*'
            shadow_error "Unknown wallpaper action: $action"
    end
end
