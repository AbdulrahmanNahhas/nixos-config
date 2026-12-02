{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.amberAtelier.memory;
in
{
  options.amberAtelier.memory = {
    package = lib.mkOption {
      type = lib.types.package;
      default = pkgs.callPackage ../../../ai/memory/package.nix { };
      description = "Amber Memory CLI and stdio server package.";
    };

    database = lib.mkOption {
      type = lib.types.str;
      default = "${config.xdg.dataHome}/amber-atelier/memory.sqlite3";
      description = ''
        Absolute runtime path to the shared, agent-accessible Amber Memory database.
        A custom path must be on local storage in an owned 0700 directory.
      '';
    };

    allowAgentWrites = lib.mkEnableOption "approval-gated Amber Memory writes in OpenCode" // {
      default = true;
    };
  };

  config = {
    assertions = [
      {
        assertion = lib.hasPrefix "/" cfg.database && !(lib.hasPrefix builtins.storeDir cfg.database);
        message = "Amber Memory requires an absolute runtime path outside the Nix store.";
      }
    ];
    home.packages = [ cfg.package ];
    home.sessionVariables.AMBER_MEMORY_DB = cfg.database;
  };
}
