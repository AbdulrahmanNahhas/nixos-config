{
  nixpkgs.config.allowUnfree = true;

  nix.settings = {
    use-xdg-base-directories = true;
    experimental-features = [
      "nix-command"
      "flakes"
      "cgroups"
    ];
    trusted-users = [ "root" ];
    max-jobs = 2;
    cores = 4;

    # Isolate builders for memory-pressure recovery.
    use-cgroups = true;

    # Collect unrooted store paths before a build fills the SSD.
    min-free = 10 * 1024 * 1024 * 1024;
    max-free = 20 * 1024 * 1024 * 1024;

    substituters = [
      "https://cache.nixos.org"
      "https://nix-community.cachix.org"
      "https://devenv.cachix.org"
      "https://heronite.cachix.org"
      "https://cache.nixos-cuda.org"
      "https://sonora.cachix.org"
      "https://noctalia.cachix.org"
    ];
    trusted-public-keys = [
      "cache.nixos.org-1:6NCHdD59X431o0gWypbMrAURkbJ16ZPMQFGspcDShjY="
      "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
      "devenv.cachix.org-1:w1cLUi8dv3hnoSPGAuibQv+f9TZLr6cv/Hm9XgU50cw="
      "heronite.cachix.org-1:MZ92ZIg83F/JKIuREz6mKZrsyGP3+oGCIdPV31yIgaA="
      "cache.nixos-cuda.org:74DUi4Ye579gUqzH4ziL9IyiJBlDpMRn9MBN8oNan9M="
      "sonora.cachix.org-1:qbPeDsvZPbwUWHpQS5Oe0bjz5oHAVscHem+MCzwrc9Q="
      "noctalia.cachix.org-1:pCOR47nnMEo5thcxNDtzWpOxNFQsBRglJzxWPp3dkU4="
    ];
  };

  systemd.oomd.enable = true;
  # Reserve memory for the desktop by limiting the Nix daemon and its builders.
  systemd.slices.nix-build.sliceConfig = {
    MemoryHigh = "5G";
    MemoryMax = "6G";
    MemorySwapMax = "2G";
    ManagedOOMMemoryPressure = "kill";
    ManagedOOMMemoryPressureLimit = "50%";
  };
  systemd.services.nix-daemon.serviceConfig = {
    Slice = "nix-build.slice";
    Delegate = true;
  };

  nix.optimise = {
    automatic = true;
    dates = [ "Fri 04:00" ];
  };

  programs.nh = {
    enable = true;
    flake = "/saved/nixos-config";
    clean = {
      # Cleanup is interactive through shadow nix clean, with NH --ask.
      enable = false;
    };
  };

  # Run store deduplication only on AC power.
  systemd.services.nix-optimise = {
    unitConfig.ConditionACPower = true;
    serviceConfig = {
      Nice = 19;
      IOSchedulingClass = "idle";
    };
  };
}
