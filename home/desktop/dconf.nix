{ config, ... }:
{
  # Preferences shared by GTK applications and the portals.
  dconf.settings = {
    "org/gnome/desktop/interface" = {
      color-scheme = "prefer-dark";
      icon-theme = config.gtk.iconTheme.name;
      font-name = "Geist 12";
      document-font-name = "Geist 12";
      monospace-font-name = "OpenMono Nerd 12";
      font-hinting = "slight";
      font-antialiasing = "rgba";
      enable-animations = true;
      show-battery-percentage = true;
    };

    "dev/sinty/desktop" = {
      theme-mode = "dark";
      stage-manager = false;
      tiling-enabled = false;
      tiling-layout = "grid";
      window-border-width = 0;
      wallpaper-lighting = false;
      touchpad-scroll-speed = 0.8;
      motion-duration-scale = 0.8;
    };

    # Values the wallpaper helper and GTK tools read.
    "org/gnome/desktop/background" = {
      picture-uri = "file://${config.home.homeDirectory}/Pictures/Wallpapers/my-neighbor-totoro-sunflowers.png";
      picture-uri-dark = "file://${config.home.homeDirectory}/Pictures/Wallpapers/my-neighbor-totoro-sunflowers.png";
    };
  };
}
