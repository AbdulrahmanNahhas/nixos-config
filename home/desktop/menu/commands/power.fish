function displays
    set -l outputs
    set -l filter
    if test (compositor) = niri
        set outputs (niri msg --json outputs | string collect); or return 1
        set filter '[.[] | select(.current_mode != null) |
            {name, mode: (.modes[.current_mode] | mode_name(.refresh_rate)),
             width: .modes[.current_mode].width, height: .modes[.current_mode].height,
             modes: [.modes[] | {mode: mode_name(.refresh_rate), hz: (.refresh_rate / 1000), width, height}]}]'
    else
        set outputs (wlr-randr --json 2>/dev/null | string collect)
        if test $pipestatus[1] -ne 0
            shadow_error 'This session does not expose wlr-output-management; display controls are unavailable'
            return 1
        end
        set filter '[.[] | select(.enabled) |
            first(.modes[] | select(.current)) as $mode |
            {name, mode: ($mode | mode_name(.refresh)), width: $mode.width, height: $mode.height,
             modes: [.modes[] | {mode: mode_name(.refresh), hz: (.refresh / 1000), width, height}]}]'
    end
    printf '%s\n' "$outputs" | jq -c 'def mode_name(refresh): "\(.width)x\(.height)@\(refresh / 1000)"; '"$filter"
end

function set_display --argument-names name mode
    if test (compositor) = niri
        niri msg output "$name" mode "$mode"
    else
        wlr-randr --output "$name" --mode "$mode"
    end
    or shadow_error "Could not change $name to $mode"
end

function display_picker
    set -l outputs (displays); or return 1
    set -l selected (choose Display (printf '%s' "$outputs" | jq -r '.[].name'))
    switch $status
        case 1
            return 0
        case 2
            return 1
    end
    set -l output (printf '%s' "$outputs" | jq -c --arg name "$selected" '.[] | select(.name == $name)')
    set -l previous (printf '%s' "$output" | jq -r .mode)
    set -l mode (choose "$selected · current $previous" (printf '%s' "$output" | jq -r '.modes[].mode' | sort -u))
    switch $status
        case 1
            return 0
        case 2
            return 1
    end
    set_display "$selected" "$mode"; or return
    set -l keep (choose 'Keep display mode? Reverts in 15 seconds' --timeout 15 Revert Keep)
    set -l result $status
    if test "$keep" != Keep
        set_display "$selected" "$previous"; or return
    end
    test $result -ne 2
end

function travel --argument-names action
    set -l file (shadow_state)/travel.json
    switch "$action"
        case restore
            if not test -f "$file"
                shadow_error 'No saved Travel mode settings'
                return 1
            end
            set -l saved (jq -c . "$file"); or return
            for output in (printf '%s' "$saved" | jq -c '.outputs[]')
                set_display (printf '%s' "$output" | jq -r .name) (printf '%s' "$output" | jq -r .mode); or return
            end
            powerprofilesctl set (printf '%s' "$saved" | jq -er .profile)
            or shadow_error 'Power profile restore failed; saved settings retained'
            or return
            brightnessctl --device (printf '%s' "$saved" | jq -er .backlight) set (printf '%s' "$saved" | jq -er .brightness)
            or shadow_error 'Brightness restore failed; saved settings retained'
            or return
            rm -- "$file"; or return
            echo 'Previous display modes, brightness and power profile restored.'
        case travel
            if test -e "$file"
                shadow_error 'Travel settings already saved. Restore before applying again.'
                return 1
            end
            set -l outputs (displays); or return
            set -l internal (printf '%s' "$outputs" | jq -ce 'first(.[] | select(.name | startswith("eDP-")))'); or shadow_error 'Internal display not found'; or return
            set -l name (printf '%s' "$internal" | jq -r .name)
            set -l mode (printf '%s' "$internal" | jq -er '. as $display | first(.modes[] |
                select(.width == $display.width and .height == $display.height and .hz >= 59 and .hz <= 61)) | .mode')
            or shadow_error 'No 60 Hz mode at the current internal display resolution'
            or return
            set -l backlights (brightnessctl --machine-readable info | string split -f1 ,)
            test $pipestatus[1] -eq 0; and set -q backlights[1]; or return 1
            set -l backlight "$backlights[1]"
            set -l brightness (brightnessctl --device "$backlight" get); or return
            set -l profile (powerprofilesctl get); or return
            # Save before applying so a partial failure still has a recovery path.
            set -l saved (jq -nc --argjson outputs "$outputs" --arg profile "$profile" \
                --arg backlight "$backlight" --argjson brightness "$brightness" \
                '{outputs: ($outputs | map({name, mode})), $profile, $backlight, $brightness}'); or return
            printf '%s\n' "$saved" | atomic_write "$file"; or return
            set_display "$name" "$mode"; or return
            powerprofilesctl set power-saver; or shadow_error 'Power saver failed. Use shadow mode restore.'; or return
            brightnessctl --device "$backlight" set 30%; or shadow_error 'Brightness change failed. Use shadow mode restore.'; or return
            echo 'Travel: 60 Hz, power-saver, brightness 30%. Use shadow mode restore to undo.'
            echo 'NVIDIA is not forcibly disabled. Check shadow status for runtime suspension.'
        case '*'
            shadow_error 'Expected travel or restore'
    end
end

function focus_mode --argument-names mode
    set -l file (shadow_state)/focus.json
    if test "$mode" = restore
        if not test -f "$file"
            shadow_error 'No saved Focus or Presentation settings'
            return 1
        end
        if jq -e '.presentation == true' "$file" >/dev/null; and systemctl --user is-active --quiet shadow-presentation.service
            systemctl --user stop shadow-presentation.service
            or shadow_error 'Could not release Presentation inhibitor; saved state retained'
            or return
        end
        set -l dnd (jq -er .dnd "$file"); or return
        noctalia msg notification-dnd-set "$dnd"; or shadow_error 'Could not restore notifications; saved state retained'; or return
        rm -- "$file"
        return
    end
    if test -e "$file"
        shadow_error 'Restore the current Focus or Presentation mode first'
        return 1
    end
    set -l dnd (noctalia msg notification-dnd-status | string trim)
    if not contains -- "$dnd" on off
        shadow_error 'Cannot read notification state'
        return 1
    end
    set -l saved (jq -nc --arg dnd "$dnd" --arg mode "$mode" '{$dnd, presentation: ($mode == "presentation")}'); or return
    printf '%s\n' "$saved" | atomic_write "$file"; or return
    if test "$mode" = presentation
        systemd-run --user --unit=shadow-presentation --collect systemd-inhibit \
            --what=idle:sleep --who=Shadow --why=Presentation sleep infinity
        or shadow_error 'Could not start Presentation inhibitor. Restore saved mode before retrying.'
        or return
    end
    noctalia msg notification-dnd-set on
    or shadow_error 'Could not silence notifications. Restore saved mode before retrying.'
end
