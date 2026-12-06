{
  programs.devenv = {
    enable = true;
    enableFishIntegration = true;
    # Leave the prompt to Starship.
    settings.shell.prompt_prefix = false;
  };

  # Zed loads direnv directly; native devenv owns terminal activation.
  programs.direnv = {
    enable = true;
    enableFishIntegration = false;
    enableBashIntegration = false;
    enableZshIntegration = false;
    enableNushellIntegration = false;
    nix-direnv.enable = false;
  };
}
