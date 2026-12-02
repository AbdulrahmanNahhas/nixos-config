{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.amberAtelier.memory;
  runtimePath = lib.types.addCheck lib.types.str (
    path: lib.hasPrefix "/" path && !(lib.hasPrefix builtins.storeDir path)
  );
in
{
  options.amberAtelier.memory = {
    package = lib.mkOption {
      type = lib.types.package;
      default = pkgs.callPackage ../../../ai/memory/package.nix { };
      description = "Amber Memory CLI and stdio server package.";
    };

    database = lib.mkOption {
      type = runtimePath;
      default = "${config.xdg.dataHome}/amber-atelier/memory.sqlite3";
      description = ''
        Absolute runtime path to the shared, agent-accessible Amber Memory database.
        A custom path must be on local storage in an owned 0700 directory.
      '';
    };

    libraryRoot = lib.mkOption {
      type = lib.types.nullOr runtimePath;
      default = null;
      description = "Private absolute directory for shared personal library files, or null to disable file tools.";
    };

    allowAgentWrites = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Allow approval-gated Amber Memory and library writes in OpenCode.";
    };
  };

  config = {
    home.packages = [ cfg.package ];
    home.sessionVariables.AMBER_MEMORY_DB = cfg.database;
  };
}
