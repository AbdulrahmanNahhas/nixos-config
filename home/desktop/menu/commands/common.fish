function shadow_error
    printf '%s\n' "$argv" >&2
    return 1
end

function noctalia_state
    if set -q NOCTALIA_STATE_HOME[1]; and test -n "$NOCTALIA_STATE_HOME"
        printf '%s/noctalia\n' "$NOCTALIA_STATE_HOME"
    else if set -q XDG_STATE_HOME[1]; and test -n "$XDG_STATE_HOME"
        printf '%s/noctalia\n' "$XDG_STATE_HOME"
    else
        printf '%s/.local/state/noctalia\n' "$HOME"
    end
end

function shadow_state
    printf '%s/shadow\n' (noctalia_state)
end

function read_json --argument-names file fallback
    if test -e "$file"
        jq -c . "$file"
    else
        printf '%s\n' "$fallback"
    end
end

function atomic_write --argument-names file
    mkdir -p (path dirname "$file"); or return
    set -l temporary (mktemp "$file.XXXXXXXX"); or return
    if cat >"$temporary"; and mv -f -- "$temporary" "$file"
        return 0
    end
    rm -f -- "$temporary"
    return 1
end

function probe
    set -l result (timeout 3s $argv 2>/dev/null | string collect)
    if test $pipestatus[1] -eq 0
        string trim -- "$result"
    else
        printf 'Unavailable\n'
    end
end

# 1 is dismissal, 2 is a picker error.
function choose --argument-names title
    set -l picker noctalia dmenu -p "$title"
    if test "$argv[2]" = --timeout
        set picker timeout --kill-after=1s "$argv[3]s" $picker
        set -e argv[2..3]
    end
    set -l rows $argv[2..-1]
    set -q rows[1]; or return 1

    set -l selection (printf '%s\n' $rows | $picker)
    switch $status
        case 0
            if contains -- "$selection" $rows
                printf '%s\n' "$selection"
                return 0
            end
        case 1
        case 124 137
            if test "$picker[1]" = timeout
                # Close the picker left behind by a timed-out IPC client.
                timeout 1s noctalia msg panel-close launcher >/dev/null 2>&1
                return 1
            end
            return 2
        case '*'
            printf 'Picker failed: %s\n' "$title" >&2
            return 2
    end
    return 1
end

function compositor
    if string match -qi '*umbriel*' -- "$XDG_CURRENT_DESKTOP"
        echo umbriel
    else if test -n "$NIRI_SOCKET"
        echo niri
    else
        echo unknown
    end
end

function default_arg --argument-names fallback value
    if set -q argv[2]
        printf '%s\n' "$value"
    else
        printf '%s\n' "$fallback"
    end
end
