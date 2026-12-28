set -l root (path normalize -- (path dirname (status filename))/..)
set -gx SHADOW_TEST_DIR (mktemp -d /tmp/opencode/shadow-desktop.XXXXXXXX 2>/dev/null; or mktemp -d)
set -q SHADOW_TEST_DIR[1]; or exit 1
set -e NOCTALIA_STATE_HOME
set -gx XDG_STATE_HOME "$SHADOW_TEST_DIR/state"
set -gx WALLPAPER_DIRECTORY "$SHADOW_TEST_DIR/wallpapers"
set -gx SHADOW_NOCTALIA_BASE "$root/../noctalia/config.toml"
set -gx SHADOW_TEST_REAL_NOCTALIA (command -s noctalia)
set -gx SHADOW_TOML_PYTHON (set -q SHADOW_TOML_PYTHON[1]; and printf '%s\n' "$SHADOW_TOML_PYTHON"; or command -s python3)
set -g test_shadow (status fish-path) --no-config "$root/commands/main.fish"
set -g test_codec "$SHADOW_TOML_PYTHON" "$root/commands/toml-codec.py"
mkdir -p "$SHADOW_TEST_DIR/bin" "$WALLPAPER_DIRECTORY" "$XDG_STATE_HOME/noctalia/shadow"; or exit 1

function cleanup --on-event fish_exit
    rm -rf -- "$SHADOW_TEST_DIR"
end

function mock --argument-names name body
    set -l file "$SHADOW_TEST_DIR/bin/$name"
    printf '#!%s --no-config\n%s\n' (status fish-path) "$body" >"$file"
    chmod +x "$file"
end

mock noctalia '
    if test "$argv[1]" = dmenu
        cat >/dev/null
        switch "$argv[3]"
            case Display
                echo eDP-1
            case "eDP-1 · current *"
                echo 1920x1080@60
            case "Keep display mode?*"
                exit 124
            case "Filter wallpapers by *"
                echo "$SHADOW_TEST_SELECTION"
        end
        exit
    end
    switch "$argv[2]"
        case config-reload
            test "$SHADOW_TEST_FAIL_RELOAD" != 1
        case wallpaper-get
            cat "$SHADOW_TEST_DIR/current"
        case wallpaper-set
            test "$SHADOW_TEST_FAIL_WALLPAPER" != 1; or exit 1
            printf "%s\n" "$argv[3]" >"$SHADOW_TEST_DIR/current"
        case panel-close
            exit 0
        case "*"
            exec "$SHADOW_TEST_REAL_NOCTALIA" $argv
    end'
mock niri '
    if contains -- --json $argv
        echo \'{"eDP-1":{"name":"eDP-1","current_mode":0,"modes":[{"width":1920,"height":1080,"refresh_rate":120000},{"width":1920,"height":1080,"refresh_rate":60000}]}}\'
    else
        printf "%s\n" "$argv[5]" >>"$SHADOW_TEST_DIR/display"
    end'
set -gx PATH "$SHADOW_TEST_DIR/bin" $PATH

function check_layout
    set -l settings "$XDG_STATE_HOME/noctalia/settings.toml"
    set -l legacy "$XDG_STATE_HOME/noctalia/shadow/bar-layout.json"
    set -l duration ($test_codec read "$SHADOW_NOCTALIA_BASE" | jq -e '.wallpaper.transition_duration'); or return 1
    printf '%s\n' '{"name":"traditional","opacity":"soft"}' >"$legacy"
    printf '%s\n' \
        '[bar]' 'order = ["default", "Utilities"]' \
        '[bar.default]' 'position = "bottom"' \
        '[bar.Utilities]' 'position = "right"' \
        '[dock]' 'enabled = false' \
        '[plugins]' 'enabled = ["custom/plugin"]' \
        '[plugin_settings."ycf/mawaqit"]' 'city = "Custom city"' 'panel_placement = "floating"' \
        '[shell.launcher]' 'width = 600' 'layout = "full"' 'search_position = "top"' \
        '[wallpaper]' 'directory = "/example/wallpapers"' 'transition_duration = 2500' \
        '[wallpaper.automation]' 'enabled = true' \
        '[hot_corners]' 'enabled = false' \
        '[hot_corners.top_left]' 'action = "none"' \
        '[hot_corners.top_right]' 'action = "none"' \
        '[theme.templates]' 'community_ids = ["example"]' \
        '[future_setting]' 'date = 2026-12-24' >"$settings"

    $test_shadow noctalia-migrate; or return 1
    not test -e "$legacy"; or return 1
    $test_codec read "$settings" | jq -e --argjson duration "$duration" '
        .bar.default.enabled and .dock.enabled and .bar.default.background_opacity == 0.85
        and (.bar | has("Utilities") | not) and (.bar.default | has("position") | not)
        and .dock.position == "bottom" and .shell.panel.launcher_placement == "attached"
        and .wallpaper.directory == "/example/wallpapers"
        and .wallpaper.transition_duration == $duration and (.wallpaper.automation.enabled | not)
        and .hot_corners.enabled
        and (.hot_corners.top_left.command | endswith("exec shadow wallpaper next; fi"))
        and (.hot_corners.top_right.command | endswith("exec noctalia msg panel-open launcher /menu; fi"))
        and .plugin_settings["ycf/mawaqit"].city == "Custom city"
        and .plugin_settings["ycf/mawaqit"].panel_placement == "attached"
        and (.plugins.enabled | index("custom/plugin") != null and index("gitgxldf1sh/proton-wireguard") != null)
        and .theme.templates.community_ids == ["example", "opencode"]
        and .shell.launcher == {search_position: "top"}' >/dev/null; or return 1
    string match -qr '^date = 2026-12-24$' <"$settings"; or return 1

    set -l migrated (cat "$settings" | string collect)
    $test_shadow noctalia-migrate; or return 1
    test "$migrated" = "$(cat "$settings")"; or return 1
    $test_shadow panels; or return 1
    $test_shadow noctalia-migrate; or return 1
    $test_shadow opacity solid; or return 1
    $test_codec read "$settings" | jq -e '
        .bar.default.enabled == false and .dock.enabled == false
        and .bar.default.background_opacity == 1' >/dev/null; or return 1
    $test_shadow panels; or return 1
    $test_codec read "$settings" | jq -e '.bar.default.enabled and .dock.enabled' >/dev/null; or return 1
    set -l restored (cat "$settings" | string collect)
    not env SHADOW_TEST_FAIL_RELOAD=1 $test_shadow panels 2>/dev/null; or return 1
    test "$restored" = "$(cat "$settings")"
