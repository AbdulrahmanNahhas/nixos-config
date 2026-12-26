function toml_codec
    "$SHADOW_TOML_PYTHON" "$shadow_commands_dir/toml-codec.py" $argv
end

function panel_opacity --argument-names mode
    if test "$mode" = pick
        set -l selection (choose 'Panel opacity' 'Solid · 100%' 'Translucent · 85% + blur')
        switch $status
            case 1
                return 0
            case 2
                return 1
        end
        switch "$selection"
            case 'Solid · 100%'
                set mode solid
            case '*'
                set mode soft
        end
    end
    update_noctalia opacity "$mode"
end

function update_noctalia
    set -l state (noctalia_state)
    mkdir -p "$state"; or return
    flock --exclusive --timeout 5 "$state/.shadow-settings.lock" (status fish-path) \
        --no-config "$shadow_entry" noctalia-update-locked $argv
end

function save_noctalia --argument-names file mode
    set -l work (mktemp -d (path dirname "$file")/.shadow-settings.XXXXXXXX); or return
    set -l candidate "$work/settings.toml"
    if test -f "$file"; and not cp -p -- "$file" "$work/original"
        rmdir -- "$work"
        return 1
    end

    set -l result 1
    if toml_codec write "$file" >"$candidate"; and noctalia config validate "$candidate" >/dev/null
        if mv -f -- "$candidate" "$file"
            if test "$mode" = migrate; or noctalia msg config-reload >/dev/null
                set result 0
            else
                if test -f "$work/original"
                    if not mv -f -- "$work/original" "$file"
                        shadow_error "Could not reload Noctalia or restore settings; backup retained at $work/original"
                        return 1
                    end
                else
                    rm -- "$file"; or return 1
                end
                shadow_error 'Could not reload Noctalia; settings restored'
            end
        end
    end
    rm -f -- "$work/original" "$candidate"
    rmdir -- "$work"
    return $result
end

function update_noctalia_locked --argument-names mode opacity
    umask 077
    set -l settings_file (noctalia_state)/settings.toml
    set -l settings (toml_codec read "$settings_file"); or return
    set -l base '{}'
    set -l old '{}'
    set -l legacy (shadow_state)/bar-layout.json
    set -l migrating false
    switch "$mode"
        case migrate
            if test "$settings" = '{}'
                return 0
            end
            test -r "$SHADOW_NOCTALIA_BASE"; or shadow_error 'Noctalia base configuration is missing'; or return
            set base (toml_codec read "$SHADOW_NOCTALIA_BASE"); or return
            if test -f "$legacy"
                set old (read_json "$legacy" '{}'); or return
                set migrating true
            end
    end
    set -l updated (printf '%s' "$settings" | jq -cS \
        --arg mode "$mode" --arg opacity "$opacity" \
        --arg local_source "$SHADOW_NOCTALIA_PLUGIN_SOURCE" --argjson base "$base" \
        --argjson old "$old" --argjson migrating "$migrating" -f "$shadow_commands_dir/layout.jq"); or return
    if test "$updated" != "$settings"
        printf '%s\n' "$updated" | save_noctalia "$settings_file" "$mode"; or return
    end
    if test "$mode" = migrate; and test "$migrating" = true
        rm -- "$legacy"
    end
end
