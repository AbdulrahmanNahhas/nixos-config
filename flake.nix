{
  description = "Shadow - NixOS on Razer Blade 14";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nix-index-database = {
      url = "github:nix-community/nix-index-database";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    disko = {
      url = "github:nix-community/disko";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    preservation.url = "github:nix-community/preservation";
    nix-flatpak.url = "github:gmodena/nix-flatpak";
    x-plymouth.url = "github:x-tech-laboratories/X-Plymouth";
    nixos-hardware = {
      url = "github:NixOS/nixos-hardware/master";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    sops-nix = {
      url = "github:Mic92/sops-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Community wrapper for the signed Linux .deb; review wrapper changes on updates.
    codex-desktop-linux = {
      url = "github:ilysenko/codex-desktop-linux";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Keep upstream's dependency pins to match its prebuilt binary cache.
    sonora.url = "github:sonorahq/sonora/stable";

    luciole = {
      url = "github:noctalia-dev/luciole";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    delta = {
      url = "github:zed-industries/delta-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    firefox-addons = {
      url = "gitlab:rycee/nur-expressions?dir=pkgs/firefox-addons";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    inputs@{
      self,
      nixpkgs,
      ...
    }:
    let
      system = "x86_64-linux";

      host = {
        hostname = "shadow";
        username = "aqua";
      };

      pkgs = import nixpkgs {
        inherit system;
        config.allowUnfree = true;
      };
    in
    {
      formatter.${system} = pkgs.writeShellApplication {
        name = "nixfmt-all";
        runtimeInputs = [
          pkgs.fd
          pkgs.nixfmt
        ];
        text = ''
          fd --extension nix --exec nixfmt {}
        '';
      };

      nixosConfigurations.${host.hostname} = nixpkgs.lib.nixosSystem {
        inherit system;

        specialArgs = {
          inherit inputs;
          inherit (host) hostname username;
        };

        modules = [
          ./configuration.nix
        ];
      };

      packages.${system}.amber-memory = pkgs.callPackage ./ai/memory/package.nix { };

      checks.${system} = {
        amber-atelier = import ./ai/tests/check.nix {
          inherit pkgs;
          src = self;
          settings =
            self.nixosConfigurations.shadow.config.home-manager.users.${host.username}.programs.opencode.settings;
        };

        gitleaks =
          pkgs.runCommand "gitleaks-check"
            {
              nativeBuildInputs = [ pkgs.gitleaks ];
            }
            ''
              gitleaks dir \
                --no-banner \
                --redact \
                ${self}

              touch $out
            '';
      };
    };
}
