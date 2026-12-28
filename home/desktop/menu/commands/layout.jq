def append_unique($items):
    reduce $items[] as $item (. ; if index($item) == null then . + [$item] else . end);

def appearance($opacity):
    if $opacity != "solid" and $opacity != "soft" then error("Panel opacity must be solid or soft") else . end
    | ($opacity == "soft") as $blur
    | (if $blur then 0.85 else 1.0 end) as $alpha
    | .bar.default.background_opacity = $alpha
    | .bar.default.compositor_blur = $blur
    | .dock.background_opacity = $alpha
    | .dock.compositor_blur = $blur
    | .shell.panel.transparency_mode = $opacity
    | .shell.settings_window_translucent = false
    | .osd.background_opacity = $alpha
    | .plugin_settings["avivbintangaringga/nix-monitor"].panel_card_opacity = (if $blur then 85 else 100 end);

def attached_plugin_panels:
    {
        "avivbintangaringga/nix-monitor": ["panel"],
        "ycf/mawaqit": ["panel"],
        "noctalia/umbriel-companion": ["panel"],
        "noctalia/wallhaven": ["browser"],
        "alexander/screen-toolkit": ["panel", "result", "pick"]
    }
    | with_entries(.value |= reduce .[] as $entry ({}; . + {
        "\($entry)_placement": "attached", "\($entry)_position": "auto",
        "\($entry)_open_near_click": false, "\($entry)_layer": "overlay"
    }));

def launcher_overrides:
    {
        show_app_actions: true, width: 600, default_view: "recent",
        search_position: "bottom", category_icons_only: true, show_navigation_labels: false
    } as $obsolete
    | (. // {}) | with_entries(.key as $key | select(.value != $obsolete[$key] or ($obsolete | has($key) | not)))
    | del(.layout, .categories, .app_grid, .dmenu.entry.shadow_menu, .dmenu.entry.shadow_actions);

def desktop_config:
    . as $settings
    | del(.bar, .theme.templates.user.luciole, .theme.templates.enable_builtin_templates,
          .theme.templates.enable_community_templates, .plugin_settings["ashur-d/wallpaper-widget"])
    | if .theme.templates.builtin_ids == null then .
      else .theme.templates.builtin_ids |= append_unique(["luciole"]) end
    | if .theme.templates.community_ids == null then .
      else .theme.templates.community_ids |= append_unique(["opencode"]) end
    | .plugins.enabled = (($settings.plugins.enabled // $base.plugins.enabled)
        | map(select(. != "ashur-d/wallpaper-widget"))
        | append_unique(["noctalia/umbriel-companion", "shadow/actions", "gitgxldf1sh/proton-wireguard"]))
    | if $settings.plugins.source == null then . else
        .plugins.source = ([$settings.plugins.source[] | select(.name != "shadow-local")] +
            [$base.plugins.source[] | select(.name == "shadow-local") | .location = $local_source])
      end
    | .desktop_widgets = (($settings.desktop_widgets // {}) | del(.widget["desktop-weather", "desktop-calendar"])) * $base.desktop_widgets
    | .shell.launcher |= launcher_overrides
    | .shell.panel = (($settings.shell.panel // {}) + $base.shell.panel)
    | .widget = ($base.widget * ($settings.widget // {}))
    | .widget.umbriel_companion = $base.widget.umbriel_companion
    | .widget.taskbar = (($settings.widget.taskbar // {}) | del(.pinned))
    | del(.widget.widget_2)
    | .widget.active_window += $base.widget.active_window
    | .widget.clock += ($base.widget.clock | {enabled, format, tooltip_format})
    | .widget.notifications.hide_when_no_unread = $base.widget.notifications.hide_when_no_unread
    | .widget.launcher += ($base.widget.launcher | {custom_image, custom_image_colorize, scale, actions})
    | .widget.network.vpn_status = $base.widget.network.vpn_status
    | .widget["proton-vpn"] = $base.widget["proton-vpn"]
    | .widget["nix-monitor"] = $base.widget["nix-monitor"]
    | .widget.ram = $base.widget.ram
    | .widget.session = $base.widget.session
    | .widget.clock.actions.left = $base.widget.clock.actions.left
    | .widget.weather.actions.left = $base.widget.weather.actions.left
    | .hot_corners.bottom_left = $base.hot_corners.bottom_left
    | .hot_corners.enabled = $base.hot_corners.enabled
    | .hot_corners.top_left = $base.hot_corners.top_left
    | .hot_corners.top_right = $base.hot_corners.top_right
    | if .wallpaper.automation.enabled == true then .wallpaper.automation.enabled = false else . end
    | if .wallpaper.transition_duration == 2500 then .wallpaper.transition_duration = $base.wallpaper.transition_duration else . end
    | .plugin_settings["avivbintangaringga/nix-monitor"] += $base.plugin_settings["avivbintangaringga/nix-monitor"]
    | .plugin_settings *= attached_plugin_panels
    | .dock += $base.dock;

def either_visible:
    .bar.default.enabled != false or .dock.enabled != false;

def visibility($visible):
    .bar.default.enabled = $visible | .dock.enabled = $visible;

if $mode == "panels" then
    visibility(either_visible | not)
elif $mode == "opacity" then
    (.shell.panel.transparency_mode // "solid") as $previous
    | appearance(if $opacity != "toggle" then $opacity elif $previous == "solid" then "soft" else "solid" end)
elif $mode == "migrate" then
    ($migrating or either_visible) as $visible
    | (.shell.panel.transparency_mode // $old.opacity // "solid") as $previous
    | desktop_config | appearance($previous) | visibility($visible)
else
    error("Unknown Noctalia settings action")
end
