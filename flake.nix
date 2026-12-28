{
  description = "Shadow — NixOS on Razer Blade 14";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nixos-hardware = {
      url = "github:NixOS/nixos-hardware/master";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    disko = {
      url = "github:nix-community/disko";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    preservation.url = "github:nix-community/preservation";

    sops-nix = {
      url = "github:Mic92/sops-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nix-index-database = {
      url = "github:nix-community/nix-index-database";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nix-flatpak.url = "github:gmodena/nix-flatpak";
    x-plymouth.url = "github:x-tech-laboratories/X-Plymouth";

    delta = {
      url = "github:zed-industries/delta-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    dux-edit = {
      url = "github:duxlabs-dev/dux-edit/v2.2.1";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    firefox-addons = {
      url = "gitlab:rycee/nur-expressions?dir=pkgs/firefox-addons";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    openmono = {
      url = "github:anomalyco/openmono";
      flake = false;
    };

    # Preserve upstream pins for binary cache compatibility.
    sonora.url = "github:sonorahq/sonora/stable";
    luciole.url = "github:noctalia-dev/luciole/cachix";
    heronite.url = "github:RafaelGoulartB/Heronite";
    singularity-desktop.url = "github:mateoalfaro/singularity-flake";
  };

  outputs =
    inputs@{
      self,
      nixpkgs,
      ...
    }:
    let
      system = "x86_64-linux";
      hostname = "shadow";
      username = "aqua";

      pkgs = nixpkgs.legacyPackages.${system};
    in
    {
      nixosConfigurations.${hostname} = nixpkgs.lib.nixosSystem {
        inherit system;

        specialArgs = {
          inherit inputs hostname username;
        };

        modules = [ ./configuration.nix ];
      };

      formatter.${system} = pkgs.nixfmt-tree;

      checks.${system} = {
        gitleaks =
          pkgs.runCommand "gitleaks-check"
            {
              nativeBuildInputs = [ pkgs.gitleaks ];
            }
            ''
              gitleaks dir --no-banner --redact ${self}
              touch $out
            '';
      };
    };
}
