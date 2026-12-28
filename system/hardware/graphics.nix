{
  config,
  pkgs,
  username,
  ...
}:
{
  # RTX 5060 Blackwell CUDA architecture.
  nixpkgs.config.cudaCapabilities = [ "12.0" ];

  hardware.graphics.enable = true;

  # Loads the NVIDIA driver module; does not enable an X11 desktop.
  services.xserver.videoDrivers = [ "nvidia" ];

  # Use Razer PRIME/runtime-PM defaults; retest after offload and resume.
  hardware.nvidia = {
    # Match this kernel's driver; validate runtime D3 after driver updates.
    package = config.boot.kernelPackages.nvidiaPackages.latest;
    open = true;
    modesetting.enable = true;

    nvidiaSettings = false;

    # Do not deliberately keep an otherwise idle dGPU initialized.
    nvidiaPersistenced = false;
  };

  # Use only the host service from the native package; Flathub provides the GUI.
  systemd.packages = [ pkgs.lact ];
  systemd.services.lactd.wantedBy = [ "multi-user.target" ];

  # Seed a writable configuration once so LACT can save settings from the GUI.
  systemd.tmpfiles.settings.lact."/etc/lact/config.yaml".C = {
    mode = "0600";
    user = "root";
    group = "root";
    argument = toString (
      pkgs.writeText "lact-default.yaml" ''
        daemon:
          log_level: info
          admin_user: ${builtins.toJSON username}
          admin_group: root
      ''
    );
  };
}
