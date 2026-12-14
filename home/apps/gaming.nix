{ pkgs, ... }:

let
  steamGame =
    {
      name,
      id,
      icon,
      comment ? "Play on Steam",
      keywords ? "Games;Gaming;Steam;RPG;Fantasy;",
    }:
    {
      inherit name icon comment;
      genericName = "Video Game";
      exec = "steam steam://rungameid/${id}";
      terminal = false;
      categories = [ "Game" ];
      settings.Keywords = keywords;
    };
in
{
  home.packages = [
    pkgs.vulkan-tools
  ];

  programs.mangohud = {
    enable = true;
    enableSessionWide = false;
  };

  # Reuse the Nix-managed GE-Proton installation.
  xdg.dataFile."heronite/tools/proton/GE-Proton-NixOS".source = pkgs.proton-ge-bin.steamcompattool;

  xdg.desktopEntries = {
    steam-990080 = steamGame {
      name = "Hogwarts Legacy";
      id = "990080";
      icon = "/saved/games/icons/hogwarts-legacy-icon.png";
    };

    steam-1462040 = steamGame {
      name = "FF7 Remake Intergrade";
      id = "1462040";
      icon = "/saved/games/icons/final-fantasy-vii-remake.webp";
    };

    steam-15258153043158368256 = steamGame {
      name = "Clair Obscur: Expedition 33";
      id = "15258153043158368256";
      icon = "/saved/games/icons/clair-obscur-icon.png";
      comment = "Play via Heroic on Steam";
      keywords = "Games;Gaming;Steam;Heroic;Epic;RPG;Fantasy;";
    };
  };
}
