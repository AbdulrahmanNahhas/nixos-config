{
  config,
  username,
  ...
}:
{
  imports = [
    ./home/desktop/umbriel
    ./home/desktop/niri
    ./home/desktop/noctalia
    ./home/desktop/menu
    ./home/desktop/gtk.nix

    ./home/desktop/xdg.nix
    ./home/desktop/dconf.nix
    ./home/desktop/bookmarks.nix

    ./home/terminal/fish.nix
    ./home/terminal/starship.nix
    ./home/terminal/tools.nix
    ./home/terminal/ghostty
    ./home/terminal/yazi
    ./home/terminal/fastfetch

    ./home/apps/opencode.nix
    ./home/apps/environment.nix
    ./home/apps/firefox
    ./home/apps/zed
    ./home/apps/helix.nix
    ./home/apps/delta.nix
    ./home/apps/sonora.nix
    ./home/apps/luciole.nix
    ./home/apps/ai.nix
    # ./home/apps/local-ai.nix

    ./home/apps/gaming.nix
    ./home/packages.nix
    ./home/secrets.nix
  ];

  home = {
    inherit username;
    homeDirectory = "/home/${username}";
    stateVersion = "26.05";
    sessionVariables = {
      EDITOR = "hx";
      VISUAL = "zeditor --wait";
    };
  };

  programs.home-manager.enable = true;

  # Keep mutable Git settings in their existing persistent backing file.
  xdg.configFile."git/config".source =
    config.lib.file.mkOutOfStoreSymlink "/saved/home/${username}/.gitconfig";

  # Link to the runtime SOPS secret without copying it into the Nix store.
  home.file.".config/nix/nix.conf".source =
    config.lib.file.mkOutOfStoreSymlink "/run/secrets/nix-config";
}
