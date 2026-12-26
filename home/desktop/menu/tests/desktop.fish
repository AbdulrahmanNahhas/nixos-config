set -l root (path normalize -- (path dirname (status filename))/..)
set -gx SHADOW_TEST_DIR (mktemp -d /tmp/opencode/shadow-desktop.XXXXXXXX 2>/dev/null; or mktemp -d)
set -q SHADOW_TEST_DIR[1]; or exit 1
set -e NOCTALIA_STATE_HOME
set -gx XDG_STATE_HOME "$SHADOW_TEST_DIR/state"
set -gx WALLPAPER_DIRECTORY "$SHADOW_TEST_DIR/wallpapers"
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
        end
        exit
    end
    switch "$argv[2]"
        case config-reload
            test "$SHADOW_TEST_FAIL_RELOAD" != 1
        case wallpaper-get
            cat "$SHADOW_TEST_DIR/current"
        case wallpaper-set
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
    printf '%s\n' '{"name":"traditional","opacity":"soft"}' >"$legacy"
    printf '%s\n' \
        '[bar]' 'order = ["default", "Utilities"]' \
        '[bar.default]' 'position = "bottom"' \
        '[bar.Utilities]' 'position = "right"' \
        '[dock]' 'enabled = false' \
        '[plugins]' 'enabled = ["custom/plugin"]' \
        '[plugin_settings."ycf/mawaqit"]' 'city = "Custom city"' 'panel_placement = "floating"' \
        '[shell.launcher]' 'width = 600' 'layout = "full"' 'search_position = "top"' \
        '[wallpaper]' 'directory = "/example/wallpapers"' \
        '[theme.templates]' 'community_ids = ["example"]' \
        '[future_setting]' 'date = 2026-12-24' >"$settings"

    $test_shadow noctalia-migrate; or return 1
    not test -e "$legacy"; or return 1
    $test_codec read "$settings" | jq -e '
        .bar.default.enabled and .dock.enabled and .bar.default.background_opacity == 0.85
        and (.bar | has("Utilities") | not) and (.bar.default | has("position") | not)
        and .dock.position == "bottom" and .shell.panel.launcher_placement == "attached"
        and .wallpaper.directory == "/example/wallpapers"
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
    set -l first "$WALLPAPER_DIRECTORY/01 - Nature.jpg"
    set -l second "$WALLPAPER_DIRECTORY/02 - Space.png"
    touch "$first" "$second"
    printf '%s\n' "$first" >"$SHADOW_TEST_DIR/current"
    $test_shadow wallpaper next; or return 1
    test "$(cat "$SHADOW_TEST_DIR/current")" = "$second"; or return 1
    $test_shadow wallpaper previous; or return 1
    test "$(cat "$SHADOW_TEST_DIR/current")" = "$first"; or return 1
    $test_shadow wallpaper random; or return 1
    test "$(cat "$SHADOW_TEST_DIR/current")" = "$second"; or return 1
    jq -e --arg first "$first" --arg second "$second" \
        '. == [$first, $second]' "$XDG_STATE_HOME/noctalia/shadow/wallpapers.json" >/dev/null
end

for check in check_layout check_display check_wallpapers
    if not $check
        echo "Failed: $check" >&2
        exit 1
    end
end
echo 'Fish desktop checks passed: layout migration, visibility, rollback, display timeout, and wallpaper history.'