end

function check_display
    set -lx NIRI_SOCKET /mock/socket
    set -lx XDG_CURRENT_DESKTOP niri
    $test_shadow run display-mode; or return 1
    test "$(cat "$SHADOW_TEST_DIR/display")" = (printf '1920x1080@60\n1920x1080@120' | string collect)
end

function check_wallpapers
    set -l library "$WALLPAPER_DIRECTORY"
    set -l nature "$library/Scene - 001 - Nature.jpg" "$library/Scene - 002 - nature.png" \
        "$library/Scene - 003 - nature.webp" "$library/Scene - 004 - nature.avif"
    set -l space "$library/Space - 001 - blue.png"
    set -l saved "$XDG_STATE_HOME/noctalia/shadow/wallpaper.json"
    touch "$space" $nature
    # Start on a wallpaper outside the filter. The first round must show all four.
    printf '%s\n' "$space" >"$SHADOW_TEST_DIR/current"
    test "$($test_shadow wallpaper status)" = all; or return 1
    $test_shadow wallpaper previous; or return 1
    test "$(cat "$SHADOW_TEST_DIR/current")" = "$nature[4]"; or return 1
    printf '%s\n' "$space" >"$SHADOW_TEST_DIR/current"
    env SHADOW_TEST_SELECTION=nature $test_shadow wallpaper select tag; or return 1
    set -l shown "$(cat "$SHADOW_TEST_DIR/current")"
    set -l snapshot "$(cat "$saved")"
    set -l queued (jq -r '.remaining[0]' "$saved")
    not env SHADOW_TEST_FAIL_WALLPAPER=1 $test_shadow wallpaper next 2>/dev/null; or return 1
    test "$snapshot" = "$(cat "$saved")"; or return 1
    $test_shadow wallpaper next; or return 1
    test "$(cat "$SHADOW_TEST_DIR/current")" = "$queued"; or return 1
    set -a shown "$queued"
    for advance in next random
        $test_shadow wallpaper "$advance"; or return 1
        set -a shown "$(cat "$SHADOW_TEST_DIR/current")"
    end
    test (printf '%s\n' $shown | sort | string collect) = (printf '%s\n' $nature | sort | string collect); or return 1
    test "$($test_shadow wallpaper status)" = tag:nature; or return 1
    $test_shadow wallpaper random; or return 1
    not contains -- "$(cat "$SHADOW_TEST_DIR/current")" $shown[3..4]; or return 1

    env SHADOW_TEST_SELECTION=blue $test_shadow wallpaper select tag; or return 1
    test "$(cat "$SHADOW_TEST_DIR/current")" = "$space"; or return 1
    $test_shadow wallpaper next; or return 1
    test "$(cat "$SHADOW_TEST_DIR/current")" = "$space"; or return 1
    $test_shadow wallpaper all; or return 1
    test "$($test_shadow wallpaper status)" = all; or return 1
    contains -- "$(cat "$SHADOW_TEST_DIR/current")" $nature; or return 1

    # A legacy saved tag and its unconsumed shuffle survive the upgrade.
    mv "$saved" "$SHADOW_TEST_DIR/new-state"; or return 1
    mkdir -p "$XDG_STATE_HOME/noctalia/wallpaper-tag"
    printf '%s\n' tag:nature >"$XDG_STATE_HOME/noctalia/wallpaper-tag/filter"
    jq -cn --arg next "$nature[2]" \
        '{filter: "tag:nature", remaining: [$next]}' >"$XDG_STATE_HOME/noctalia/shadow/shuffle.json"
    jq -cn --arg past "$space" '[$past]' >"$XDG_STATE_HOME/noctalia/shadow/wallpapers.json"
    printf '%s\n' "$nature[1]" >"$SHADOW_TEST_DIR/current"
    $test_shadow wallpaper next; or return 1
    test "$(cat "$SHADOW_TEST_DIR/current")" = "$nature[2]"; or return 1
    jq -e --arg space "$space" --arg first "$nature[1]" --arg second "$nature[2]" \
        '.history == [$space, $first, $second]' "$saved" >/dev/null
end

for check in check_layout check_display check_wallpapers
    if not $check
        echo "Failed: $check" >&2
        exit 1
    end
end
echo 'Fish desktop checks passed: layout migration, visibility, rollback, display timeout, and wallpaper rotation.'
