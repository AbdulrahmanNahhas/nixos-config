{ config, inputs, ... }:
{
  imports = [ inputs.nix-index-database.homeModules.default ];

  programs.nix-index-database.comma.enable = true;

  programs = {
    atuin = {
      enable = true;
      enableFishIntegration = true;
      settings = {
        auto_sync = false;
        update_check = false;
        secrets_filter = true;
        logs.dir = "${config.xdg.stateHome}/atuin/logs";
      };
    };
    fzf = {
      enable = true;
      enableFishIntegration = true;
      # Leave Ctrl+R to Atuin.
      historyWidget.fish.command = "";
    };
    zoxide = {
      enable = true;
      enableFishIntegration = true;
    };
  };
}
