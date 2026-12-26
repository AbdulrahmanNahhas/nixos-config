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
        {path: $path, name: $parts[0], tags: ($parts[1:] | map(select(test("^[0-9]+$") | not) | ascii_downcase))})'
end

function wallpaper_filter_file
    printf '%s/wallpaper-tag/filter\n' (noctalia_state)
end

function current_wallpaper_filter
    set -l file (wallpaper_filter_file)
    if test -f "$file"
        set -l saved (cat -- "$file" | string collect)
        test $pipestatus[1] -eq 0; or return 1
        string trim -- "$saved"
        return 0
    else
        echo all
    end
end

function apply_wallpaper --argument-names target filter
    set -l history_file (shadow_state)/wallpapers.json
    set -l wallpaper_history (read_json "$history_file" '[]'); or return
    set -l previous (noctalia msg wallpaper-get | string trim)
    set -l updated (printf '%s' "$wallpaper_history" |
        jq -c --arg previous "$previous" --arg target "$target" \
            'map(select(. != $previous and . != $target)) + [$previous, $target] | .[-100:]'); or return
    if not noctalia msg wallpaper-set "$target"
        shadow_error 'Wallpaper did not apply; filter and history were not changed'
        return 1
    end
    printf '%s\n' "$filter" | atomic_write (wallpaper_filter_file); or return
    printf '%s\n' "$updated" | atomic_write "$history_file"
end

function wallpaper_action --argument-names action kind
    switch "$action"
        case status
            current_wallpaper_filter
            return
        case picker
            noctalia msg panel-open wallpaper
            return
    end
    set -l images (wallpaper_library); or return
    set -l filter (current_wallpaper_filter); or return
    switch "$action"
        case select list
            set -l values
            switch "$kind"
                case tag
                    set values (printf '%s' "$images" | jq -r '[.[].tags[]] | unique[]')
                case name
                    set values (printf '%s' "$images" | jq -r '.[].name' | sort -uV)
                case '*'
                    shadow_error 'Expected tag or name'
                    return 1
            end
            if test "$action" = list
                printf '%s\n' 'All wallpapers' $values
                return 0
            end
            set -l selected (choose "Filter by $kind" 'All wallpapers' $values)
            switch $status
                case 1
                    return 0
                case 2
                    return 1
            end
            set filter all
            if test "$selected" != 'All wallpapers'
                set filter "$kind:"(string lower -- "$selected")
            end
        case all
            set filter all
        case history
            set -l wallpaper_history (read_json (shadow_state)/wallpapers.json '[]'); or return
            set -l choices
            for file in (printf '%s' "$wallpaper_history" | jq --raw-output0 'reverse[]' | string split0)
                if test -e "$file"
                    set -a choices "$file"
                end
            end
            if not set -q choices[1]
                shadow_error 'History starts when wallpapers are changed through this menu'
                return 1
            end
            set -l selected (choose 'Wallpaper history' $choices)
            switch $status
                case 0
                    apply_wallpaper "$selected" "$filter"
                case 1
                    return 0
                case '*'
                    return 1
            end
            return
    end
    set -l paths (printf '%s' "$images" | jq --raw-output0 --arg filter "$filter" '
        ($filter | split(":")) as $parts | ($parts[1:] | join(":")) as $value |
        .[] | select($filter == "all" or
        (if $parts[0] == "name" then (.name | ascii_downcase) == $value else .tags | index($value) != null end)) |
        .path' | string split0)
    if not set -q paths[1]
        shadow_error "No images match $filter; choose another filter"
        return 1
    end
    set -l target
    set -l current (noctalia msg wallpaper-get | string trim)
    set -l index (contains -i -- "$current" $paths)
    switch "$action"
        case next
            set index (default_arg 0 $index)
            set -l position (math "$index % "(count $paths)" + 1")
            set target "$paths[$position]"
        case previous
            if not set -q index[1]; or test "$index" = 1
                set target "$paths[-1]"
            else
                set -l position (math "$index - 1")
                set target "$paths[$position]"
            end
        case random
            set -l bag_file (shadow_state)/shuffle.json
            set -l saved (read_json "$bag_file" '{}'); or return
            set -l remaining
            for file in (printf '%s' "$saved" | jq --raw-output0 --arg filter "$filter" 'select(.filter == $filter) | .remaining[]' | string split0)
                if test "$file" != "$current"; and contains -- "$file" $paths
                    set -a remaining "$file"
                end
            end
            if not set -q remaining[1]
                for file in $paths
                    if test "$file" != "$current"
                        set -a remaining "$file"
                    end
                end
                if not set -q remaining[1]
                    set remaining $paths
                end
                set remaining (printf '%s\0' $remaining | shuf -z | string split0)
            end
            apply_wallpaper "$remaining[1]" "$filter"; or return
            printf '%s\0' $remaining[2..-1] | jq -Rsc --arg filter "$filter" \
                '{$filter, remaining: (split("\u0000") | map(select(length > 0)))}' | atomic_write "$bag_file"
            return $status
        case all select
            set target "$paths[1]"
        case '*'
            shadow_error "Unknown wallpaper action: $action"
            return 1
    end
    apply_wallpaper "$target" "$filter"
end
