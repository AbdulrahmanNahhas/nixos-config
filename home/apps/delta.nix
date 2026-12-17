{
  config,
  inputs,
  lib,
  pkgs,
  ...
}:

let
  contextDir = "${config.xdg.stateHome}/delta";
  contextFile = "${contextDir}/AGENTS.md";
  # Delta consumes one file, so assemble the shared policy and identity at activation.
  assembleContext = pkgs.writeShellScript "assemble-delta-context" ''
    set -eu
    umask 077
    mkdir -p -- ${lib.escapeShellArg contextDir}
    context=$(mktemp ${lib.escapeShellArg "${contextFile}.XXXXXX"})
    trap 'rm -f -- "$context"' EXIT
    {
      cat /saved/AI/context/AGENTS.md
      printf '\n'
      cat /saved/AI/context/SOUL.md
    } > "$context"
    mv -T -- "$context" ${lib.escapeShellArg contextFile}
  '';
in
{
  # The official package includes its CLI wrapper, icon, and desktop entry.
  home.packages = [ inputs.delta.packages.${pkgs.stdenv.hostPlatform.system}.delta ];

  xdg.configFile."delta/AGENTS.md".source = config.lib.file.mkOutOfStoreSymlink contextFile;

  home.activation.assembleDeltaContext =
    lib.hm.dag.entryBetween [ "linkGeneration" ] [ "writeBoundary" ]
      ''
        run ${assembleContext}
      '';
}
