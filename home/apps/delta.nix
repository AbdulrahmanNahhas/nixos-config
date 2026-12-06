{ inputs, pkgs, ... }:
{
  # The official package includes its CLI wrapper, icon, and desktop entry.
  home.packages = [ inputs.delta.packages.${pkgs.stdenv.hostPlatform.system}.delta ];

  xdg.configFile."delta/AGENTS.md".text =
    builtins.readFile ../../ai/AGENTS.md + "\n" + builtins.readFile ../../ai/SOUL.md;
}
