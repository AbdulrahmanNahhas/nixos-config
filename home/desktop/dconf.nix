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

    # Sinty's Settings portal uses its own theme mode.
    "dev/sinty/desktop".theme-mode = "dark";

    # Values the wallpaper helper and GTK tools read.
    "org/gnome/desktop/background" = {
      picture-uri = "file://${config.home.homeDirectory}/Pictures/Wallpapers/my-neighbor-totoro-sunflowers.png";
      picture-uri-dark = "file://${config.home.homeDirectory}/Pictures/Wallpapers/my-neighbor-totoro-sunflowers.png";
    };
  };
}
