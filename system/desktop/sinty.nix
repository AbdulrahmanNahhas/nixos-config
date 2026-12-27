{ pkgs, ... }:
{
  singularity-flake.cache.enable = true;

  programs.singularity-desktop = {
    enable = true;

    # Optional: you can also exclude bundled applications from the system profile.
    excludePackages = with pkgs; [
      # singularity-files
      # singularity-calculator
      # singularity-calendar
      # singularity-edit
      # singularity-git
      # singularity-leafs
      # singularity-monitor
      # singularity-music
      # singularity-photos
      # singularity-videos
      # singularity-write
      singularity-store
    ];

    greeter = {
      enable = false; # Enables the singularity greeter (default = false)
      # background = /path/to/image.jpg # You can also customize greetd by replacing the default background image (default = stock wallpaper)
    };
  };
}
