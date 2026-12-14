{ inputs, pkgs, ... }:

{
  imports = [
    inputs.heronite.nixosModules.default
  ];

  programs = {
    steam = {
      enable = true;
      extraCompatPackages = [ pkgs.proton-ge-bin ];
    };

    gamemode.enable = true;

    heronite = {
      enable = true;

      extraPackages = with pkgs; [
        gamescope
        mangohud
        gamemode
      ];
    };
  };
}
