{ pkgs, ... }:
let
  desktop = pkgs.singularity-desktop-core;
  compositor = desktop.labwcPackage;
  # TODO: TEMPORARY FIX — Remove when Sinty exposes two-finger right-click settings.
  touchpadCompositor = compositor.overrideAttrs (old: {
    postPatch = (old.postPatch or "") + ''
      substituteInPlace src/config/rcxml.c \
        --replace-fail 'category->type = get_device_type(content);' \
          'category->type = get_device_type(content);
          if (category->type == LAB_LIBINPUT_DEVICE_TOUCHPAD) {
            category->tap = LIBINPUT_CONFIG_TAP_ENABLED;
            category->tap_button_map = LIBINPUT_CONFIG_TAP_MAP_LRM;
            category->click_method = LIBINPUT_CONFIG_CLICK_METHOD_CLICKFINGER;
            category->clickfinger_button_map = LIBINPUT_CONFIG_CLICKFINGER_MAP_LRM;
          }'
    '';
  });

  sintyApp =
    package:
    package.overrideAttrs (old: {
      buildCommand = old.buildCommand + ''
        for entry in "$out/share/applications/"*.desktop; do
          [ -f "$entry" ] || continue
          sed -i '/^OnlyShowIn=/d; /^NotShowIn=/d; /^\[Desktop Entry\]$/a OnlyShowIn=Singularity;' "$entry"
        done
      '';
    });
in
{
  singularity-flake.cache.enable = true;

  # The upstream module only installs the bundled apps with its default package.
  environment.systemPackages =
    with pkgs;
    [ xrdb ]
    ++ map sintyApp [
      singularity-files
      singularity-calculator
      singularity-calendar
      singularity-edit
      singularity-git
      singularity-leafs
      singularity-monitor
      singularity-music
      singularity-photos
      singularity-videos
      singularity-write
    ];

  programs.singularity-desktop = {
    enable = true;

    package = desktop.overrideAttrs (core: {
      paths = map (path: if path == "${compositor}" then touchpadCompositor else path) core.paths;
      passthru = core.passthru // {
        labwcPackage = touchpadCompositor;
      };
    });

    greeter = {
      enable = false; # Enables the singularity greeter (default = false)
      # background = /path/to/image.jpg # You can also customize greetd by replacing the default background image (default = stock wallpaper)
    };
  };
}
